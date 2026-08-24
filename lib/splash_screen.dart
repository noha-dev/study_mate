import 'package:flutter/material.dart';
import 'package:study_mate/core/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final auth = AuthService.instance;

    if (!mounted) return;

    final route = !auth.onboardingSeen
        ? '/onboarding'
        : auth.isLoggedIn
        ? '/main'
        : '/login';
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.asset(
          'asset/WhatsApp Image 2026-07-10 at 19.18.19.jpeg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
