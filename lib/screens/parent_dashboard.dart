import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard>
    with SingleTickerProviderStateMixin {

  late AnimationController _floatController;

  String childName = "";
  int childAge = 0;
  bool hasChild = false;

  // 🔥 Monitoring Channel
  static const MethodChannel _methodChannel =
  MethodChannel('vision_guard/methods');

  // 🔥 Monitoring State
  bool isMonitoring = false;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    loadChildData();
  }

  Future<void> loadChildData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      childName = prefs.getString('childName') ?? "";
      childAge = prefs.getInt('childAge') ?? 0;
      hasChild = prefs.getBool('childAdded') ?? false;
    });
  }

  // ▶️ Start Monitoring
  Future<void> startMonitoring() async {
    await _methodChannel.invokeMethod('startService');
    setState(() => isMonitoring = true);
  }

  // ⛔ Stop Monitoring
  Future<void> stopMonitoring() async {
    await _methodChannel.invokeMethod('stopMonitoring');
    setState(() => isMonitoring = false);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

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
                  "Stay Updated",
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
                  "Your child’s eye health at a glance",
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

                const SizedBox(height: 40),

                /// 👶 CHILD INFO
                Text(
                  hasChild
                      ? "$childName (Age: $childAge)"
                      : "No child added yet",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Total Children: ${hasChild ? 1 : 0}",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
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