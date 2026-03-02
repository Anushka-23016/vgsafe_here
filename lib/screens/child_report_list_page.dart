import 'package:flutter/material.dart';
import 'child_report_page.dart';

class ChildReportListPage extends StatelessWidget {
  const ChildReportListPage({super.key});

  final List<Map<String, dynamic>> children = const [
    {
      "email": "child1@gmail.com",
      "screenTime": 5,
      "alerts": 8,
      "posture": "Good",
    },
    {
      "email": "child2@gmail.com",
      "screenTime": 7,
      "alerts": 15,
      "posture": "Poor",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: children.length,
      itemBuilder: (context, index) {
        final child = children[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          child: ListTile(
            title: Text(child["email"]),
            subtitle: const Text("Tap to view report"),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChildReportPage(
                    childEmail: child["email"],
                    screenTime: child["screenTime"],
                    alerts: child["alerts"],
                    posture: child["posture"],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}