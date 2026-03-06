
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;
  double eyeDistanceAlert = 50;
  bool darkMode = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Card
          Card(
            color: Colors.grey[850],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: ListTile(
              leading: const CircleAvatar(
                radius: 25,
                backgroundImage: AssetImage('assets/profile.png'), // Add your profile image
              ),
              title: const Text('Anubha Kumari', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Premium User', style: TextStyle(color: Colors.white70)),
              trailing: IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(height: 20),

          // App Settings Section
          const Text('App Settings', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),

          Card(
            color: Colors.grey[850],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(color: Colors.white)),
                  value: darkMode,
                  onChanged: (val) => setState(() => darkMode = val),
                  secondary: const Icon(Icons.dark_mode, color: Colors.white),
                ),
                ListTile(
                  leading: const Icon(Icons.timer, color: Colors.white),
                  title: const Text('Eye Distance Alert', style: TextStyle(color: Colors.white)),
                  subtitle: Slider(
                    activeColor: Colors.tealAccent,
                    inactiveColor: Colors.white30,
                    value: eyeDistanceAlert,
                    min: 20,
                    max: 100,
                    divisions: 8,
                    label: '${eyeDistanceAlert.round()} cm',
                    onChanged: (val) => setState(() => eyeDistanceAlert = val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notifications Section
          const Text('Notifications', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            color: Colors.grey[850],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: SwitchListTile(
              title: const Text('Enable Notifications', style: TextStyle(color: Colors.white)),
              value: notifications,
              onChanged: (val) => setState(() => notifications = val),
              secondary: const Icon(Icons.notifications, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),

          // About Section
          const Text('About', style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            color: Colors.grey[850],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.info, color: Colors.white),
                  title: Text('Version', style: TextStyle(color: Colors.white)),
                  trailing: Text('1.0.0', style: TextStyle(color: Colors.white70)),
                ),
                Divider(color: Colors.white30),
                ListTile(
                  leading: Icon(Icons.help_outline, color: Colors.white),
                  title: Text('Help & Support', style: TextStyle(color: Colors.white)),
                ),
                Divider(color: Colors.white30),
                ListTile(
                  leading: Icon(Icons.privacy_tip, color: Colors.white),
                  title: Text('Privacy Policy', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
