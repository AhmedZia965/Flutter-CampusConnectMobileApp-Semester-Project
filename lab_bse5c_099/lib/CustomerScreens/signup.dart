
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';

import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, UserCredential, FirebaseAuthException;

import '../FirestoreCrud/UserServices.dart';
import 'HomeScreen.dart';
import '../Models/User.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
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

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String selectedSemester = '1';

  bool isLoading = false;
  String message = '';
  bool isSuccess = false;

  // PASSWORD STRENGTH VARIABLES
  String passwordStrength = '';
  double passwordStrengthValue = 0;
  Color passwordStrengthColor = Colors.transparent;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // NAME VALIDATION
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name.';
    }

    String name = value.trim();

    if (name.length < 3) {
      return 'Name must contain at least 3 characters.';
    }

    if (name.length > 60) {
      return 'Name cannot exceed 60 characters.';
    }

    if (!RegExp(r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$")
        .hasMatch(name)) {
      return 'Enter a valid name using letters only.';
    }

    return null;
  }

  // EMAIL VALIDATION
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email.';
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

  // PHONE VALIDATION
  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number.';
    }

    String digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number (10-15 digits).';
    }

    return null;
  }

  // DATE OF BIRTH VALIDATION
  String? validateDob(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your date of birth.';
    }

    String dob = value.trim();

    final dobRegex = RegExp(
      r'^(\d{2})/(\d{2})/(\d{4})$',
    );

    if (!dobRegex.hasMatch(dob)) {
      return 'Use DD/MM/YYYY format.';
    }

    List<String> parts = dob.split('/');

    int day = int.parse(parts[0]);
    int month = int.parse(parts[1]);
    int year = int.parse(parts[2]);

    if (year < 1900) {
      return 'Please enter a valid birth year.';
    }

    DateTime date = DateTime(year, month, day);

    // Check whether the entered date actually exists.
    if (date.year != year ||
        date.month != month ||
        date.day != day) {
      return 'Please enter a valid date.';
    }

    if (date.isAfter(DateTime.now())) {
      return 'Date of birth cannot be in the future.';
    }

    return null;
  }

  // PASSWORD STRENGTH CHECK
  void checkPasswordStrength(String password) {
    int score = 0;

    if (password.isEmpty) {
      setState(() {
        passwordStrength = '';
        passwordStrengthValue = 0;
        passwordStrengthColor = Colors.transparent;
      });
      return;
    }

    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) score++;

    setState(() {
      if (score <= 2) {
        passwordStrength = 'Weak';
        passwordStrengthValue = 0.25;
        passwordStrengthColor = dangerColor;
      } else if (score <= 4) {
        passwordStrength = 'Medium';
        passwordStrengthValue = 0.65;
        passwordStrengthColor = warningColor;
      } else {
        passwordStrength = 'Strong';
        passwordStrengthValue = 1.0;
        passwordStrengthColor = accentTextColor;
      }
    });
  }

  // PASSWORD VALIDATION
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }

    if (value.length > 128) {
      return 'Password cannot exceed 128 characters.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter.';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Include at least one lowercase letter.';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one number.';
    }

    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      return 'Include at least one special character.';
    }

    return null;
  }

  // CONFIRM PASSWORD VALIDATION
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }

    if (value != passwordController.text) {
      return 'Passwords do not match.';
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

  Future<void> createAccount() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      // Create account in Firebase Authentication.
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Get the user's unique ID.
      String userId = userCredential.user!.uid;

      // Create User object.
      User newUser = User(
        uid: userId,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        dob: dobController.text.trim(),
        semester: selectedSemester,
      );

      // Save User object in Firestore.
      await userServices.createUser(newUser);

      if (!mounted) return;

      // Firebase automatically signs the user in after account creation.
      // Navigate to HomeScreen and remove previous screens.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        isSuccess = false;

        if (e.code == 'email-already-in-use') {
          message = 'This email is already registered.';
        } else if (e.code == 'weak-password') {
          message = 'Please choose a stronger password.';
        } else if (e.code == 'invalid-email') {
          message = 'Please enter a valid email.';
        } else {
          message = 'Account creation failed. Please try again.';
        }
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
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Container(
              width: 400,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(24),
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
                    Container(
                      height: 85,
                      width: 85,
                      decoration: BoxDecoration(
                        color: lightAccentColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        size: 42,
                        color: accentTextColor,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Join the CampusConnect community',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: secondaryTextColor,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // FULL NAME
                    TextFormField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 60,
                      decoration: inputDecoration(
                        'Full Name',
                        Icons.person_outline,
                      ).copyWith(counterText: ''),
                      validator: validateName,
                    ),

                    const SizedBox(height: 16),

                    // EMAIL
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      maxLength: 254,
                      decoration: inputDecoration(
                        'University Email',
                        Icons.mail_outline,
                      ).copyWith(counterText: ''),
                      validator: validateEmail,
                    ),

                    const SizedBox(height: 16),

                    // PHONE
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: inputDecoration(
                        'Phone Number',
                        Icons.phone_outlined,
                      ),
                      validator: validatePhone,
                    ),

                    const SizedBox(height: 16),

                    // DATE OF BIRTH
                    TextFormField(
                      controller: dobController,
                      keyboardType: TextInputType.datetime,
                      textInputAction: TextInputAction.next,
                      maxLength: 10,
                      decoration: inputDecoration(
                        'Date of Birth (DD/MM/YYYY)',
                        Icons.calendar_month_outlined,
                      ).copyWith(counterText: ''),
                      validator: validateDob,
                    ),

                    const SizedBox(height: 16),

                    // SEMESTER
                    DropdownButtonFormField<String>(
                      value: selectedSemester,
                      decoration: inputDecoration(
                        'Select Semester',
                        Icons.school_outlined,
                      ),
                      dropdownColor: cardColor,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: accentTextColor,
                      ),
                      items: List.generate(
                        8,
                        (index) => DropdownMenuItem<String>(
                          value: '${index + 1}',
                          child: Text(
                            'Semester ${index + 1}',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedSemester = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // PASSWORD
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      maxLength: 128,
                      decoration: inputDecoration(
                        'Password',
                        Icons.lock_outline,
                      ).copyWith(counterText: ''),
                      validator: validatePassword,
                      onChanged: (value) {
                        // Check password strength while typing.
                        checkPasswordStrength(value);

                        // Revalidate confirm password if already entered.
                        if (confirmPasswordController.text.isNotEmpty) {
                          _formKey.currentState!.validate();
                        }
                      },
                    ),

                    // PASSWORD STRENGTH INDICATOR
                    if (passwordStrength.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Password Strength',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),
                          ),
                          Text(
                            passwordStrength,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: passwordStrengthColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: passwordStrengthValue,
                          minHeight: 7,
                          backgroundColor: borderColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            passwordStrengthColor,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // CONFIRM PASSWORD
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      maxLength: 128,
                      decoration: inputDecoration(
                        'Confirm Password',
                        Icons.lock_reset_outlined,
                      ).copyWith(counterText: ''),
                      validator: validateConfirmPassword,
                    ),

                    const SizedBox(height: 24),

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

                    // CREATE ACCOUNT BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : createAccount,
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
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // LOGIN LINK
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'Already have an account?',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Log In',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accentTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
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
