import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'package:google_fonts/google_fonts.dart';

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

  /// 🔹 SECTION CARD (Clickable)
  Widget sectionCard(String title, IconData icon, Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReportDetailPage(title: title, data: data),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16)
          ],
        ),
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
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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
            sectionCard("📅 Daily Report", Icons.today, daily),
            sectionCard("📆 Weekly Report", Icons.calendar_view_week, weekly),
            sectionCard("📊 Monthly Report", Icons.bar_chart, monthly),
          ],
        ),
      ),
    );
  }
}

/// 🔥 DETAIL PAGE
class ReportDetailPage extends StatelessWidget {
  final String title;
  final Map<String, dynamic> data;

  const ReportDetailPage({
    super.key,
    required this.title,
    required this.data,
  });

  Widget reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reportRow("Alerts", "${data["alerts"] ?? 0}"),
              reportRow("Screen Time", "${data["screenTime"] ?? 0} sec"),
              reportRow(
                "Avg Distance",
                "${(data["avgDistance"] ?? 0).toStringAsFixed(1)} cm",
              ),
            ],
          ),
        ),
      ),
    );
  }
}