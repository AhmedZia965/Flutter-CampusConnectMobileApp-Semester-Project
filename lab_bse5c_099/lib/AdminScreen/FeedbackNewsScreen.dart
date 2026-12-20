import 'package:flutter/material.dart';

import '../FirestoreCrud/UserServices.dart';
import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import 'AddCampusNewsScreen.dart';
import 'StudentFeedbackScreen.dart';

/// Hub opened from the dashboard Feedback button. Gives the admin
/// two options: read student feedback, or upload campus news that
/// customers see on their Campus News screen.
class FeedbackNewsScreen extends StatefulWidget {
  const FeedbackNewsScreen({super.key});

  @override
  State<FeedbackNewsScreen> createState() => _FeedbackNewsScreenState();
}

class _FeedbackNewsScreenState extends State<FeedbackNewsScreen>
    with RouteAware {
  Color get primaryColor => context.palette.primary;
  Color get accentTextColor => context.palette.accentText;
  Color get backgroundColor => context.palette.background;
  Color get textColor => context.palette.text;
  Color get secondaryColor => context.palette.secondaryText;
  Color get cardColor => context.palette.card;
  Color get borderColor => context.palette.border;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get appBarColor => context.palette.appBar;

  @override
  void initState() {
    super.initState();
    LastScreen.save('admin_feedback_news');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      LastScreen.routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    LastScreen.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Back on the hub: it is the current screen again.
    LastScreen.save('admin_feedback_news');
  }

  void openFeedback() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StudentFeedbackScreen(),
      ),
    );
  }

  void openAddNews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCampusNewsScreen(),
      ),
    );
  }

  Widget buildOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: lightAccentColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                icon,
                color: accentTextColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: secondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Feedback & News',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'What would you like to do?',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Read what students are saying, or post an announcement '
            'for everyone on campus.',
            style: TextStyle(
              fontSize: 13,
              color: secondaryColor,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          buildOption(
            icon: Icons.feedback_outlined,
            title: 'Student Feedback',
            subtitle: 'Read feedback submitted by students',
            onTap: openFeedback,
          ),
          const SizedBox(height: 14),
          buildOption(
            icon: Icons.newspaper_outlined,
            title: 'Upload Campus News',
            subtitle: 'Post an announcement customers see on '
                'their Campus News screen',
            onTap: openAddNews,
          ),
        ],
      ),
    );
  }
}
