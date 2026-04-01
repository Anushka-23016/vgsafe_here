import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buildCard(String title, Map<String, dynamic> data) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.08),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 16)),

        const SizedBox(height: 10),

        Text("Screen Time: ${data['screenTime']} sec",
            style: const TextStyle(color: Colors.white)),

        Text("Alerts: ${data['alerts']}",
            style: const TextStyle(color: Colors.white)),

        Text(
            "Avg Distance: ${data['distance'].toStringAsFixed(1)} cm",
            style: const TextStyle(color: Colors.white)),
      ],
    ),
  );
}

Map<String, dynamic> calculateSummary(List<QueryDocumentSnapshot> reports) {
  int totalScreenTime = 0;
  int totalAlerts = 0;
  double totalDistance = 0;

  for (var doc in reports) {
    totalScreenTime += (doc['screenTime'] ?? 0) as int;

    var alerts = doc['alerts'];
    if (alerts is bool) {
      totalAlerts += alerts ? 1 : 0;
    } else {
      totalAlerts += (alerts ?? 0) as int;
    }

    totalDistance += (doc['distance'] ?? 0);
  }

  return {
    'screenTime': totalScreenTime,
    'alerts': totalAlerts,
    'distance': reports.isEmpty ? 0 : totalDistance / reports.length,
  };
}
Map<String, dynamic> calculateWeekly(List<QueryDocumentSnapshot> reports) {
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));

  final weeklyReports = reports.where((doc) {
    final ts = doc['timestamp'];
    if (ts == null) return false;
    final date = (ts as Timestamp).toDate();
    return date.isAfter(weekAgo);
  }).toList();

  return calculateSummary(weeklyReports);
}


Map<String, dynamic> calculateMonthly(List<QueryDocumentSnapshot> reports) {
  final now = DateTime.now();
  final monthAgo = now.subtract(const Duration(days: 30));

  final monthlyReports = reports.where((doc) {
    final ts = doc['timestamp'];
    if (ts == null) return false;
    final date = (ts as Timestamp).toDate();
    return date.isAfter(monthAgo);
  }).toList();

  return calculateSummary(monthlyReports);
}
class ChildReportsScreen extends StatelessWidget {
  final String childEmail;

  const ChildReportsScreen({super.key, required this.childEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      appBar: AppBar(
        title: Text(
          childEmail,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .where('childEmail', isEqualTo: childEmail.toLowerCase().trim())
            .orderBy('timestamp', descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Error loading reports",
                  style: TextStyle(color: Colors.white)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No reports found",
                  style: TextStyle(color: Colors.white70)),
            );
          }

          final reports = snapshot.data!.docs;



          final summary = calculateSummary(reports);
          final weekly = calculateWeekly(reports);
          final monthly = calculateMonthly(reports);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              /// 🔥 TODAY
              buildCard("TODAY", summary),

              const SizedBox(height: 20),

              /// 🔵 WEEKLY
              buildCard("THIS WEEK", weekly),

              const SizedBox(height: 20),

              /// 🟣 MONTHLY
              buildCard("THIS MONTH", monthly),
            ],
          );
        },
      ),
    );
  }
}