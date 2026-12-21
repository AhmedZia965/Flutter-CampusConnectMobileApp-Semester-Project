
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';

import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, UserCredential, FirebaseAuthException;

import '../FirestoreCrud/UserServices.dart';
import 'HomeScreen.dart';
import '../Models/User.dart';
import '../Validators/AppValidators.dart';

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
  final GlobalKey<FormFieldState<String>> _confirmPasswordKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> _dobKey =
      GlobalKey<FormFieldState<String>>();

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

  // DATE OF BIRTH CALENDAR PICKER
  Future<void> pickDateOfBirth() async {
    FocusScope.of(context).unfocus();
    final picked = await AppValidators.pickDateOfBirth(
      context,
      currentValue: dobController.text,
    );
    if (picked == null || !mounted) return;
    final formatted = AppValidators.formatDateOfBirth(picked);
    dobController.text = formatted;
    // Mark the field as interacted with so live validation
    // re-runs and any error clears immediately.
    _dobKey.currentState?.didChange(formatted);
  }

  Future<void> createAccount() async {
    if (isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // Snapshot field values before any await, so edits during
    // loading cannot change what gets saved.
    final email = emailController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final dob = dobController.text.trim();
    final semester = selectedSemester;

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      // Create account in Firebase Authentication.
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final createdUser = userCredential.user;
      if (createdUser == null) {
        throw FirebaseAuthException(code: 'user-not-found');
      }

      User newUser = User(
        uid: createdUser.uid,
        name: name,
        email: email,
        phone: phone,
        dob: dob,
        semester: semester,
      );

      try {
        // Save User object in Firestore.
        await userServices.createUser(newUser);
      } catch (error) {
        // Roll back the Auth account so the email is not stuck
        // registered without a profile.
        try {
          await createdUser.delete();
        } catch (deleteError) {
          debugPrint('Auth rollback failed: $deleteError');
          try {
            await FirebaseAuth.instance.signOut();
          } catch (_) {}
        }
        rethrow;
      }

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
      debugPrint('Caught error in signup.dart: $e');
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
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      inputFormatters: AppValidators.nameOnly,
                      maxLength: 60,
                      decoration: inputDecoration(
                        'Full Name',
                        Icons.person_outline,
                      ).copyWith(counterText: ''),
                      validator: AppValidators.personName,
                    ),

                    const SizedBox(height: 16),

                    // EMAIL
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      inputFormatters: AppValidators.noSpaces,
                      maxLength: 254,
                      decoration: inputDecoration(
                        'University Email',
                        Icons.mail_outline,
                      ).copyWith(counterText: ''),
                      validator: AppValidators.email,
                    ),

                    const SizedBox(height: 16),

                    // PHONE
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.telephoneNumber,
                      ],
                      inputFormatters: AppValidators.phoneOnly,
                      maxLength: 16,
                      decoration: inputDecoration(
                        'Phone Number',
                        Icons.phone_outlined,
                      ).copyWith(counterText: ''),
                      validator: AppValidators.phonePk,
                    ),

                    const SizedBox(height: 16),

                    // DATE OF BIRTH (calendar picker, no typing)
                    TextFormField(
                      key: _dobKey,
                      controller: dobController,
                      readOnly: true,
                      onTap: pickDateOfBirth,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: inputDecoration(
                        'Select Date of Birth',
                        Icons.calendar_month_outlined,
                      ).copyWith(
                        suffixIcon: Icon(
                          Icons.arrow_drop_down,
                          color: accentTextColor,
                        ),
                      ),
                      validator: AppValidators.dateOfBirth,
                    ),

                    const SizedBox(height: 16),

                    // SEMESTER
                    DropdownButtonFormField<String>(
                      value: selectedSemester,
                      // No validator: the selection always defaults
                      // to a valid semester (1-8), so there is
                      // nothing to nag about live.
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
                      autofillHints: const [AutofillHints.newPassword],
                      maxLength: 128,
                      decoration: inputDecoration(
                        'Password',
                        Icons.lock_outline,
                      ).copyWith(counterText: ''),
                      validator: AppValidators.strongPassword,
                      onChanged: (value) {
                        // Check password strength while typing.
                        checkPasswordStrength(value);

                        // Revalidate confirm password live if it has
                        // been entered (or is already showing an error),
                        // without flagging untouched fields.
                        final FormFieldState<String>? confirmState =
                            _confirmPasswordKey.currentState;
                        if (confirmPasswordController.text.isNotEmpty ||
                            (confirmState?.hasError ?? false)) {
                          confirmState?.validate();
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
                      key: _confirmPasswordKey,
                      controller: confirmPasswordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      maxLength: 128,
                      decoration: inputDecoration(
                        'Confirm Password',
                        Icons.lock_reset_outlined,
                      ).copyWith(counterText: ''),
                      validator: (String? value) =>
                          AppValidators.confirmPassword(
                        value,
                        passwordController.text,
                      ),
                      onFieldSubmitted: (String value) {
                        if (!isLoading) {
                          createAccount();
                        }
                      },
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
