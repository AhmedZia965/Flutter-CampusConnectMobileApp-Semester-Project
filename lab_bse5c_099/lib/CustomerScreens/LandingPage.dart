
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'login.dart';
import 'signup.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});


  @override
  Widget build(BuildContext context) {
    final primaryColor = context.palette.primary;
    final accentColor = context.palette.accent;
    final onAccentColor = context.palette.onAccent;
    final accentTextColor = context.palette.accentText;
    final backgroundColor = context.palette.background;
    final cardColor = context.palette.card;
    final secondaryTextColor = context.palette.secondaryText;
    final borderColor = context.palette.border;
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 8,
              right: 8,
              child: ThemeToggleButton(iconColor: primaryColor),
            ),
            Center(
          child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                Container(
                  height: 115,
                  width: 115,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.12),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 65,
                    color: accentTextColor,
                  ),
                ),

                const SizedBox(height: 30),

                // APP NAME
                Text(
                  'CampusConnect',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 12),

                // DESCRIPTION
                Text(
                  'Your campus essentials, all in one place.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 45),

                // LOGIN BUTTON
                SizedBox(
                  width: 220,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: onAccentColor,
                      elevation: 3,
                      shadowColor: accentColor.withValues(alpha: 0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // CREATE ACCOUNT BUTTON
                SizedBox(
                  width: 220,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentTextColor,
                      backgroundColor: cardColor,
                      side: BorderSide(
                        color: accentTextColor,
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignUpScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                // FOOTER
                Text(
                  'CONNECT. DISCOVER. EXPERIENCE.',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
            ),
            ),
            ),
            ],
        ),
      ),
    );
  }
}
