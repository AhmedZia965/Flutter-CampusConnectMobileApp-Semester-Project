
import 'package:flutter/material.dart';

class MyProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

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

  final _formKey = GlobalKey<FormState>();

  String selectedSemester = '1';

  @override
  void initState() {
    super.initState();

    selectedSemester =
        widget.userData['semester']?.toString() ?? '1';
  }

  void saveProfile() {
    if (_formKey.currentState!.validate()) {
      // All fields are valid.
    }
  }

  InputDecoration inputDecoration(IconData icon, {String? hint}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: primaryColor),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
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
        iconTheme: const IconThemeData(color: primaryColor),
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

                      fieldLabel('Full Name'),

                      TextFormField(
                        initialValue: widget.userData['name'] ?? '',
                        readOnly: true,
                        decoration: inputDecoration(
                          Icons.person_outline,
                        ),
                      ),

                      const SizedBox(height: 18),

                      fieldLabel('Email Address'),

                      TextFormField(
                        initialValue: widget.userData['email'] ?? '',
                        readOnly: true,
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 18),

                      fieldLabel('Phone Number'),

                      TextFormField(
                        initialValue: widget.userData['phone'] ?? '',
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

                      fieldLabel('Semester'),

                      DropdownButtonFormField<String>(
                        initialValue: selectedSemester,
                        decoration: inputDecoration(
                          Icons.school_outlined,
                        ),
                        items: List.generate(
                          8,
                          (index) => DropdownMenuItem(
                            value: '${index + 1}',
                            child: Text('Semester ${index + 1}'),
                          ),
                        ),
                        onChanged: null,
                      ),

                      const SizedBox(height: 18),

                      fieldLabel('Date of Birth'),

                      TextFormField(
                        initialValue: widget.userData['dob'] ?? '',
                        readOnly: true,
                        decoration: inputDecoration(
                          Icons.calendar_month_outlined,
                          hint: 'Date of Birth',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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
