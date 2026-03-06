import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  // MUST match Android
  static const platform = MethodChannel('vision_guard/methods');

  Future<void> startService() async {
    try {
      await platform.invokeMethod('startMonitoring');
      print("Monitoring started");
    } catch (e) {
      print("Error starting service: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    startMonitoring();
  }

  Future<void> startMonitoring() async {
    try {
      await platform.invokeMethod('startMonitoring');
      print("Monitoring started");
    } catch (e) {
      print("Error: $e");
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