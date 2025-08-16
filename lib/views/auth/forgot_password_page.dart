import 'package:flutter/material.dart';
import 'dart:math';
import '../../utils/validators.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? generatedOTP;
  bool otpSent = false;
  bool otpVerified = false;

  void _sendOTP() {
    final email = emailController.text.trim();
    final emailError = Validators.validateEmail(email);

    if (emailError != null) {
      _showSnackbar(emailError);
      return;
    }

    setState(() {
      generatedOTP = _generateOTP();
      otpSent = true;
    });

    // Mock sending OTP (replace this with email service integration)
    debugPrint("OTP sent to $email: $generatedOTP");
    _showSnackbar("OTP sent to $email");
  }

  String _generateOTP() {
    final rand = Random();
    return (100000 + rand.nextInt(900000)).toString();
  }

  void _verifyOTP() {
    final enteredOTP = otpController.text.trim();
    if (enteredOTP.length != 6 || int.tryParse(enteredOTP) == null) {
      _showSnackbar("Please enter a valid 6-digit code");
      return;
    }

    if (enteredOTP != generatedOTP) {
      _showSnackbar("Incorrect OTP");
      return;
    }

    setState(() {
      otpVerified = true;
    });
    _showSnackbar("OTP verified. Please set a new password.");
  }

  void _resetPassword() {
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showSnackbar("Please fill all fields");
      return;
    }

    if (!RegExp(r'[A-Z]').hasMatch(newPassword)) {
      _showSnackbar("Please add at least one capital letter");
      return;
    }

    if (!RegExp(r'[&@#]').hasMatch(newPassword)) {
      _showSnackbar("Password must include at least one special character: & @ #");
      return;
    }

    if (newPassword.length < 6) {
      _showSnackbar("Password must be at least 6 characters long");
      return;
    }

    if (newPassword != confirmPassword) {
      _showSnackbar("Passwords do not match. Please enter correctly");
      return;
    }

    // Here you'd update the password in Firebase (mock for now)
    debugPrint("Password reset successful for ${emailController.text.trim()}");
    _showSnackbar("Password reset successfully. Please log in");
    Navigator.pop(context); // Back to login
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            if (!otpSent) ...[
              const Text("Enter your registered email to receive an OTP."),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _sendOTP,
                child: const Text("Send OTP"),
              ),
            ] else if (!otpVerified) ...[
              const Text("Enter the 6-digit OTP sent to your email."),
              const SizedBox(height: 20),
              TextField(
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: "OTP",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _verifyOTP,
                child: const Text("Verify"),
              ),
            ] else ...[
              const Text("Enter your new password below."),
              const SizedBox(height: 20),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "New Password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _resetPassword,
                child: const Text("Reset Password"),
              ),
            ]
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
