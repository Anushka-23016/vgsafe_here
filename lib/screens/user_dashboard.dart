import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'eye_exercise_page.dart';
import '../database/database_helper.dart';
import 'reports_page.dart';
import 'chatbot_screen.dart';
class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> with TickerProviderStateMixin {

  static const MethodChannel _methodChannel =
  MethodChannel('vision_guard/methods');

  bool isMonitoring = false;
  double eyeDistance = 42;
  int screenTime = 3;
  String posture = "Good";

  late AnimationController _blinkController;
  late AnimationController _entryController;

  @override
  void initState() {
    super.initState();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      lowerBound: 0.3,
      upperBound: 1.0,
    )..repeat(reverse: true);

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  Color getPostureColor() {
    switch (posture) {
      case "Good":
        return Colors.greenAccent;
      case "Average":
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
    }
  }

  Widget glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget animatedWrapper(Widget child, int index) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _entryController,
        curve: Interval(0.1 * index, 1.0, curve: Curves.easeOut),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _entryController,
            curve: Interval(0.1 * index, 1.0, curve: Curves.easeOut),
          ),
        ),
        child: child,
      ),
    );
  }

  Future<void> startMonitoring() async {

    var cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      debugPrint("Camera permission denied");
      return;
    }

    if (!await Permission.systemAlertWindow.isGranted) {
      await Permission.systemAlertWindow.request();
    }

    try {
      await _methodChannel.invokeMethod('startService');

      setState(() {
        isMonitoring = true;
      });

      await DatabaseHelper.insertReport(
        alerts: 1,
        screenTime: screenTime * 60,
        distance: eyeDistance,
      );

    } on PlatformException catch (e) {
      debugPrint("Error starting monitoring: ${e.message}");
    }
  }

  Future<void> stopMonitoring() async {
    try {
      await _methodChannel.invokeMethod('stopMonitoring');

      setState(() {
        isMonitoring = false;
      });

    } on PlatformException catch (e) {
      debugPrint("Error stopping monitoring: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: ListView(
            children: [

              animatedWrapper(
                ElevatedButton(
                  onPressed: () {
                    if (!isMonitoring) {
                      startMonitoring();
                    } else {
                      stopMonitoring();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    isMonitoring ? Colors.redAccent : Colors.greenAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    isMonitoring
                        ? "Stop Monitoring"
                        : "Start Monitoring",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                0,
              ),

              const SizedBox(height: 20),

              // 🔥 NEW BUTTON ADDED (REPORTS)
              animatedWrapper(
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportsPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "View Reports",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                1,
              ),

              const SizedBox(height: 20),
              animatedWrapper(
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatbotScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Chat with AI",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                2, // next index
              ),

              const SizedBox(height: 20),

              animatedWrapper(
                glassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Monitoring Status",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      FadeTransition(
                        opacity: _blinkController,
                        child: Icon(
                          Icons.circle,
                          color: isMonitoring
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                2,
              ),

              const SizedBox(height: 20),

              animatedWrapper(
                glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Eye-to-Screen Distance",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "$eyeDistance cm",
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                3,
              ),

              const SizedBox(height: 20),

              animatedWrapper(
                glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Posture Status",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        posture,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: getPostureColor(),
                        ),
                      ),
                    ],
                  ),
                ),
                4,
              ),

              const SizedBox(height: 20),

              animatedWrapper(
                glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Screen Time",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "$screenTime h",
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                5,
              ),

              const SizedBox(height: 30),

              animatedWrapper(
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EyeExercisePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Start Eye Exercise",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}