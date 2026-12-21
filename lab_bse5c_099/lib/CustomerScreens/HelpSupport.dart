
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../FirestoreCrud/UserServices.dart';
import '../Validators/AppValidators.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {

  @override
  void initState() {
    super.initState();
    LastScreen.save('customer_help');
  }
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
  Color get secondaryTextColor => context.palette.secondaryText;
  Color get cardColor => context.palette.card;
  Color get borderColor => context.palette.border;

  final TextEditingController feedbackController = TextEditingController();

  bool isSubmitting = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Live validity for the submit button: shared feedback rules
  // (5-1000 chars) plus the existing 300-word cap.
  bool get isFeedbackValid =>
      AppValidators.feedback(feedbackController.text) == null &&
      wordCount <= 300;

  int get wordCount {
    final text = feedbackController.text.trim();

    if (text.isEmpty) {
      return 0;
    }

    return text.split(RegExp(r'\s+')).length;
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  Future<void> submitFeedback() async {
    if (isSubmitting) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final feedback = feedbackController.text.trim();

    if (wordCount > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback cannot exceed 300 words.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to submit feedback.'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final userDocument = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      var name = (
        userDocument.data()?['name'] ?? user.displayName ?? ''
      ).toString().trim();
      if (name.isEmpty) {
        name = user.email ?? 'Customer';
      }

      await FirebaseFirestore.instance
          .collection('feedbacks')
          .add({
        'name': name,
        'feedback': feedback,
        'userId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      feedbackController.clear();

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Feedback submitted successfully!', style: TextStyle(color: onAccentColor)),
          backgroundColor: accentColor,
        ),
      );
    } catch (e) {
      debugPrint('Caught error in HelpSupport.dart: $e');
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit feedback: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryColor,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        actionsIconTheme: IconThemeData(color: primaryColor),
        title: Text(
          'Help & Support',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'How can we help you?',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Find answers to common questions below.',
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 10),

            faqTile(
              question: 'How can I create an account?',
              answer:
                  'Go to the Sign Up page, enter your details and create your CampusConnect account.',
            ),

            faqTile(
              question: 'How can I place an order?',
              answer:
                  'Browse products, add items to your cart and proceed with your order.',
            ),

            faqTile(
              question: 'How can I check my orders?',
              answer:
                  'Open the menu and select My Orders.',
            ),

            faqTile(
              question: 'Can I cancel my order?',
              answer:
                  'Contact the campus support team for order cancellation.',
            ),

            faqTile(
              question: 'What if I forget my password?',
              answer:
                  'Go to your Profile page and press Forgot Password to reset your password.',
            ),

            const SizedBox(height: 22),

            Text(
              'Contact Support',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              color: cardColor,
              elevation: 0,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.email_outlined,
                      color: accentTextColor,
                    ),
                    title: const Text('Email Support'),
                    subtitle: const Text(
                      'support@campusconnect.com',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.phone_outlined,
                      color: accentTextColor,
                    ),
                    title: Text('Phone Support'),
                    subtitle: Text('Contact campus support'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'Submit Feedback',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              color: cardColor,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                  children: [
                    TextFormField(
                      controller: feedbackController,
                      maxLines: 4,
                      maxLength: 1000,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      validator: AppValidators.feedback,
                      onChanged: (String value) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Write your feedback...',
                        counterText: '',
                        filled: true,
                        fillColor: backgroundColor,
                        border: const OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: accentTextColor,
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: dangerColor),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: dangerColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '$wordCount/300 words \u2022 '
                        '${feedbackController.text.trim().length}/1000 characters',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (isSubmitting || !isFeedbackValid)
                            ? null
                            : submitFeedback,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: onAccentColor,
                          disabledBackgroundColor: accentColor,
                          disabledForegroundColor: onAccentColor,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                        child: isSubmitting
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: onAccentColor,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Submit Feedback'),
                      ),
                    ),
                  ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            Center(
              child: Text(
                'CampusConnect v1.0.0',
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget faqTile({
    required String question,
    required String answer,
  }) {
    return Card(
      color: cardColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        iconColor: accentTextColor,
        collapsedIconColor: secondaryTextColor,
        title: Text(
          question,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                answer,
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
