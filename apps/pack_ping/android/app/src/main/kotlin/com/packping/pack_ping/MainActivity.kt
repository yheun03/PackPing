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
