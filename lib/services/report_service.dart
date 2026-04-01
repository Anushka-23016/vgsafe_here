import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../database/database_helper.dart';

class ReportService {

  static Future<void> sendDailyReport() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      print("❌ No user logged in");
      return;
    }

    final email = user.email!.trim().toLowerCase();

    /// 📊 GET SAME DATA AS UI
    final daily = await DatabaseHelper.getDailyReport();

    if (daily.isEmpty) {
      print("❌ No report data");
      return;
    }

    final today = DateTime.now();

    /// 🚫 PREVENT DUPLICATE REPORT
    final existing = await FirebaseFirestore.instance
        .collection('reports')
        .where('childEmail', isEqualTo: email)
        .where('day', isEqualTo: today.day)
        .where('month', isEqualTo: today.month)
        .where('year', isEqualTo: today.year)
        .get();

    if (existing.docs.isNotEmpty) {
      await existing.docs.first.reference.update({
        'alerts': daily['alerts'] ?? 0,
        'screenTime': daily['screenTime'] ?? 0,
        'distance': daily['avgDistance'] ?? 0,
        'timestamp': FieldValue.serverTimestamp(),
      });

      return;
    }

    /// 🚀 SEND TO FIRESTORE
    await FirebaseFirestore.instance.collection('reports').add({
      'childEmail': email,
      'alerts': daily['alerts'] ?? 0,
      'screenTime': daily['screenTime'] ?? 0,
      'distance': daily['avgDistance'] ?? 0,

      'day': today.day,
      'month': today.month,
      'year': today.year,

      'timestamp': FieldValue.serverTimestamp(),
    });

    print("✅ Report uploaded to Firestore");
  }
}