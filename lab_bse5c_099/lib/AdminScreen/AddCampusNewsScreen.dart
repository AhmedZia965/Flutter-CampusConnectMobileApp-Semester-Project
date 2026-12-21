import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../FirestoreCrud/CampusNewsServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/CampusNews.dart';
import '../Theme/AppTheme.dart';
import '../Theme/ThemeController.dart';
import '../Validators/AppValidators.dart';

/// Admin screen for uploading campus news. Published announcements
/// appear live on the customer Campus News screen with their
/// upload date and time. Previously uploaded news is listed below
/// the form so the admin can remove an announcement.
class AddCampusNewsScreen extends StatefulWidget {
  const AddCampusNewsScreen({super.key});

  @override
  State<AddCampusNewsScreen> createState() => _AddCampusNewsScreenState();
}

class _AddCampusNewsScreenState extends State<AddCampusNewsScreen> {
  Color get primaryColor => context.palette.primary;
  Color get accentColor => context.palette.accent;
  Color get onAccentColor => context.palette.onAccent;
  Color get accentTextColor => context.palette.accentText;
  Color get dangerColor => context.palette.danger;
  Color get dangerFillColor => context.palette.dangerFill;
  Color get backgroundColor => context.palette.background;
  Color get textColor => context.palette.text;
  Color get secondaryColor => context.palette.secondaryText;
  Color get cardColor => context.palette.card;
  Color get borderColor => context.palette.border;
  Color get lightAccentColor => context.palette.lightAccent;
  Color get appBarColor => context.palette.appBar;

  final CampusNewsServices newsServices = CampusNewsServices();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  bool isPublishing = false;
  String? deletingNewsId;

  @override
  void initState() {
    super.initState();
    LastScreen.save('admin_add_news');
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration({
    required String label,
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(icon, color: accentTextColor),
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accentTextColor, width: 1.6),
      ),
      errorStyle: TextStyle(color: dangerColor),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dangerColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dangerColor, width: 1.6),
      ),
      counterStyle: TextStyle(color: secondaryColor),
    );
  }

  /// Live validity for enabling Publish; publishNews() still runs
  /// form validate() as the final gate.
  bool get isNewsFormValid =>
      AppValidators.newsTitle(titleController.text) == null &&
      AppValidators.newsBody(bodyController.text) == null;

  Future<void> publishNews() async {
    if (isPublishing) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    final User? admin = FirebaseAuth.instance.currentUser;
    if (admin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in as admin to upload news.'),
        ),
      );
      return;
    }

    setState(() {
      isPublishing = true;
    });

    try {
      await newsServices.addNews(
        CampusNews(
          title: titleController.text.trim(),
          body: bodyController.text.trim(),
          createdBy: admin.uid,
          createdByEmail: admin.email ?? '',
        ),
      );

      if (!mounted) return;

      titleController.clear();
      bodyController.clear();
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentColor,
          content: Text(
            'Campus news published.',
            style: TextStyle(color: onAccentColor),
          ),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in AddCampusNewsScreen.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: dangerFillColor,
          content: Text(
            'Failed to publish news. Check Firestore rules.',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPublishing = false;
        });
      }
    }
  }

  Future<void> confirmDelete(CampusNews news) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: borderColor),
          ),
          title: Text(
            'Delete News',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Remove "${news.title}" from the customer '
            'Campus News screen?',
            style: TextStyle(color: textColor, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: secondaryColor),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerFillColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || news.id == null || !mounted) return;

    setState(() {
      deletingNewsId = news.id;
    });

    try {
      await newsServices.deleteNews(news.id ?? '');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentColor,
          content: Text(
            'News deleted.',
            style: TextStyle(color: onAccentColor),
          ),
        ),
      );
    } catch (error) {
      debugPrint('Caught error in AddCampusNewsScreen.dart: $error');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: dangerFillColor,
          content: Text(
            'Failed to delete news. Check Firestore rules.',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          deletingNewsId = null;
        });
      }
    }
  }

  Widget buildUploadedNews() {
    return StreamBuilder<List<CampusNews>>(
      stream: newsServices.watchNews(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              'Unable to load uploaded news. '
              'Check Firestore rules for the campusNews collection.',
              style: TextStyle(color: dangerColor, height: 1.45),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(color: accentColor),
            ),
          );
        }

        final List<CampusNews> newsList =
            snapshot.data ?? <CampusNews>[];

        if (newsList.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.newspaper_outlined,
                  size: 40,
                  color: secondaryColor,
                ),
                const SizedBox(height: 10),
                Text(
                  'No news uploaded yet',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Published announcements will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: newsList.map((news) {
            final bool isDeleting = deletingNewsId == news.id;

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: lightAccentColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      Icons.newspaper_outlined,
                      color: accentTextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          news.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              size: 14,
                              color: secondaryColor,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                news.formattedUploadTime,
                                style: TextStyle(
                                  color: secondaryColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          news.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete news',
                    onPressed:
                        isDeleting ? null : () => confirmDelete(news),
                    icon: isDeleting
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: dangerColor,
                            ),
                          )
                        : Icon(
                            Icons.delete_outline,
                            color: dangerColor,
                          ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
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
          'Upload Campus News',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          18,
          18,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: lightAccentColor,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: borderColor),
                          ),
                          child: Icon(
                            Icons.campaign_outlined,
                            color: accentTextColor,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New Announcement',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Customers will see this with the '
                                'upload date and time.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: secondaryColor,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: titleController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLength: 150,
                      textCapitalization:
                          TextCapitalization.sentences,
                      style: TextStyle(color: textColor),
                      decoration: fieldDecoration(
                        label: 'News Title',
                        hint: 'e.g. Library timings extended',
                        icon: Icons.title_outlined,
                      ),
                      validator: AppValidators.newsTitle,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: bodyController,
                      minLines: 4,
                      maxLines: 8,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      maxLength: 5000,
                      textCapitalization:
                          TextCapitalization.sentences,
                      style: TextStyle(color: textColor),
                      decoration: fieldDecoration(
                        label: 'News Details',
                        hint: 'Write the announcement details...',
                        icon: Icons.article_outlined,
                      ),
                      validator: AppValidators.newsBody,
                    ),
                    const SizedBox(height: 20),
                    AnimatedBuilder(
                      animation: Listenable.merge(<Listenable>[
                        titleController,
                        bodyController,
                      ]),
                      builder: (BuildContext context, Widget? child) {
                        final bool canPublish =
                            !isPublishing && isNewsFormValid;
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: canPublish ? publishNews : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: onAccentColor,
                              disabledBackgroundColor: borderColor,
                              // Readable while disabled/invalid.
                              disabledForegroundColor: textColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: isPublishing
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: onAccentColor,
                                    ),
                                  )
                                : const Icon(Icons.publish_outlined),
                            label: Text(
                              isPublishing
                                  ? 'Publishing...'
                                  : 'Publish News',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Uploaded News',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Newest first, exactly as customers see it.',
              style: TextStyle(
                fontSize: 13,
                color: secondaryColor,
              ),
            ),
            const SizedBox(height: 14),
            buildUploadedNews(),
          ],
        ),
      ),
    );
  }
}
