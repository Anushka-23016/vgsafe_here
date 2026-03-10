import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const VisionGuardApp());
}

class VisionGuardApp extends StatefulWidget {
  const VisionGuardApp({super.key});

  @override
  State<VisionGuardApp> createState() => _VisionGuardAppState();
}

class _VisionGuardAppState extends State<VisionGuardApp> {

  // MUST match Android MethodChannel
  static const platform = MethodChannel('vision_guard/methods');

  @override
  void initState() {
    super.initState();
    initPermissionsAndStart();
  }

  Future<void> initPermissionsAndStart() async {

    // Request camera permission
    await Permission.camera.request();

    // Request notification permission (Android 13+)
    await Permission.notification.request();

    // Overlay permission (needed for alerts)
    if (!await Permission.systemAlertWindow.isGranted) {
      await openAppSettings();
    }

    // Start Android monitoring service
    startMonitoring();
  }

  Future<void> startMonitoring() async {
    try {
      await platform.invokeMethod('startMonitoring');
      print("Monitoring started");
    } catch (e) {
      print("Error starting service: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VisionGuard',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}