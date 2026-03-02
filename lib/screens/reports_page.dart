import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: const [
          TabBar(
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blueAccent,
            tabs: [
              Tab(text: "Daily"),
              Tab(text: "Weekly"),
              Tab(text: "Monthly"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ReportContent(
                  screenTime: 3,
                  alerts: 5,
                  posture: "Good",
                ),
                ReportContent(
                  screenTime: 18,
                  alerts: 23,
                  posture: "Average",
                ),
                ReportContent(
                  screenTime: 72,
                  alerts: 96,
                  posture: "Poor",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportContent extends StatelessWidget {
  final int screenTime;
  final int alerts;
  final String posture;

  const ReportContent({
    super.key,
    required this.screenTime,
    required this.alerts,
    required this.posture,
  });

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

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          const Text(
            "Analytics Overview",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),

          // 📊 Bar Chart
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                backgroundColor: Colors.black,
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(show: false),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [
                    BarChartRodData(
                      toY: screenTime.toDouble(),
                      color: Colors.blueAccent,
                      width: 18,
                      borderRadius: BorderRadius.circular(6),
                    )
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                      toY: alerts.toDouble(),
                      color: Colors.redAccent,
                      width: 18,
                      borderRadius: BorderRadius.circular(6),
                    )
                  ]),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          _animatedCard(
            title: "Screen Time (hrs)",
            value: "$screenTime h",
            icon: Icons.timer,
          ),

          const SizedBox(height: 20),

          _animatedCard(
            title: "Alerts Generated",
            value: "$alerts",
            icon: Icons.warning_amber_rounded,
          ),

          const SizedBox(height: 20),

          _animatedCard(
            title: "Posture Analysis",
            value: posture,
            icon: Icons.accessibility_new,
            valueColor: getPostureColor(),
          ),
        ],
      ),
    );
  }

  Widget _animatedCard({
    required String title,
    required String value,
    required IconData icon,
    Color valueColor = Colors.white,
  }) {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0.8, end: 1),
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Card(
        color: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.blueAccent, size: 28),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}