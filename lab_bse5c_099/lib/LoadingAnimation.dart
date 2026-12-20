
import 'package:flutter/material.dart';

import 'Theme/AppTheme.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

import 'CustomerScreens/HomeScreen.dart';
import 'CustomerScreens/LandingPage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  Color get primaryColor => context.palette.primary;
  Color get accentColor => context.palette.accent;
  Color get backgroundColor => context.palette.background;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get secondaryTextColor => context.palette.secondaryText;

  late AnimationController animationController;
  late Animation<double> fadeAnimation;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    animationController.forward();

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                user != null
                    ? const HomeScreen()
                    : const LandingPage(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: fadeAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 105,
                width: 105,
                decoration: BoxDecoration(
                  color: lightAccentColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.school,
                  size: 55,
                  color: accentColor,
                ),
              ),

              const SizedBox(height: 25),

              Text(
                'CampusConnect',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Connecting students, building community',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: secondaryTextColor,
                ),
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    accentColor,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
