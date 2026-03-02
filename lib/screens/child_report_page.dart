import 'package:flutter/material.dart';
import 'dart:ui';

class ChildReportPage extends StatelessWidget {
  final String childEmail;
  final int screenTime;
  final int alerts;
  final String posture;

  const ChildReportPage({
    super.key,
    required this.childEmail,
    required this.screenTime,
    required this.alerts,
    required this.posture,
  });

  Color postureColor() {
    switch (posture) {
      case "Good":
        return Colors.greenAccent;
      case "Average":
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
    }
  }

  Widget glassCard({
    required String title,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: TextStyle(
                      color: valueColor ?? Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Child Report"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                // Child Email
                Text(
                  childEmail,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                // Screen Time
                glassCard(
                  title: "Screen Time",
                  value: "$screenTime hrs",
                  icon: Icons.timer,
                ),

                const SizedBox(height: 20),

                // Alerts
                glassCard(
                  title: "Alerts Generated",
                  value: alerts.toString(),
                  icon: Icons.warning_amber_rounded,
                ),

                const SizedBox(height: 20),

                // Posture
                glassCard(
                  title: "Posture Analysis",
                  value: posture,
                  icon: Icons.accessibility_new,
                  valueColor: postureColor(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}