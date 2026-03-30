import 'package:flutter/material.dart';

import 'parent_dashboard.dart';
import 'reports_page.dart';
import 'child_report_list_page.dart';
import 'parent_settings_page.dart';
import 'eye_exercise_page.dart';
import 'child_management_screen.dart';

class ParentMainNavigation extends StatefulWidget {
  const ParentMainNavigation({super.key});

  @override
  State<ParentMainNavigation> createState() => _ParentMainNavigationState();
}

class _ParentMainNavigationState extends State<ParentMainNavigation> {
  int _selectedIndex = 0;


  final List<Widget> _pages = [
    const ParentDashboard(),
    const ReportsPage(),
    const ChildManagementScreen(),
    const EyeExercisePage(),
    const ParentSettingsPage(),
  ];


  String _getTitle() {
    switch (_selectedIndex) {
      case 0:
        return "Dashboard";
      case 1:
        return "Reports";
      case 2:
        return "Manage Children";
      case 3:
        return "Eye Exercise";
      case 4:
        return "Settings";
      default:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: Text(
          _getTitle(),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),

      body: _pages[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.black,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,


        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Reports",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.family_restroom),
            label: "Child",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.visibility),
            label: "Exercise",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}