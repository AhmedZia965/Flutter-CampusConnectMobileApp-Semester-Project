
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../FirestoreCrud/UserServices.dart';
import 'LandingPage.dart';
import '../Models/User.dart';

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
  Color get backgroundColor => context.palette.background;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get borderColor => context.palette.border;
  Color get appBarColor => context.palette.appBar;
  Color get cardColor => context.palette.card;

  final UserServices userServices = UserServices();

  final _formKey = GlobalKey<FormState>();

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

    selectedSemester = widget.userData.semester.isEmpty
        ? '1'
        : widget.userData.semester;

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

  // UPDATE PROFILE IN FIRESTORE
  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) {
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
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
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
    final confirmPassword = confirmPasswordController.text;

    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all password fields.'),
        ),
      );
      return;
    }

    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'New password must be at least 6 characters.',
          ),
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New passwords do not match.'),
        ),
      );
      return;
    }

    if (currentPassword == newPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'New password must be different from current password.',
          ),
        ),
      );
      return;
    }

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
          content: Text('Password changed successfully!'),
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
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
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
        color: accentColor,
        size: 21,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: backgroundColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: accentColor,
          width: 1.5,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: borderColor,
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
      iconSize: 20,
      tooltip: isEditing ? 'Finish editing' : 'Edit',
      icon: Icon(
        isEditing
            ? Icons.check_circle_outline
            : Icons.edit_outlined,
        color: accentColor,
      ),
      onPressed: onPressed,
    );
  }

  // FIELD LABEL
  Widget fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: primaryColor,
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
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: primaryColor,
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
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PROFILE HEADER
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cardColor,
                          border: Border.all(
                            color: borderColor,
                            width: 1.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 55,
                          backgroundColor: lightAccentColor,
                          child: Icon(
                            Icons.person_rounded,
                            size: 58,
                            color: accentColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        'Personal Profile',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 6),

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

                const SizedBox(height: 30),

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
                            ),
                            child: Icon(
                              Icons.person_outline,
                              color: accentColor,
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
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Enter your name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // EMAIL
                      fieldLabel('Email Address'),

                      TextFormField(
                        initialValue: widget.userData.email,
                        readOnly: true,
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // PHONE
                      fieldLabel('Phone Number'),

                      TextFormField(
                        initialValue: widget.userData.phone,
                        readOnly: true,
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
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // SEMESTER
                      fieldLabel('Semester'),

                      DropdownButtonFormField<String>(
                        value: selectedSemester,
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
                        controller: dobController,
                        readOnly: !isDobEditing,
                        decoration: inputDecoration(
                          Icons.calendar_month_outlined,
                          hint: 'Date of Birth',
                          suffixIcon: editButton(
                            isEditing: isDobEditing,
                            onPressed: () {
                              setState(() {
                                isDobEditing = !isDobEditing;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Enter your date of birth';
                          }
                          return null;
                        },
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
                      backgroundColor: appBarColor,
                      disabledBackgroundColor:
                          Colors.grey.shade300,
                      foregroundColor: Colors.white,
                      disabledForegroundColor:
                          Colors.grey.shade600,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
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
                      foregroundColor: Colors.red,
                      side: const BorderSide(
                        color: Colors.red,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
