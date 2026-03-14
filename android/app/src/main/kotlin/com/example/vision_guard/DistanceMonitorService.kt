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
import androidx.lifecycle.lifecycleScope
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import com.example.vision_guard.data.repository.ReportRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.util.concurrent.Executors

class DistanceMonitorService : LifecycleService() {

    companion object {
        private const val TAG = "DistanceService"
        private const val CHANNEL_ID = "distance_channel"

        private const val GREEN_DISTANCE = 40f
        private const val ORANGE_DISTANCE = 25f
        private const val RED_DISTANCE = 20f

        private const val ANALYSIS_INTERVAL_MS = 500L
        private const val ACTION_STOP = "ACTION_STOP_DISTANCE_SERVICE"
        private const val OVERLAY_COOLDOWN = 3000L
    }

    private var lastAnalysisTime = 0L
    private var lastOverlayTime = 0L
    private var previousZone = "GREEN"

    private var distanceSum = 0f
    private var distanceSamples = 0
    private var unsafeStartTime: Long = 0L
    private var sessionStartTime: Long = 0L

    private lateinit var windowManager: WindowManager
    private val cameraExecutor = Executors.newSingleThreadExecutor()
    private var overlayView: android.view.View? = null
    private lateinit var reportRepository: ReportRepository

    private val faceDetector by lazy {
        val options = FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
            .build()
        FaceDetection.getClient(options)
    }

    override fun onCreate() {
        super.onCreate()
        reportRepository = ReportRepository(this)
        sessionStartTime = SystemClock.elapsedRealtime()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager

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

            val cameraSelector = CameraSelector.Builder()
                .requireLensFacing(CameraSelector.LENS_FACING_FRONT)
                .build()

            cameraProvider.unbindAll()
            try {
                cameraProvider.bindToLifecycle(this, cameraSelector, imageAnalysis)
                Log.d(TAG, "Camera started")
            } catch (e: Exception) {
                Log.e(TAG, "Camera failed: ${e.message}")
            }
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

        val image = InputImage.fromMediaImage(mediaImage, imageProxy.imageInfo.rotationDegrees)

        faceDetector.process(image)
            .addOnSuccessListener { faces ->
                if (faces.isEmpty()) return@addOnSuccessListener

                val distance = DistanceCalculator.calculateDistance(faces[0])
                if (distance < 15 || distance > 100) return@addOnSuccessListener

                distanceSum += distance
                distanceSamples++

                val zone = when {
                    distance > GREEN_DISTANCE -> "GREEN"
                    distance > ORANGE_DISTANCE -> "ORANGE"
                    else -> "RED"
                }

                handleUnsafeTime(zone)

                val nowTime = SystemClock.elapsedRealtime()
                if (zone != previousZone && nowTime - lastOverlayTime > OVERLAY_COOLDOWN) {
                    Handler(Looper.getMainLooper()).post { showOverlay(zone) }
                    lastOverlayTime = nowTime
                }

                previousZone = zone

            }
            .addOnCompleteListener {
                imageProxy.close()
            }
    }

    private fun handleUnsafeTime(zone: String) {
        if (zone == "RED") {
            if (unsafeStartTime == 0L) unsafeStartTime = SystemClock.elapsedRealtime()
        } else {
            if (unsafeStartTime != 0L) {
                val duration = SystemClock.elapsedRealtime() - unsafeStartTime
                reportRepository.addUnsafeTime(duration)
                unsafeStartTime = 0L
            }
        }
    }

    private fun showOverlay(zone: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) return
        removeOverlay()

        val view = LayoutInflater.from(this).inflate(R.layout.activity_alert, null)
        val text = view.findViewById<TextView>(R.id.txtAlert)
        val root = view.findViewById<android.view.View>(R.id.overlayRoot)
        val dismiss = view.findViewById<Button>(R.id.btnDismiss)

        when (zone) {
            "GREEN" -> {
                text.text = "✅ Good distance maintained"
                root.setBackgroundColor(android.graphics.Color.parseColor("#4CAF50"))
                dismiss.visibility = android.view.View.GONE

                Handler(Looper.getMainLooper()).postDelayed({
                    removeOverlay()
                }, 2000) // auto-remove GREEN
            }
            "ORANGE" -> {
                text.text = "⚠ Move phone slightly away"
                root.setBackgroundColor(android.graphics.Color.parseColor("#FF9800"))
                dismiss.visibility = android.view.View.GONE

                Handler(Looper.getMainLooper()).postDelayed({
                    removeOverlay()
                }, 2000) // auto-remove ORANGE
            }
            "RED" -> {
                text.text = "❗ Phone too close!\nMove device away"
                root.setBackgroundColor(android.graphics.Color.parseColor("#F44336"))
                dismiss.visibility = android.view.View.VISIBLE

                // Increment RED alert count only once per RED notification
                reportRepository.incrementAlertCount()
                Log.d(TAG, "RED alert counted!")
            }
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP; y = 100 }

        dismiss.setOnClickListener { removeOverlay() }

        windowManager.addView(view, params)
        view.translationY = -200f
        view.animate().translationY(0f).setDuration(300).start()
        overlayView = view
    }

    private fun removeOverlay() {
        overlayView?.let {
            try { windowManager.removeView(it) } catch (_: Exception) {}
            overlayView = null
        }
    }

    private fun createForegroundNotification(): Notification {
        val stopIntent = Intent(this, DistanceMonitorService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPendingIntent = PendingIntent.getService(
            this, 0, stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Eye Guard Protection")
            .setContentText("Monitoring screen distance...")
            .setSmallIcon(R.drawable.ic_launcher_foreground)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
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
            getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        val sessionDuration = SystemClock.elapsedRealtime() - sessionStartTime
        lifecycleScope.launch(Dispatchers.IO) {
            reportRepository.addScreenTime(sessionDuration)
            val avgDistance = if (distanceSamples > 0) distanceSum / distanceSamples else 0f
            reportRepository.saveAverageDistance(avgDistance)
            Log.d(TAG, "Session saved: duration=$sessionDuration, avgDistance=$avgDistance")
        }
        cameraExecutor.shutdown()
        removeOverlay()
    }
}