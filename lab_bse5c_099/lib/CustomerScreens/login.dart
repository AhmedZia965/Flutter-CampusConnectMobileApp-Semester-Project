
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';

import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, UserCredential, FirebaseAuthException;

import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseException;

import 'signup.dart';
import '../FirestoreCrud/UserServices.dart';
import 'HomeScreen.dart';
import '../AdminScreen/AdminLoginScreen.dart';
import '../Models/User.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
  Color get cardColor => context.palette.card;
  Color get textColor => context.palette.text;
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get borderColor => context.palette.border;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get appBarColor => context.palette.appBar;

  final _formKey = GlobalKey<FormState>();

  final UserServices userServices = UserServices();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool isLoading = false;
  String message = '';
  bool isSuccess = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // EMAIL VALIDATION
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address.';
    }

    String email = value.trim();

    if (email.length > 254) {
      return 'Email address is too long.';
    }

    if (email.contains(' ')) {
      return 'Email cannot contain spaces.';
    }

    if (email.contains('..')) {
      return 'Email cannot contain consecutive dots.';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9_%+-]+(?:\.[a-zA-Z0-9_%+-]+)*@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  // PASSWORD VALIDATION
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (value.length > 20) {
      return 'Password cannot exceed 20 characters.';
    }

    return null;
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: secondaryTextColor,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: accentTextColor,
        size: 21,
      ),
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: accentTextColor,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: dangerColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: dangerColor,
          width: 1.5,
        ),
      ),
    );
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      String userId = userCredential.user!.uid;

      User? userData = await userServices.getUser(userId);

      if (!mounted) return;

      if (userData != null) {

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
          (route) => false,
        );
      } else {
        setState(() {
          isSuccess = false;
          message = 'Account found, but user profile was not found.';
        });
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        isSuccess = false;

        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          message = 'Incorrect email or password.';
        } else if (e.code == 'invalid-email') {
          message = 'Please enter a valid email address.';
        } else if (e.code == 'too-many-requests') {
          message = 'Too many attempts. Please try again later.';
        } else {
          message = 'Login failed. Please try again.';
        }
      });
    } on FirebaseException {
      if (!mounted) return;

      setState(() {
        isSuccess = false;
        message = 'Unable to retrieve your profile from the database.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSuccess = false;
        message = 'Something went wrong. Please try again.';
      });

      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: const Text(
          'CampusConnect',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 25),
            child: Container(
              width: 400,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),

                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: lightAccentColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                      ),
                      child: Icon(
                        Icons.school,
                        size: 52,
                        color: accentTextColor,
                      ),
                    ),

                    const SizedBox(height: 22),

                    Text(
                      'CampusConnect',
                      style: TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Welcome back, Student!',
                      style: TextStyle(
                        fontSize: 15,
                        color: secondaryTextColor,
                      ),
                    ),

                    const SizedBox(height: 38),

                    // EMAIL FIELD
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      maxLength: 254,
                      validator: validateEmail,
                      decoration: inputDecoration(
                        'University Email',
                        Icons.mail_outline,
                      ).copyWith(
                        counterText: '',
                      ),
                      onChanged: (value) {
                        if (message.isNotEmpty) {
                          setState(() {
                            message = '';
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // PASSWORD FIELD
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: validatePassword,
                      decoration: inputDecoration(
                        'Password',
                        Icons.lock_outline,
                      ),
                      onChanged: (value) {
                        if (message.isNotEmpty) {
                          setState(() {
                            message = '';
                          });
                        }
                      },
                      onFieldSubmitted: (value) {
                        if (!isLoading) {
                          login();
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    if (message.isNotEmpty) ...[
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSuccess ? accentTextColor : dangerColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: onAccentColor,
                          disabledBackgroundColor: accentColor,
                          disabledForegroundColor: onAccentColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: onAccentColor,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Log In',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // SIGN UP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            "Don't have an account?",
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SignUpScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Sign Up',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accentTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // ADMIN LOGIN
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const AdminLoginScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Admin Login',
                        style: TextStyle(
                          fontSize: 12,
                          color: accentTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    // GUEST LOGIN
                    TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      child: Text(
                        'Continue as Guest',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
