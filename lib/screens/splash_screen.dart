import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();


    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 2));

    fadeAnimation =
    CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    scaleAnimation =
    Tween<double>(begin: 0.6, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
    Navigator.pushReplacement(
    context,
    MaterialPageRoute(
    builder: (_) => const WelcomeScreen(),
    ),
    );
    });


  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

    child: Center(
    child: FadeTransition(
    opacity: fadeAnimation,

    child: ScaleTransition(
    scale: scaleAnimation,

    child: Column(
    mainAxisSize: MainAxisSize.min,
    children: const [

    Icon(
    Icons.remove_red_eye,
    size: 100,
    color: Colors.white,
    ),

    SizedBox(height: 20),

    Text(
    "VisionGuard",
    style: TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    ),
    ),

    SizedBox(height: 10),

    Text(
    "Protecting your vision intelligently",
    style: TextStyle(
    fontSize: 14,
    color: Colors.white70,
    ),
    ),
    ],
    ),
    ),
    ),
    ),
    ),
    );


  }
}
