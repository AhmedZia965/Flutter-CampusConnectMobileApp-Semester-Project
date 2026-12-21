
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../FirestoreCrud/UserServices.dart';
import 'LandingPage.dart';
import '../Models/User.dart';
import '../Validators/AppValidators.dart';

class MyProfileScreen extends StatefulWidget {
  final User userData;

  const MyProfileScreen({
    super.key,
    required this.userData,
  });

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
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
  Color get appBarColor => context.palette.appBar;
  Color get cardColor => context.palette.card;

  final UserServices userServices = UserServices();

  final _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<String>> _dobKey =
      GlobalKey<FormFieldState<String>>();

  late TextEditingController nameController;
  late TextEditingController dobController;

  String selectedSemester = '1';

  bool isLoading = false;

  bool isNameEditing = false;
  bool isSemesterEditing = false;
  bool isDobEditing = false;

  late String originalName;
  late String originalDob;
  late String originalSemester;

  bool get hasChanges {
    return nameController.text.trim() != originalName ||
        dobController.text.trim() != originalDob ||
        selectedSemester != originalSemester;
  }

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_profile');

    nameController = TextEditingController(
      text: widget.userData.name,
    );

    dobController = TextEditingController(
      text: widget.userData.dob,
    );

    // Unknown stored values would crash the dropdown; clamp to 1-8.
    selectedSemester =
        const ['1', '2', '3', '4', '5', '6', '7', '8']
                .contains(widget.userData.semester.trim())
            ? widget.userData.semester.trim()
            : '1';

    originalName = nameController.text.trim();
    originalDob = dobController.text.trim();
    originalSemester = selectedSemester;

    nameController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    dobController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    super.dispose();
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

  // UPDATE PROFILE IN FIRESTORE
  Future<void> saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    auth.User? user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      User updatedUser = User(
        uid: user.uid,
        name: nameController.text.trim(),
        email: widget.userData.email,
        phone: widget.userData.phone,
        dob: dobController.text.trim(),
        semester: selectedSemester,
      );

      await userServices.updateUser(updatedUser);

      originalName = nameController.text.trim();
      originalDob = dobController.text.trim();
      originalSemester = selectedSemester;

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in MyProfile.dart: $error');
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $error'),
        ),
      );
    }
  }

  // CHANGE PASSWORD
  Future<void> changePassword() async {
    final TextEditingController currentPasswordController =
        TextEditingController();
    final TextEditingController newPasswordController =
        TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();
    final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();
    final GlobalKey<FormFieldState<String>> newPasswordKey =
        GlobalKey<FormFieldState<String>>();
    final GlobalKey<FormFieldState<String>> confirmPasswordKey =
        GlobalKey<FormFieldState<String>>();

    // Shared decoration for the three password fields, with the same
    // error borders as the rest of the profile form.
    InputDecoration passwordDecoration(String label) {
      return InputDecoration(
        labelText: label,
        counterText: '',
        filled: true,
        fillColor: backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentTextColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dangerColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dangerColor, width: 1.5),
        ),
      );
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: Form(
            key: passwordFormKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPasswordController,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.password],
                    maxLength: 128,
                    style: TextStyle(color: context.palette.text),
                    decoration: passwordDecoration('Current Password'),
                    validator: AppValidators.loginPassword,
                    onChanged: (String value) {
                      // "New must differ from current" depends on this
                      // field, so revalidate it live once entered.
                      final FormFieldState<String>? newState =
                          newPasswordKey.currentState;
                      if (newPasswordController.text.isNotEmpty ||
                          (newState?.hasError ?? false)) {
                        newState?.validate();
                      }
                    },
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    key: newPasswordKey,
                    controller: newPasswordController,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    maxLength: 128,
                    style: TextStyle(color: context.palette.text),
                    decoration: passwordDecoration('New Password'),
                    validator: (String? value) {
                      final String? strongError =
                          AppValidators.strongPassword(value);
                      if (strongError != null) {
                        return strongError;
                      }
                      if (value == currentPasswordController.text) {
                        return 'New password must be different from '
                            'current password.';
                      }
                      return null;
                    },
                    onChanged: (String value) {
                      final FormFieldState<String>? confirmState =
                          confirmPasswordKey.currentState;
                      if (confirmPasswordController.text.isNotEmpty ||
                          (confirmState?.hasError ?? false)) {
                        confirmState?.validate();
                      }
                    },
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    key: confirmPasswordKey,
                    controller: confirmPasswordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    maxLength: 128,
                    style: TextStyle(color: context.palette.text),
                    decoration:
                        passwordDecoration('Confirm New Password'),
                    validator: (String? value) =>
                        AppValidators.confirmPassword(
                      value,
                      newPasswordController.text,
                    ),
                    onFieldSubmitted: (String value) {
                      if ((passwordFormKey.currentState?.validate() ?? false)) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: secondaryTextColor,
              ),
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                // Stay in the dialog showing live errors until valid.
                if ((passwordFormKey.currentState?.validate() ?? false)) {
                  Navigator.pop(dialogContext, true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: onAccentColor,
              ),
              child: const Text('Update Password'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      currentPasswordController.dispose();
      newPasswordController.dispose();
      confirmPasswordController.dispose();
      return;
    }

    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;

    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    try {
      final user = auth.FirebaseAuth.instance.currentUser;

      if (user == null || user.email == null) {
        throw Exception('User not found.');
      }

      final credential = auth.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);

      await user.updatePassword(newPassword);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password changed successfully!', style: TextStyle(color: onAccentColor)),
          backgroundColor: accentColor,
        ),
      );
    } on auth.FirebaseAuthException catch (error) {
      if (!mounted) return;

      String message;

      if (error.code == 'wrong-password' ||
          error.code == 'invalid-credential') {
        message = 'Your current password is incorrect.';
      } else if (error.code == 'weak-password') {
        message = 'Please choose a stronger password.';
      } else if (error.code == 'requires-recent-login') {
        message =
            'Please log in again before changing your password.';
      } else {
        message = error.message ?? 'Failed to change password.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in MyProfile.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to change password: $error'),
        ),
      );
    }
  }

  // LOGOUT
  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: secondaryTextColor,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerFillColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await LastScreen.clear();
        await auth.FirebaseAuth.instance.signOut();

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const LandingPage(),
          ),
          (route) => false,
        );
      } catch (error) {
        debugPrint('Caught error in MyProfile.dart: $error');
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $error'),
          ),
        );
      }
    }
  }

  // INPUT DECORATION
  InputDecoration inputDecoration(
    IconData icon, {
    String? hint,
    Widget? suffixIcon,
  }) {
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
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: backgroundColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: accentTextColor,
          width: 1.5,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: borderColor,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: dangerColor,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: dangerColor,
          width: 1.5,
        ),
      ),
    );
  }

  // SMALL EDIT BUTTON
  Widget editButton({
    required bool isEditing,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      iconSize: 19,
      style: IconButton.styleFrom(
        backgroundColor: lightAccentColor,
        foregroundColor: accentTextColor,
      ),
      tooltip: isEditing ? 'Finish editing' : 'Edit',
      icon: Icon(
        isEditing
            ? Icons.check_circle_outline
            : Icons.edit_outlined,
        color: accentTextColor,
      ),
      onPressed: onPressed,
    );
  }

  // FIELD LABEL
  Widget fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: secondaryTextColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: primaryColor,
        ),
        actionsIconTheme: IconThemeData(color: primaryColor),
        shape: Border(
          bottom: BorderSide(color: borderColor),
        ),
        title: Text(
          'My Profile',
          style: TextStyle(
            color: primaryColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),

          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PROFILE HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cardColor,
                          border: Border.all(
                            color: accentColor,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: lightAccentColor,
                          child: widget.userData.name.trim().isEmpty
                              ? Icon(
                                  Icons.person_rounded,
                                  size: 48,
                                  color: accentTextColor,
                                )
                              : Text(
                                  widget.userData.name
                                      .trim()[0]
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.bold,
                                    color: accentTextColor,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.userData.name.trim().isEmpty
                            ? 'Personal Profile'
                            : widget.userData.name.trim(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.userData.email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: lightAccentColor,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 15,
                              color: accentTextColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Semester $selectedSemester',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: accentTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Manage your personal information',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // PERSONAL INFORMATION CARD
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: borderColor,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: lightAccentColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor),
                            ),
                            child: Icon(
                              Icons.person_outline,
                              color: accentTextColor,
                              size: 21,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Text(
                            'Personal Information',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // FULL NAME
                      fieldLabel('Full Name'),

                      TextFormField(
                        controller: nameController,
                        readOnly: !isNameEditing,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        inputFormatters: AppValidators.nameOnly,
                        maxLength: 60,
                        style: TextStyle(color: context.palette.text),
                        decoration: inputDecoration(
                          Icons.person_outline,
                          suffixIcon: editButton(
                            isEditing: isNameEditing,
                            onPressed: () {
                              setState(() {
                                isNameEditing = !isNameEditing;
                              });
                            },
                          ),
                        ).copyWith(counterText: ''),
                        validator: AppValidators.personName,
                      ),

                      const SizedBox(height: 20),

                      // EMAIL
                      fieldLabel('Email Address'),

                      // Read-only account email: intentionally not
                      // form-validated (cannot be edited here, so a
                      // validator could only block unrelated saves).
                      TextFormField(
                        initialValue: widget.userData.email,
                        readOnly: true,
                        autofillHints: const [AutofillHints.email],
                        style: TextStyle(color: context.palette.text),
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // PHONE
                      fieldLabel('Phone Number'),

                      // Read-only account phone: same reasoning as
                      // the email field above.
                      TextFormField(
                        initialValue: widget.userData.phone,
                        readOnly: true,
                        autofillHints: const [
                          AutofillHints.telephoneNumber,
                        ],
                        style: TextStyle(color: context.palette.text),
                        keyboardType: TextInputType.phone,
                        decoration: inputDecoration(
                          Icons.phone_outlined,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: changePassword,
                          child: Text(
                            'Change Password?',
                            style: TextStyle(
                              color: accentTextColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // SEMESTER
                      fieldLabel('Semester'),

                      DropdownButtonFormField<String>(
                        value: selectedSemester,
                        // No validator: the selection always defaults
                        // to a valid semester (1-8), so there is
                        // nothing to nag about live.
                        style: TextStyle(color: context.palette.text),
                        dropdownColor: cardColor,
                        iconEnabledColor: accentTextColor,
                        iconDisabledColor: secondaryTextColor,
                        decoration: inputDecoration(
                          Icons.school_outlined,
                          suffixIcon: editButton(
                            isEditing: isSemesterEditing,
                            onPressed: () {
                              setState(() {
                                isSemesterEditing =
                                    !isSemesterEditing;
                              });
                            },
                          ),
                        ),
                        items: List.generate(
                          8,
                          (index) => DropdownMenuItem(
                            value: '${index + 1}',
                            child: Text(
                              'Semester ${index + 1}',
                              style: TextStyle(
                                color: context.palette.text,
                              ),
                            ),
                          ),
                        ),
                        onChanged: isSemesterEditing
                            ? (value) {
                                if (value != null) {
                                  setState(() {
                                    selectedSemester = value;
                                  });
                                }
                              }
                            : null,
                      ),

                      const SizedBox(height: 20),

                      // DATE OF BIRTH
                      fieldLabel('Date of Birth'),

                      TextFormField(
                        key: _dobKey,
                        controller: dobController,
                        // Always read-only: the date is chosen from
                        // the calendar, never typed, so no keyboard.
                        readOnly: true,
                        onTap: isDobEditing ? pickDateOfBirth : null,
                        style: TextStyle(color: context.palette.text),
                        decoration: inputDecoration(
                          Icons.calendar_month_outlined,
                          hint: 'Select date of birth',
                          suffixIcon: editButton(
                            isEditing: isDobEditing,
                            onPressed: () {
                              if (isDobEditing) {
                                setState(() {
                                  isDobEditing = false;
                                });
                              } else {
                                setState(() {
                                  isDobEditing = true;
                                });
                                pickDateOfBirth();
                              }
                            },
                          ),
                        ),
                        validator: AppValidators.dateOfBirth,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // UPDATE PROFILE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: (isLoading || !hasChanges)
                        ? null
                        : saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      disabledBackgroundColor: lightAccentColor,
                      foregroundColor: onAccentColor,
                      disabledForegroundColor: accentTextColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: accentTextColor,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Update Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                // LOGOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dangerColor,
                      backgroundColor: cardColor,
                      side: BorderSide(
                        color: dangerColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
