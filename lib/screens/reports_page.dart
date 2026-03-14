import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReportsPage extends StatefulWidget {
  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {

  static const platform = MethodChannel('vision_guard/reports');

  int screenTime = 0;
  int unsafeTime = 0;
  int alertCount = 0;
  double avgDistance = 0;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    try {

      final Map<dynamic, dynamic> result =
      await platform.invokeMethod("getReports");

      setState(() {
        screenTime = result["screenTime"];
        unsafeTime = result["unsafeTime"];
        alertCount = result["alerts"];
        avgDistance = result["avgDistance"];
      });

    } catch (e) {
      print("Error loading reports: $e");
    }
  }

  String formatTime(int millis) {
    int seconds = millis ~/ 1000;
    int minutes = seconds ~/ 60;
    int hours = minutes ~/ 60;

    return "${hours}h ${minutes % 60}m";
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text("Vision Guard Report")),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text("Today's Eye Health",
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),

            SizedBox(height: 30),

            Text("Screen Time: ${formatTime(screenTime)}",
                style: TextStyle(fontSize: 18)),

            SizedBox(height: 10),

            Text("Unsafe Time: ${formatTime(unsafeTime)}",
                style: TextStyle(fontSize: 18)),

            SizedBox(height: 10),

            Text("Alerts: $alertCount",
                style: TextStyle(fontSize: 18)),

            SizedBox(height: 10),

            Text("Average Distance: ${avgDistance.toStringAsFixed(1)} cm",
                style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}