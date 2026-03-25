import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/parent_main_navigation.dart';
import 'database/database_helper.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const VisionGuardApp());
}

class VisionGuardApp extends StatefulWidget {
  const VisionGuardApp({super.key});

  @override
  State<VisionGuardApp> createState() => _VisionGuardAppState();
}

class _VisionGuardAppState extends State<VisionGuardApp> {
  static const platform = MethodChannel('vision_guard/methods');

  bool? isLoggedIn;
  String role = "User";

  @override
  void initState() {
    super.initState();
    setupMethodChannel();
    initApp();
  }

  // ✅ INIT EVERYTHING (no change to your logic, just structured)
  Future<void> initApp() async {
    await Permission.camera.request();
    await Permission.notification.request();

    if (!await Permission.systemAlertWindow.isGranted) {
      await openAppSettings();
    }

    await checkLogin();
  }
  // ✅ CHECK LOGIN STATE
  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      role = prefs.getString('role') ?? "User";
    });
  }
  void setupMethodChannel() {
    platform.setMethodCallHandler((call) async {
      if (call.method == "onDistanceUpdate") {
        try {
          double distance = (call.arguments["distance"] as num).toDouble();
          bool alert = call.arguments["alert"] as bool;
          int screenTime = (call.arguments["screenTime"] as num).toInt();

          await DatabaseHelper.insertReport(
            distance: distance,
            alerts: alert ? 1 : 0, // 🔥 FIX
            screenTime: screenTime,
          );

          print("🔥 DATA SAVED: $distance");
        } catch (e) {
          print("❌ Error saving data: $e");
        }
      }
    });
  }

  Future<void> initPermissionsAndStart() async {

    await Permission.camera.request();
    await Permission.notification.request();

    if (!await Permission.systemAlertWindow.isGranted) {
      await openAppSettings();
    }

    startService();
  }

  Future<void> startService() async {
    try {
      await platform.invokeMethod('startService');
      print("Service started");
    } catch (e) {
      print("Error starting service: $e");
    }
  }

  @override
  Widget build(BuildContext context) {

    // ⏳ While checking login → show splash
    if (isLoggedIn == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VisionGuard',
      theme: AppTheme.lightTheme,

      // ✅ AUTO NAVIGATION BASED ON LOGIN
      home: isLoggedIn!
          ? (role == "User"
          ? const MainNavigation()
          : const ParentMainNavigation())
          : const LoginScreen(),
    );
  }
}