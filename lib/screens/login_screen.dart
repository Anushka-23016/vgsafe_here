import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../database/database_helper.dart';
import 'register_screen.dart';
import 'main_navigation.dart';
import 'parent_main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  static const platform = MethodChannel('vision_guard/methods');

  final _formKey = GlobalKey<FormState>();

  String selectedRole = "User";
  bool obscurePassword = true;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> loginUser() async {

    if (!_formKey.currentState!.validate()) return;

    var result = await DatabaseHelper.loginUser(
    emailController.text,
    passwordController.text,
    );

    if (result.isNotEmpty) {

    try {
    //await platform.invokeMethod('startService');
    } catch (_) {}

    if (selectedRole == "User") {

    Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const MainNavigation()),
    );

    } else {

    Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const ParentMainNavigation()),
    );

    }

    } else {

    ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Invalid email or password")),
    );

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
    resizeToAvoidBottomInset: true,

    appBar: AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    iconTheme: IconThemeData(color: AppTheme.textPrimary),
    ),

    body: GestureDetector(
    onTap: () {
    FocusScope.of(context).unfocus();
    },

    child: SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 28),

    child: Form(
    key: _formKey,

    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

    const SizedBox(height: 20),

    Center(
    child: Icon(
    Icons.remove_red_eye_outlined,
    size: 70,
    color: AppTheme.primary,
    ),
    ),

    const SizedBox(height: 30),

    Text(
    "Login",
    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
    fontWeight: FontWeight.bold,
    color: AppTheme.textPrimary,
    ),
    ),

    const SizedBox(height: 8),

    Text(
    "Login as User or Parent to continue",
    style: TextStyle(color: AppTheme.textSecondary),
    ),

    const SizedBox(height: 25),

    Row(
    children: [
    Expanded(child: _roleButton("User")),
    const SizedBox(width: 15),
    Expanded(child: _roleButton("Parent")),
    ],
    ),

    const SizedBox(height: 30),

    TextFormField(
    controller: emailController,
    keyboardType: TextInputType.emailAddress,
    autofocus: false,
    validator: (value) {
    if (value == null || value.isEmpty) {
    return "Email is required";
    }
    if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
    return "Enter valid email";
    }
    return null;
    },
    decoration: InputDecoration(
    labelText: "Email",
    border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    ),
    ),
    ),

    const SizedBox(height: 20),

    TextFormField(
    controller: passwordController,
    obscureText: obscurePassword,
    autofocus: false,
    validator: (value) {
    if (value == null || value.isEmpty) {
    return "Password is required";
    }
    if (value.length < 6) {
    return "Minimum 6 characters required";
    }
    return null;
    },
    decoration: InputDecoration(
    labelText: "Password",
    border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    ),
    suffixIcon: IconButton(
    icon: Icon(
    obscurePassword
    ? Icons.visibility_off
        : Icons.visibility,
    ),
    onPressed: () {
    setState(() {
    obscurePassword = !obscurePassword;
    });
    },
    ),
    ),
    ),

    const SizedBox(height: 30),

    SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
    onPressed: loginUser,
    style: ElevatedButton.styleFrom(
    backgroundColor: AppTheme.primary,
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    ),
    ),
    child: const Text(
    "Login",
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
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => const RegisterScreen(),
    ),
    );
    },
    child: Text(
    "Don’t have an account? Register",
    style: TextStyle(color: AppTheme.primary),
    ),
    ),
    ),

    const SizedBox(height: 30),
    ],
    ),
    ),
    ),
    ),
    );


    }

  Widget _roleButton(String role) {


    bool isSelected = selectedRole == role;

    return GestureDetector(
    onTap: () {
    setState(() {
    selectedRole = role;
    });
    },

    child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14),

    decoration: BoxDecoration(
    color: isSelected ? AppTheme.primary : Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppTheme.primary),
    ),

    alignment: Alignment.center,

    child: Text(
    role,
    style: TextStyle(
    color: isSelected ? Colors.white : AppTheme.primary,
    fontWeight: FontWeight.w600,
    ),
    ),
    ),
    );

  }
}
