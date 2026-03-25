package com.example.vision_guard

import android.Manifest
import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.PixelFormat
import android.os.*
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView
import androidx.annotation.OptIn
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleService
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class DistanceMonitorService : LifecycleService() {
    private var lastZone = "SAFE"
    companion object {
        private const val TAG = "DistanceService"
        private const val CHANNEL_ID = "distance_channel"

        private const val GREEN_DISTANCE = 40f
        private const val ORANGE_DISTANCE = 25f

        private const val ANALYSIS_INTERVAL_MS = 500L
        private const val ACTION_STOP = "ACTION_STOP_DISTANCE_SERVICE"
        private const val OVERLAY_COOLDOWN = 3000L
    }

    private var lastAnalysisTime = 0L
    private var lastOverlayTime = 0L
    private var previousZone = "GREEN"

    private lateinit var windowManager: WindowManager
    private val cameraExecutor = Executors.newSingleThreadExecutor()
    private var overlayView: android.view.View? = null

    // 🔥 FLUTTER CHANNEL
    private var channel: MethodChannel? = null

    private val faceDetector by lazy {
        val options = FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
            .build()
        FaceDetection.getClient(options)
    }

    override fun onCreate() {
        super.onCreate()

        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager

        // 🔥 CONNECT TO FLUTTER
        val engine = FlutterEngineCache.getInstance().get("my_engine_id")
        if (engine != null) {
            channel = MethodChannel(
                engine.dartExecutor.binaryMessenger,
                "vision_guard/methods"
            )
        }

        createNotificationChannel()
        startForeground(1, createForegroundNotification())
        startCameraAnalysis()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        return super.onStartCommand(intent, flags, startId)
    }

    private fun startCameraAnalysis() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
            != PackageManager.PERMISSION_GRANTED
        ) {
            Log.e(TAG, "Camera permission NOT granted")
            return
        }

        val cameraProviderFuture = ProcessCameraProvider.getInstance(this)

        cameraProviderFuture.addListener({
            val cameraProvider = cameraProviderFuture.get()

            val imageAnalysis = ImageAnalysis.Builder()
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .build()

            imageAnalysis.setAnalyzer(cameraExecutor) { imageProxy ->
                processImage(imageProxy)
            }

            val cameraSelector = CameraSelector.DEFAULT_FRONT_CAMERA

            cameraProvider.unbindAll()
            cameraProvider.bindToLifecycle(this, cameraSelector, imageAnalysis)

        }, ContextCompat.getMainExecutor(this))
    }

    @OptIn(ExperimentalGetImage::class)
    private fun processImage(imageProxy: ImageProxy) {

        val now = SystemClock.elapsedRealtime()

        if (now - lastAnalysisTime < ANALYSIS_INTERVAL_MS) {
            imageProxy.close()
            return
        }

        lastAnalysisTime = now

        val mediaImage = imageProxy.image ?: run {
            imageProxy.close()
            return
        }

        val image = InputImage.fromMediaImage(
            mediaImage,
            imageProxy.imageInfo.rotationDegrees
        )

        faceDetector.process(image)
            .addOnSuccessListener { faces ->

                if (faces.isEmpty()) return@addOnSuccessListener

                val distance = DistanceCalculator.calculateDistance(faces[0])
                if (distance < 15 || distance > 100) return@addOnSuccessListener

                val zone = when {
                    distance > GREEN_DISTANCE -> "GREEN"
                    distance > ORANGE_DISTANCE -> "ORANGE"
                    else -> "RED"
                }
                var alert = false

                if (zone == "RED" && lastZone != "RED") {
                    alert = true  // 🔥 only when entering RED
                }

                lastZone = zone

                val isUnsafe = zone == "RED"

                // 🔥 SEND DATA TO FLUTTER

                channel?.invokeMethod(
                    "onDistanceUpdate",
                    mapOf(
                        "distance" to distance,
                        "alert" to alert,   // ✅ FIXED
                        "screenTime" to 1
                    )
                )

                // 🔥 SHOW OVERLAY ONLY WHEN ZONE CHANGES
                val nowTime = SystemClock.elapsedRealtime()
                if (zone != previousZone && nowTime - lastOverlayTime > OVERLAY_COOLDOWN) {
                    Handler(Looper.getMainLooper()).post {
                        showOverlay(zone)
                    }
                    lastOverlayTime = nowTime
                }

                previousZone = zone
            }
            .addOnCompleteListener {
                imageProxy.close()
            }
    }

    private fun showOverlay(zone: String) {

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            !Settings.canDrawOverlays(this)
        ) return

        removeOverlay()

        val view = LayoutInflater.from(this)
            .inflate(R.layout.activity_alert, null)

        val text = view.findViewById<TextView>(R.id.txtAlert)
        val root = view.findViewById<android.view.View>(R.id.overlayRoot)
        val dismiss = view.findViewById<Button>(R.id.btnDismiss)

        when (zone) {

            "GREEN" -> {
                text.text = "✅ Good distance"
                root.setBackgroundColor(android.graphics.Color.parseColor("#4CAF50"))
                dismiss.visibility = android.view.View.GONE

                Handler(Looper.getMainLooper()).postDelayed({
                    removeOverlay()
                }, 2000)
            }

            "ORANGE" -> {
                text.text = "⚠ Move phone away"
                root.setBackgroundColor(android.graphics.Color.parseColor("#FF9800"))
                dismiss.visibility = android.view.View.GONE

                Handler(Looper.getMainLooper()).postDelayed({
                    removeOverlay()
                }, 2000)
            }

            "RED" -> {
                text.text = "❗ Too Close!"
                root.setBackgroundColor(android.graphics.Color.parseColor("#F44336"))
                dismiss.visibility = android.view.View.VISIBLE
            }
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )

        params.gravity = Gravity.TOP
        params.y = 100

        dismiss.setOnClickListener {
            removeOverlay()
        }

        windowManager.addView(view, params)
        overlayView = view
    }

    private fun removeOverlay() {
        overlayView?.let {
            try {
                windowManager.removeView(it)
            } catch (_: Exception) {}
            overlayView = null
        }
    }

    private fun createForegroundNotification(): Notification {

        val stopIntent = Intent(this, DistanceMonitorService::class.java).apply {
            action = ACTION_STOP
        }

        val stopPendingIntent = PendingIntent.getService(
            this,
            0,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Vision Guard")
            .setContentText("Monitoring distance...")
            .setSmallIcon(R.drawable.ic_launcher_foreground)
            .setOngoing(true)
            .addAction(0, "STOP", stopPendingIntent)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Distance Alerts",
                NotificationManager.IMPORTANCE_HIGH
            )
            getSystemService(NotificationManager::class.java)
                ?.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        cameraExecutor.shutdown()
        removeOverlay()
    }
}