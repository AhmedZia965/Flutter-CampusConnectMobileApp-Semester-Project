
import 'package:flutter/material.dart';

import 'Theme/AppTheme.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

import 'AdminScreen/AddCampusNewsScreen.dart';
import 'AdminScreen/AdminScreen.dart';
import 'AdminScreen/FeedbackNewsScreen.dart';
import 'AdminScreen/StudentFeedbackScreen.dart';
import 'AdminScreen/StockManagementScreen.dart';
import 'AdminScreen/ViewOrders.dart';
import 'Api_Services/NewsScreen.dart';
import 'CustomerScreens/HelpSupport.dart';
import 'CustomerScreens/HomeScreen.dart';
import 'CustomerScreens/LandingPage.dart';
import 'CustomerScreens/MyOrders.dart';
import 'CustomerScreens/MyProfile.dart';
import 'CustomerScreens/StockAlertsScreen.dart';
import 'FirestoreCrud/UserServices.dart';
import 'Models/User.dart' as app_user;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  Color get primaryColor => context.palette.primary;
  Color get accentColor => context.palette.accent;
  Color get onAccentColor => context.palette.onAccent;
  Color get accentTextColor => context.palette.accentText;
  Color get dangerColor => context.palette.danger;
  Color get dangerFillColor => context.palette.dangerFill;
  Color get warningColor => context.palette.warning;
  Color get infoColor => context.palette.info;
  Color get tealColor => context.palette.teal;
  Color get backgroundColor => context.palette.background;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get borderColor => context.palette.border;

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

    restoreSession();
  }

  /// Route after the splash based on the restored session.
  ///
  /// Waits for the first authStateChanges event instead of reading
  /// currentUser immediately, which can race session restoration on
  /// web refresh. Admins sign in through FirebaseAuth too, so a
  /// restored admin session must go to the Admin Dashboard, not the
  /// customer HomeScreen. The splash stays up for its usual
  /// 3 seconds while the session check runs alongside it.
  Future<void> restoreSession() async {
    User? user;
    try {
      final results = await Future.wait<dynamic>([
        Future<void>.delayed(const Duration(seconds: 3)),
        FirebaseAuth.instance
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 8)),
      ]);
      user = results[1] is User ? results[1] as User : null;
    } catch (error, stackTrace) {
      // Auth/session restore failing (offline, Firebase not ready)
      // must land on the landing screen, not hang or crash splash.
      debugPrint('Session restore failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      user = null;
    }

    if (!mounted) return;

    if (user == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LandingPage(),
        ),
      );
      return;
    }

    bool isAdmin = false;
    try {
      isAdmin = await UserServices()
          .isAdmin(user.uid)
          .timeout(const Duration(seconds: 5));
    } catch (error, stackTrace) {
      debugPrint('Admin check failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      // Transient Firestore failure: do not strand the user on the
      // splash and do not sign them out. Fall back to the customer
      // home, which is where a signed-in session landed before.
      isAdmin = false;
    }

    final lastScreen = await LastScreen.read();

    if (!mounted) return;

    // Restore the screen the user was on before refresh, with the
    // role home underneath so Back works. A saved admin screen is
    // only restored for a verified admin and a saved customer
    // screen only for a customer. Cart/checkout are not restored
    // (cart contents live in memory), so they fall back to Home.
    if (isAdmin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminScreen(),
        ),
      );

      if (lastScreen == 'admin_stock') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const StockManagementScreen(),
          ),
        );
      } else if (lastScreen == 'admin_orders') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ViewOrders(),
          ),
        );
      } else if (lastScreen == 'admin_feedback_news' ||
          lastScreen == 'admin_feedback' ||
          lastScreen == 'admin_add_news') {
        // Feedback/news screens sit on top of the hub, so restore
        // the hub underneath them for a working Back button.
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const FeedbackNewsScreen(),
          ),
        );

        if (lastScreen == 'admin_feedback') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const StudentFeedbackScreen(),
            ),
          );
        } else if (lastScreen == 'admin_add_news') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddCampusNewsScreen(),
            ),
          );
        }
      }
      return;
    }

    // Customer profile needs the profile document, like openProfile
    // on HomeScreen; if it cannot be loaded, fall back to Home.
    app_user.User? profileData;
    if (lastScreen == 'customer_profile') {
      try {
        profileData = await UserServices()
            .getUser(user.uid)
            .timeout(const Duration(seconds: 5));
      } catch (error, stackTrace) {
        debugPrint('Profile restore failed: $error');
        debugPrintStack(stackTrace: stackTrace);
        profileData = null;
      }

      if (!mounted) return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
    );

    Widget? restoredScreen;
    switch (lastScreen) {
      case 'customer_orders':
        restoredScreen = const MyOrdersScreen();
        break;
      case 'customer_profile':
        if (profileData != null) {
          restoredScreen = MyProfileScreen(userData: profileData);
        }
        break;
      case 'customer_stock_alerts':
        // Restored without the in-memory cart, so Add to Cart is
        // hidden here; alerts can still be viewed/dismissed.
        restoredScreen = const StockAlertsScreen();
        break;
      case 'customer_help':
        restoredScreen = const HelpSupportScreen();
        break;
      case 'customer_news':
        restoredScreen = const NewsScreen();
        break;
    }

    if (restoredScreen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => restoredScreen!,
        ),
      );
    }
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
                  border: Border.all(color: borderColor),
                ),
                child: Icon(
                  Icons.school,
                  size: 55,
                  color: accentTextColor,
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
