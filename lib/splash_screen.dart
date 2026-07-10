import 'dart:async';
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';
import 'dart:async';
import 'core/services/local_storage_service.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Future<void> checkOnboarding() async {

  bool isSeen =
      await LocalStorageService().isOnboardingSeen();

  await Future.delayed(
    const Duration(seconds: 2),
  );

  if (!mounted) return;

  if (isSeen) {
    Navigator.pushReplacementNamed(
      context,
      '/login',
    );
  } else {
    Navigator.pushReplacementNamed(
      context,
      '/onboarding',
    );
  }
}

  void initState() {
    super.initState();
      checkOnboarding();
    Timer(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    });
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