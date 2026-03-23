import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> iconAnimation;

  @override
  void initState() {
    super.initState();


    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 2));

    iconAnimation =
    Tween<double>(begin: 0, end: 30).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.repeat(reverse: true);


  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
    body: Container(
    decoration: const BoxDecoration(
    gradient: LinearGradient(
    colors: [
    Color(0xFF1E3C72),
    Color(0xFF2A5298),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    ),
    ),

    child: SafeArea(
    child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28),

    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [

    AnimatedBuilder(
    animation: iconAnimation,
    builder: (context, child) {
    return Transform.translate(
    offset: Offset(0, -iconAnimation.value),
    child: const Icon(
    Icons.remove_red_eye,
    size: 110,
    color: Colors.white,
    ),
    );
    },
    ),

    const SizedBox(height: 40),

    const Text(
    "Welcome to VisionGuard",
    textAlign: TextAlign.center,
    style: TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    ),
    ),

    const SizedBox(height: 12),

    const Text(
    "Monitor screen habits, maintain healthy posture and protect your eyes.",
    textAlign: TextAlign.center,
    style: TextStyle(
    fontSize: 15,
    color: Colors.white70,
    height: 1.5,
    ),
    ),

    const SizedBox(height: 50),

    SizedBox(
    width: double.infinity,
    height: 55,

    child: ElevatedButton(
    onPressed: () {
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => const LoginScreen(),
    ),
    );
    },

    style: ElevatedButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: Colors.blueAccent,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    ),
    ),

    child: const Text(
    "Get Started",
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    ),
    ),
    ),
    ),

    const SizedBox(height: 15),

    TextButton(
    onPressed: () {
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => const RegisterScreen(),
    ),
    );
    },

    child: const Text(
    "Create Account",
    style: TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
    ),
    ),
    ),
    ],
    ),
    ),
    ),
    ),
    );

  }
}
