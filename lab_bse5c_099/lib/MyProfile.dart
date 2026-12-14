
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import 'dataservices.dart';
import 'login.dart';
import 'Models/User.dart';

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
  static const Color primaryColor = Color(0xFF203F89);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  final DataServices dataServices = DataServices();

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController dobController;

  String selectedSemester = '1';

  bool isLoading = false;

  // FIELD EDITING STATES
  bool isNameEditing = false;
  bool isSemesterEditing = false;
  bool isDobEditing = false;

  // ORIGINAL VALUES
  late String originalName;
  late String originalDob;
  late String originalSemester;

  // CHECK WHETHER ANY FIELD HAS CHANGED
  bool get hasChanges {
    return nameController.text.trim() != originalName ||
        dobController.text.trim() != originalDob ||
        selectedSemester != originalSemester;
  }

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.userData.name,
    );

    dobController = TextEditingController(
      text: widget.userData.dob,
    );

    selectedSemester = widget.userData.semester.isEmpty
        ? '1'
        : widget.userData.semester;

    // SAVE ORIGINAL VALUES
    originalName = nameController.text.trim();
    originalDob = dobController.text.trim();
    originalSemester = selectedSemester;

    // LISTEN FOR NAME AND DOB CHANGES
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

      // CREATE UPDATED USER OBJECT
      User updatedUser = User(
        uid: user.uid,
        name: nameController.text.trim(),
        email: widget.userData.email,
        phone: widget.userData.phone,
        dob: dobController.text.trim(),
        semester: selectedSemester,
      );

      // UPDATE USER IN FIRESTORE
      await dataServices.updateUser(updatedUser);

      // RESET ORIGINAL VALUES AFTER SUCCESSFUL UPDATE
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
        await auth.FirebaseAuth.instance.signOut();

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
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
      prefixIcon: Icon(icon, color: primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryColor,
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
      iconSize: 20,
      tooltip: isEditing ? 'Finish editing' : 'Edit',
      icon: Icon(
        isEditing ? Icons.check : Icons.edit,
        color: primaryColor,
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
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: primaryColor,
        ),
        title: const Text(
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
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 55,
                          backgroundColor: Color(0xFFE8F0FF),
                          child: Icon(
                            Icons.person_rounded,
                            size: 58,
                            color: primaryColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      const Text(
                        'Personal Profile',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Manage your personal information',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 22),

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

                      const SizedBox(height: 18),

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

                      const SizedBox(height: 18),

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
                          onPressed: () {},
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: primaryColor,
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

                      const SizedBox(height: 18),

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
                      backgroundColor: primaryColor,
                      disabledBackgroundColor: Colors.grey.shade300,
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.grey.shade600,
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
