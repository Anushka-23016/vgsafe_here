import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/report_service.dart';
import '../services/report_service.dart';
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
    await ReportService.sendDailyReport();

    setState(() {
      daily = d;
      weekly = w;
      monthly = m;
    });
  }

  /// 💎 MODERN CARD
  Widget reportCard(String title, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// TITLE
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          /// DATA
          _reportRow("Alerts", "${data["alerts"] ?? 0}"),
          _reportRow("Screen Time", "${data["screenTime"] ?? 0} sec"),
          _reportRow(
            "Avg Distance",
            "${(data["avgDistance"] ?? 0).toStringAsFixed(1)} cm",
          ),
        ],
      ),
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      appBar: AppBar(
        title: Text(
          "Reports",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: RefreshIndicator(
        onRefresh: loadReports,
        color: Colors.white,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            reportCard("📅 Daily Report", daily),
            reportCard("📆 Weekly Report", weekly),
            reportCard("📊 Monthly Report", monthly),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await ReportService.sendDailyReport();
              },
              child: const Text("Send Report to Firestore"),
            ),
          ],
        ),
      ),
    );
  }
}