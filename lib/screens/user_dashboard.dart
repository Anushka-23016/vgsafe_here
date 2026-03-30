import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'chatbot_screen.dart';
import '../database/database_helper.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/child_service.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard>
    with SingleTickerProviderStateMixin {

  static const MethodChannel _methodChannel =
  MethodChannel('vision_guard/methods');

  bool isMonitoring = false;

  /// 🔥 FIX: added missing variable
  bool _dialogShown = false;

  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    checkChildRequests(); // ✅ working
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  /// 🔥 CHILD REQUEST LISTENER (FINAL FIXED)
  void checkChildRequests() {
    final userEmail = FirebaseAuth.instance.currentUser!.email!;

    ChildService.getPendingRequests(userEmail).listen((snapshot) {

      if (snapshot.docs.isEmpty) return;

      /// 👉 Always take latest request
      var doc = snapshot.docs.first;

      /// 🔥 If dialog already visible, skip
      if (_dialogShown) return;

      _dialogShown = true;

      Future.delayed(Duration.zero, () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text("Parent Request"),
            content: Text(
              "${doc['parentEmail']} wants to connect with you",
            ),
            actions: [

              /// ❌ Reject
              TextButton(
                onPressed: () async {
                  await ChildService.rejectRequest(doc.id);
                  Navigator.pop(context);

                  _dialogShown = false; // ✅ reset AFTER close
                },
                child: const Text("Reject"),
              ),

              /// ✅ Accept
              TextButton(
                onPressed: () async {
                  await ChildService.acceptRequest(doc.id);
                  Navigator.pop(context);

                  _dialogShown = false; // ✅ reset AFTER close
                },
                child: const Text("Accept"),
              ),
            ],
          ),
        );
      });
    });
  }

  /// ▶️ START MONITORING
  Future<void> startMonitoring() async {
    var cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) return;

    await _methodChannel.invokeMethod('startService');

    setState(() => isMonitoring = true);

    await DatabaseHelper.insertReport(
      alerts: 1,
      screenTime: 180,
      distance: 42,
    );
  }

  /// ⛔ STOP MONITORING
  Future<void> stopMonitoring() async {
    await _methodChannel.invokeMethod('stopMonitoring');
    setState(() => isMonitoring = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      /// 🤖 Chatbot Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChatbotScreen()),
          );
        },
        child: const Icon(Icons.smart_toy, color: Colors.black),
      ),

      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                /// 🔥 START / STOP BUTTON
                ElevatedButton(
                  onPressed: () {
                    isMonitoring ? stopMonitoring() : startMonitoring();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.shade400,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 40,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    isMonitoring
                        ? "Stop Monitoring"
                        : "Start Monitoring",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                /// ✨ TITLE
                Text(
                  "Stay Focused",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                /// ✨ SUBTEXT
                Text(
                  "Your vision matters more than you think",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 40),

                /// 👁️ FLOATING EYE
                AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -10 + (_floatController.value * 20)),
                      child: child,
                    );
                  },
                  child: Container(
                    height: 260,
                    width: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.28),
                          Colors.blueAccent.withOpacity(0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.remove_red_eye_rounded,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}