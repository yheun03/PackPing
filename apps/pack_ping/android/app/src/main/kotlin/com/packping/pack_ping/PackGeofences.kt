package com.packping.pack_ping

import android.Manifest
import android.annotation.SuppressLint
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.os.Build
import com.google.android.gms.location.*

object PackGeofences {
    private var running = false
    private var queued = false
    private var cachedSignature: String? = null
    private var failure: String? = null
    private val completions = mutableListOf<() -> Unit>()
    fun allowed(c: Context): Boolean = c.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED &&
        (Build.VERSION.SDK_INT < 29 || c.checkSelfPermission(Manifest.permission.ACCESS_BACKGROUND_LOCATION) == PackageManager.PERMISSION_GRANTED)
    fun status(c: Context): String {
        val notifications = c.getSystemService(NotificationManager::class.java).areNotificationsEnabled()
        val channelEnabled = c.getSystemService(NotificationManager::class.java)
            .getNotificationChannel("packing")?.importance != NotificationManager.IMPORTANCE_NONE
        return "위치 항상 허용: ${if (allowed(c)) "켜짐" else "꺼짐"}, 알림: ${if (notifications && channelEnabled) "켜짐" else "꺼짐"}" +
            (failure?.let { "\n위치 감시 오류: $it" } ?: "")
    }
    private fun intent(c: Context): PendingIntent = PendingIntent.getBroadcast(c, 0,
        Intent(c, GeofenceReceiver::class.java).setAction("pack_ping.GEOFENCE"),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE)

    @SuppressLint("MissingPermission")
    fun sync(c: Context, completion: () -> Unit = {}) {
        completions.add(completion)
        // Serialize remove/add cycles. A newer save during registration is retried.
        if (running) { queued = true; return }
        val state = PackStore.read(c)
        val places = state.getJSONArray("places")
        val monitored = (0 until places.length()).map { places.getJSONObject(it) }.filter {
            it.optBoolean("enabled") && !it.isNull("lat") && !it.isNull("lng")
        }
        val signature = monitored.joinToString("|") { "${it.getString("id")}:${it.getDouble("lat")}:${it.getDouble("lng")}:${it.getDouble("radius")}" } + ":${allowed(c)}"
        if (signature == cachedSignature) {
            val callbacks = completions.toList(); completions.clear(); callbacks.forEach { it() }
            return
        }
        running = true
        val client = LocationServices.getGeofencingClient(c)
        fun finish(error: Exception?) {
            failure = error?.localizedMessage
            if (error == null) cachedSignature = signature
            running = false
            if (queued) { queued = false; sync(c) }
            else { val callbacks = completions.toList(); completions.clear(); callbacks.forEach { it() } }
        }
        client.removeGeofences(intent(c)).addOnSuccessListener {
            PackStore.reconcileMetadata(c)
            if (!allowed(c) || monitored.isEmpty()) { finish(null); return@addOnSuccessListener }
            val fences = monitored.take(20).map { p ->
                Geofence.Builder().setRequestId(p.getString("id"))
                    .setCircularRegion(p.getDouble("lat"), p.getDouble("lng"), p.getDouble("radius").toFloat())
                    .setExpirationDuration(Geofence.NEVER_EXPIRE)
                    .setTransitionTypes(Geofence.GEOFENCE_TRANSITION_ENTER or Geofence.GEOFENCE_TRANSITION_EXIT)
                    .build()
            }
            val request = GeofencingRequest.Builder().setInitialTrigger(GeofencingRequest.INITIAL_TRIGGER_ENTER)
                .addGeofences(fences).build()
            try { client.addGeofences(request, intent(c)).addOnSuccessListener { finish(null) }
                .addOnFailureListener { finish(it) } }
            catch (e: SecurityException) { finish(e) }
        }.addOnFailureListener { finish(it) }
    }
    fun notify(c: Context, placeId: String, items: List<org.json.JSONObject>) {
        if (items.isEmpty()) return
        val manager = c.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel("packing", "챙길 물건 알림", NotificationManager.IMPORTANCE_DEFAULT))
        if (Build.VERSION.SDK_INT >= 33 && c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        val first = items.first()
        val id = first.getString("id")
        val complete = PendingIntent.getBroadcast(c, 0, Intent(c, CompleteReceiver::class.java)
            .setAction("complete").setData(android.net.Uri.parse("packping://complete/$id"))
            .putExtra("itemId", id), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val open = PendingIntent.getActivity(c, 0, Intent(c, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        val names = items.joinToString(", ") { it.getString("name") }
        val publicVersion = Notification.Builder(c, "packing").setSmallIcon(R.drawable.ic_notification)
            .setContentTitle("PackPing").setContentText("챙길 물건이 있어요.").build()
        val notification = Notification.Builder(c, "packing").setSmallIcon(R.drawable.ic_notification)
            .setContentTitle("${first.getString("name")}${if (items.size > 1) " 외 ${items.size - 1}개" else ""} 챙겼어요?")
            .setContentText(names).setStyle(Notification.BigTextStyle().bigText(names))
            .setContentIntent(open).setAutoCancel(true).setOnlyAlertOnce(true)
            .setVisibility(Notification.VISIBILITY_PRIVATE).setPublicVersion(publicVersion)
            .addAction(Notification.Action.Builder(null, "${first.getString("name")} 챙겼어요", complete).build()).build()
        manager.notify(placeId, 1, notification)
    }
}

class GeofenceReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, intent: Intent) {
        val event = GeofencingEvent.fromIntent(intent) ?: return
        if (event.hasError()) return
        for (fence in event.triggeringGeofences ?: emptyList()) {
            when (event.geofenceTransition) {
                Geofence.GEOFENCE_TRANSITION_ENTER -> PackStore.enter(c, fence.requestId)
                Geofence.GEOFENCE_TRANSITION_EXIT -> PackGeofences.notify(c, fence.requestId, PackStore.exit(c, fence.requestId))
            }
        }
    }
}
class RestoreReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, intent: Intent) {
        val pending = goAsync()
        PackGeofences.sync(c.applicationContext) { pending.finish() }
        PackWidget.refresh(c)
    }
}
