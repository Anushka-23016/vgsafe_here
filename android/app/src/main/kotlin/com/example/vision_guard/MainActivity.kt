package com.example.vision_guard

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "vision_guard/methods"
    private val PERMISSION_REQUEST_CODE = 101
    private var serviceStarted = false // ensure service starts only once

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vision_guard/reports"
        ).setMethodCallHandler { call, result ->

            if (call.method == "getReports") {

                val repo = com.example.vision_guard.data.repository.ReportRepository(this)

                val data = mapOf(
                    "screenTime" to repo.getScreenTime(),
                    "unsafeTime" to repo.getUnsafeTime(),
                    "alerts" to repo.getAlertCount(),
                    "avgDistance" to repo.getAverageDistance()
                )

                result.success(data)

            } else {
                result.notImplemented()
            }
        }
    }

    private fun checkPermissionsAndStartService() {
        if (serviceStarted) return // avoid starting twice

        // Overlay permission (required for floating notifications)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            !Settings.canDrawOverlays(this)
        ) {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
            startActivity(intent)
            return
        }

        // Required permissions
        val permissions = mutableListOf(Manifest.permission.CAMERA)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            permissions.add(Manifest.permission.POST_NOTIFICATIONS)
        }

        // Filter missing permissions
        val missing = permissions.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }

        if (missing.isNotEmpty()) {
            ActivityCompat.requestPermissions(
                this,
                missing.toTypedArray(),
                PERMISSION_REQUEST_CODE
            )
        } else {
            startMonitorService()
        }
    }

    private fun startMonitorService() {
        if (serviceStarted) return
        serviceStarted = true
        Log.d("MainActivity", "Starting DistanceService")

        val serviceIntent = Intent(this, DistanceMonitorService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PERMISSION_REQUEST_CODE) {
            if (grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
                startMonitorService()
            } else {
                Log.w("MainActivity", "Permissions denied, cannot start service")
            }
        }
    }

    override fun onResume() {
        super.onResume()
        // Only try starting service after overlay granted
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && Settings.canDrawOverlays(this)) {
            checkPermissionsAndStartService()
        }
    }
}