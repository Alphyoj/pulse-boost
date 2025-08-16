import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../utils/validators.dart';
import 'forgot_password_page.dart';
import 'signup_page.dart';
import 'package:social_media_app/utils/colors.dart';

enum LoginMode { email, phone }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneFormKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  LoginMode _mode = LoginMode.email;
  String? verificationId;

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('lib/assets/logo.png', height: 80),
                    const SizedBox(height: 10),
                    const Text(
                      "Login",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.progressBackground),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Please enter your login details",
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    ToggleButtons(
                      borderRadius: BorderRadius.circular(8),
                      isSelected: [_mode == LoginMode.email, _mode == LoginMode.phone],
                      onPressed: (index) {
                        setState(() {
                          _mode = index == 0 ? LoginMode.email : LoginMode.phone;
                        });
                      },
                      children: const [
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text("Email Login")),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text("Phone Login")),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_mode == LoginMode.email) buildEmailLogin(authViewModel),
              if (_mode == LoginMode.phone) buildPhoneLogin(authViewModel),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? ", style: TextStyle(color: AppColors.textPrimary)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                    child: const Text("Sign Up", style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildEmailLogin(AuthViewModel authViewModel) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: _boxDecoration(),
          child: Form(
            key: _emailFormKey,
            child: Column(
              children: [
                field("Email Address", emailController, validator: Validators.validateEmail),
                field("Password", passwordController, isObscure: true, validator: Validators.validatePassword),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
              },
              child: const Text("Forgot Password?", style: TextStyle(color: AppColors.blue)),
            ),
          ),
        ),
        authViewModel.isLoading
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_emailFormKey.currentState!.validate()) return;

                      final user = await authViewModel.loginWithEmail(
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );

                      if (user != null) {
                        final hasCompleted = await authViewModel.hasCompletedDashboardTasks();
                        if (hasCompleted) {
                          Navigator.pushReplacementNamed(context, '/home');
                        } else {
                          Navigator.pushReplacementNamed(context, '/dashboard');
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login Failed")));
                      }
                    },
                    style: _buttonStyle(),
                    child: const Text("Login", style: TextStyle(color: AppColors.white, fontSize: 18)),
                  ),
                ),
              ),
      ],
    );
  }

  Widget buildPhoneLogin(AuthViewModel authViewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: _boxDecoration(),
      child: Form(
        key: _phoneFormKey,
        child: Column(
          children: [
            field("Phone Number", phoneController, keyboardType: TextInputType.phone),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: authViewModel.isLoading
                  ? null
                  : () async {
                      final number = phoneController.text.trim();
                      if (number.isEmpty || number.length < 10) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter valid phone number")));
                        return;
                      }
                      await authViewModel.sendOTP(number, context);
                    },
              style: _buttonStyle(),
              child: authViewModel.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Send OTP", style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter OTP"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                if (otpController.text.isEmpty) return;

                final success = await authViewModel.verifyOTP(authViewModel.currentUser?.uid ?? '', otpController.text.trim());

                if (success) {
                  final hasCompleted = await authViewModel.hasCompletedDashboardTasks();
                  if (hasCompleted) {
                    Navigator.pushReplacementNamed(context, '/home');
                  } else {
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid OTP")));
                }
              },
              style: _buttonStyle(),
              child: const Text("Verify & Login"),
            ),
          ],
        ),
      ),
    );
  }

  Widget field(String hint, TextEditingController controller, {bool isObscure = false, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        obscureText: isObscure,
        validator: validator ?? (val) => val == null || val.isEmpty ? 'Required' : null,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4))),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red, width: 2.0)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.blue,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 15),
      minimumSize: const Size(double.infinity, 50),
    );
  }
}
