package com.packping.pack_ping

import android.Manifest
import android.app.AlertDialog
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var notificationResult: MethodChannel.Result? = null
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "pack_ping/native").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "read" -> result.success(PackStore.read(this).toString())
                    "save" -> {
                        val saved = PackStore.save(this, call.argument<Int>("expected")!!, call.argument<String>("json")!!)
                        if (saved) { PackWidget.refresh(this); PackGeofences.sync(this) }
                        result.success(saved)
                    }
                    "status" -> { PackGeofences.sync(this); result.success(PackGeofences.status(this)) }
                    "notificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            if (notificationResult != null) { result.error("busy", "알림 권한 요청 중입니다.", null) }
                            else { notificationResult = result; requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 13) }
                        } else {
                            val manager = getSystemService(android.app.NotificationManager::class.java)
                            result.success(manager.areNotificationsEnabled() && manager.getNotificationChannel("packing")?.importance != android.app.NotificationManager.IMPORTANCE_NONE)
                        }
                    }
                    "notificationSettings" -> {
                        startActivity(Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName).putExtra(Settings.EXTRA_CHANNEL_ID, "packing"))
                        result.success(null)
                    }
                    "testNotification" -> {
                        val id = call.argument<String>("placeId") ?: throw IllegalArgumentException("장소가 없습니다.")
                        val state = PackStore.read(this)
                        val places = state.getJSONArray("places")
                        require((0 until places.length()).any { places.getJSONObject(it).getString("id") == id })
                        val items = PackStore.pending(state, id, true)
                        if (items.isEmpty()) result.success("모두 완료했어요. 테스트 알림을 보내지 않아요.")
                        else {
                            // No location lookup or geofence transition is performed by this test.
                            android.os.Handler(mainLooper).postDelayed({
                                val latest = PackStore.read(this)
                                val currentPlaces = latest.getJSONArray("places")
                                if ((0 until currentPlaces.length()).any { currentPlaces.getJSONObject(it).getString("id") == id }) {
                                    PackGeofences.notify(this, id, PackStore.pending(latest, id, true), true)
                                }
                            }, 3000)
                            result.success("약 3초 후 테스트 알림이 도착해요. 소리와 진동은 알림 설정을 따라요.")
                        }
                    }
                    "permissions" -> { requestNextPermission(); result.success(PackGeofences.status(this)) }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { result.error("storage", e.localizedMessage, null) }
        }
    }
    override fun onResume() {
        super.onResume()
        PackWidget.refresh(this)
        PackGeofences.sync(this)
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 13) {
            notificationResult?.success(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED)
            notificationResult = null
            return
        }
        if ((requestCode == 11 || requestCode == 12) && grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            requestNextPermission()
        }
    }
    private fun requestNextPermission() {
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 11); return
        }
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), 12); return
        }
        if (!PackGeofences.allowed(this)) {
            AlertDialog.Builder(this).setTitle("백그라운드 위치 허용")
                .setMessage("장소를 떠날 때 감지하려면 위치 권한을 항상 허용으로 설정해주세요. 정확한 위치도 켜주세요. 거부해도 체크리스트는 사용할 수 있어요.")
                .setNegativeButton("나중에", null).setPositiveButton("설정 열기") { _, _ ->
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                }.show()
        } else {
            // Also allows enabling a denied notification permission in settings.
            startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
        }
    }
}
