import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../auth/login_page.dart';
import '../home/dashboard_page.dart';
import '../home/home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final isLoggedIn = await authViewModel.getLoginStatus();
    final uid = authViewModel.currentUser?.uid;

    if (isLoggedIn && uid != null) {
      // Ensure current UID is saved correctly
      await authViewModel.saveCurrentUID(uid);

      final hasCompletedTasks = await authViewModel.hasCompletedDashboardTasks();
      debugPrint('User: $uid | Tasks completed: $hasCompletedTasks');

      if (hasCompletedTasks) {
        _navigateTo(const HomePage());
      } else {
        _navigateTo(const DashboardPage());
      }
    } else {
      _navigateTo(const LoginPage());
    }
  }

  void _navigateTo(Widget page) {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: Image(
            image: AssetImage('lib/assets/logo.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
