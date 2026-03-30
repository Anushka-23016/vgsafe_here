import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';

class EyeExercisePage extends StatefulWidget {
  const EyeExercisePage({super.key});

  @override
  State<EyeExercisePage> createState() => _EyeExercisePageState();
}

class _EyeExercisePageState extends State<EyeExercisePage>
    with SingleTickerProviderStateMixin {

  int secondsRemaining = 20;
  Timer? timer;
  bool isRunning = false;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);
  }

  void startExercise() {
    setState(() {
      isRunning = true;
      secondsRemaining = 20;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        setState(() {
          secondsRemaining--;
        });
      } else {
        timer.cancel();
        setState(() {
          isRunning = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Great! Your eyes are relaxed 👁"),
          ),
        );
      }
    });
  }

  void stopExercise() {
    timer?.cancel();
    setState(() {
      isRunning = false;
      secondsRemaining = 20;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      appBar: AppBar(
        title: const Text("Eye Exercise"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                /// 🧠 TITLE
                Text(
                  "Relax Your Eyes",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                /// 📘 SUBTEXT
                Text(
                  "Follow the 20-20-20 rule to reduce eye strain",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 40),

                /// 📦 RULE CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: const [
                      Text(
                        "20-20-20 Rule",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Look at something 20 feet away\nfor 20 seconds",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50),

                /// ⏱ TIMER
                Stack(
                  alignment: Alignment.center,
                  children: [

                    /// CIRCLE
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: secondsRemaining / 20,
                        strokeWidth: 8,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(
                          isRunning
                              ? Colors.greenAccent
                              : Colors.white,
                        ),
                      ),
                    ),

                    /// NUMBER
                    ScaleTransition(
                      scale: _controller,
                      child: Text(
                        "$secondsRemaining",
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 50),

                /// ▶️ BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                    isRunning ? stopExercise : startExercise,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRunning
                          ? Colors.redAccent
                          : Colors.greenAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      isRunning
                          ? "Stop Exercise"
                          : "Start Exercise",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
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