import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../database/database_helper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> registerUser() async {


    if (nameController.text.isEmpty ||
    emailController.text.isEmpty ||
    passwordController.text.isEmpty) {

    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Please fill all fields")),
    );
    return;
    }

    await DatabaseHelper.insertUser({
    "name": nameController.text,
    "email": emailController.text,
    "password": passwordController.text,
    });

    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Account Created Successfully")),
    );

    Navigator.pop(context);


  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
    resizeToAvoidBottomInset: true,

    appBar: AppBar(
    elevation: 0,
    backgroundColor: Colors.transparent,
    iconTheme: const IconThemeData(color: Colors.black),
    ),

    body: GestureDetector(
    onTap: () {
    FocusScope.of(context).unfocus();
    },

    child: SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 28),

    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

    const SizedBox(height: 20),

    Text(
    "Create Account",
    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
    fontWeight: FontWeight.bold,
    color: AppTheme.textPrimary,
    ),
    ),

    const SizedBox(height: 8),

    Text(
    "Start protecting your vision today",
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: AppTheme.textSecondary,
    ),
    ),

    const SizedBox(height: 40),

    TextField(
    controller: nameController,
    autofocus: false,
    decoration: const InputDecoration(
    labelText: "Full Name",
    prefixIcon: Icon(Icons.person_outline),
    ),
    ),

    const SizedBox(height: 20),

    TextField(
    controller: emailController,
    keyboardType: TextInputType.emailAddress,
    autofocus: false,
    decoration: const InputDecoration(
    labelText: "Email",
    prefixIcon: Icon(Icons.email_outlined),
    ),
    ),

    const SizedBox(height: 20),

    TextField(
    controller: passwordController,
    obscureText: true,
    autofocus: false,
    decoration: const InputDecoration(
    labelText: "Password",
    prefixIcon: Icon(Icons.lock_outline),
    ),
    ),

    const SizedBox(height: 30),

    SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
    onPressed: registerUser,
    style: ElevatedButton.styleFrom(
    backgroundColor: AppTheme.primary,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    ),
    ),
    child: const Text(
    "Create Account",
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    ),
    ),
    ),
    ),

    const SizedBox(height: 20),

    Center(
    child: TextButton(
    onPressed: () {
    Navigator.pop(context);
    },
    child: Text(
    "Already have an account? Sign In",
    style: TextStyle(color: AppTheme.primary),
    ),
    ),
    ),

    const SizedBox(height: 30),
    ],
    ),
    ),
    ),
    );

  }
}
