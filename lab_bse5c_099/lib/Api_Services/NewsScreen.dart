
import 'package:flutter/material.dart';

import '../Theme/AppTheme.dart';
import '../FirestoreCrud/UserServices.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});


  @override
  Widget build(BuildContext context) {
    LastScreen.save('customer_news');
    final primaryColor = context.palette.primary;
    final backgroundColor = context.palette.background;
    final textColor = context.palette.text;
    final supportingTextColor = context.palette.secondaryText;
    final lightAccentColor = context.palette.lightAccent;
    final cardColor = context.palette.card;
    final accentColor = context.palette.accent;
    final accentTextColor = context.palette.accentText;
    final borderColor = context.palette.border;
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

      body: Center(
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
                'Campus news and announcements will appear here when available.',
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
      ),
    );
  }
}
