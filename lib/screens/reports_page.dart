import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Map<String, dynamic> daily = {};
  Map<String, dynamic> weekly = {};
  Map<String, dynamic> monthly = {};

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    final d = await DatabaseHelper.getDailyReport();
    final w = await DatabaseHelper.getWeeklyReport();
    final m = await DatabaseHelper.getMonthlyReport();

    setState(() {
      daily = d;
      weekly = w;
      monthly = m;
    });
  }

  Widget reportCard(String title, Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            Text("Alerts: ${data["alerts"] ?? 0}"),
            Text("Screen Time: ${data["screenTime"] ?? 0} sec"),
            Text("Avg Distance: ${(data["avgDistance"] ?? 0).toStringAsFixed(1)} cm"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reports")),

      body: RefreshIndicator(
        onRefresh: loadReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            reportCard("📅 Daily Report", daily),
            reportCard("📆 Weekly Report", weekly),
            reportCard("📊 Monthly Report", monthly),
          ],
        ),
      ),
    );
  }
}