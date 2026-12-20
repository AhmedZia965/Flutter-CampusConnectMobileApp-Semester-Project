import 'package:flutter/material.dart';

import '../FirestoreCrud/CampusNewsServices.dart';
import '../FirestoreCrud/UserServices.dart';
import '../Models/CampusNews.dart';
import '../Theme/AppTheme.dart';

/// Customer Campus News screen. Shows announcements uploaded by
/// the admin, newest first, each with its upload date and time.
class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    LastScreen.save('customer_news');

    final palette = context.palette;
    final primaryColor = palette.primary;
    final backgroundColor = palette.background;
    final textColor = palette.text;
    final supportingTextColor = palette.secondaryText;
    final lightAccentColor = palette.lightAccent;
    final cardColor = palette.card;
    final accentColor = palette.accent;
    final accentTextColor = palette.accentText;
    final dangerColor = palette.danger;
    final borderColor = palette.border;

    Widget buildEmptyState() {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: lightAccentColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                ),
                child: Icon(
                  Icons.newspaper_outlined,
                  size: 55,
                  color: accentTextColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No Campus News Yet',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Campus news and announcements will appear here '
                'when available.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: supportingTextColor,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildNewsCard(CampusNews news) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (news.hasImage)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Image.network(
                  news.imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 120,
                      color: lightAccentColor,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 40,
                        color: supportingTextColor,
                      ),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: lightAccentColor,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: borderColor),
                        ),
                        child: Icon(
                          Icons.campaign_outlined,
                          color: accentTextColor,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          news.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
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
                          Icons.schedule_outlined,
                          size: 14,
                          color: accentTextColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Uploaded ${news.formattedUploadTime}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    news.body,
                    style: TextStyle(
                      fontSize: 14,
                      color: textColor,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: primaryColor,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        actionsIconTheme: IconThemeData(color: primaryColor),
        title: Text(
          'Campus News',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<CampusNews>>(
        stream: CampusNewsServices().watchNews(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 52,
                      color: dangerColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Unable to load campus news.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Please try again later.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: supportingTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: accentColor),
            );
          }

          final List<CampusNews> newsList =
              snapshot.data ?? <CampusNews>[];

          if (newsList.isEmpty) {
            return buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: newsList.length,
            itemBuilder: (context, index) {
              return buildNewsCard(newsList[index]);
            },
          );
        },
      ),
    );
  }
}
