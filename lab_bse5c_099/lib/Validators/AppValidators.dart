import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared, strong form validators used by every input in the app.
///
/// One home for the rules keeps signup, login, profile, checkout, admin
/// and news forms validating the same way. Every validator trims
/// whitespace first (except passwords, where spaces may be intentional)
/// and returns a specific, user-facing message or null when valid.
class AppValidators {
  AppValidators._();

  // ------------------------------------------------------------------
  // Input formatters
  // ------------------------------------------------------------------

  /// Digits only (stock quantity, whole-rupee price).
  static final List<TextInputFormatter> digitsOnly = [
    FilteringTextInputFormatter.digitsOnly,
  ];

  /// Letters, spaces, apostrophes and hyphens (person names).
  static final List<TextInputFormatter> nameOnly = [
    FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s'\-]")),
  ];

  /// Phone characters: digits, +, spaces and dashes.
  static final List<TextInputFormatter> phoneOnly = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s\-]')),
  ];

  /// No whitespace at all (email addresses).
  static final List<TextInputFormatter> noSpaces = [
    FilteringTextInputFormatter.deny(RegExp(r'\s')),
  ];

  // ------------------------------------------------------------------
  // Generic text
  // ------------------------------------------------------------------

  /// Required text with a trimmed length range.
  static String? requiredText(
    String? value, {
    required String label,
    int minLength = 1,
    int maxLength = 500,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter $label.';
    }
    if (text.length < minLength) {
      return '${_capitalise(label)} must be at least $minLength characters.';
    }
    if (text.length > maxLength) {
      return '${_capitalise(label)} cannot exceed $maxLength characters.';
    }
    return null;
  }

  static String _capitalise(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  // ------------------------------------------------------------------
  // Identity
  // ------------------------------------------------------------------

  /// Person name: 3-60 chars, letters with single spaces/'/- between.
  static String? personName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Please enter your name.';
    }
    if (name.length < 3) {
      return 'Name must contain at least 3 characters.';
    }
    if (name.length > 60) {
      return 'Name cannot exceed 60 characters.';
    }
    if (!RegExp(r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$").hasMatch(name)) {
      return 'Enter a valid name using letters only.';
    }
    return null;
  }

  /// Email: strict format, no spaces or consecutive dots, max 254.
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Please enter your email address.';
    }
    if (email.length > 254) {
      return 'Email address is too long.';
    }
    if (email.contains(' ')) {
      return 'Email cannot contain spaces.';
    }
    if (email.contains('..')) {
      return 'Email cannot contain consecutive dots.';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9_%+-]+(?:\.[a-zA-Z0-9_%+-]+)*@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
    );
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    // Final domain label must look like a TLD (letters, 2+).
    final tld = email.split('.').last;
    if (!RegExp(r'^[a-zA-Z]{2,}$').hasMatch(tld)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Pakistani mobile: 03XXXXXXXXX, 923XXXXXXXXX or +923XXXXXXXXX
  /// (spaces/dashes ignored).
  static String? phonePk(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter your phone number.';
    }
    final compact = raw.replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^(\+92|92|0)3\d{9}$').hasMatch(compact)) {
      return 'Enter a valid Pakistani mobile number (e.g. 03001234567).';
    }
    return null;
  }

  /// Date of birth DD/MM/YYYY, real calendar date, not future,
  /// age not over 120.
  static String? dateOfBirth(String? value) {
    final dob = value?.trim() ?? '';
    if (dob.isEmpty) {
      return 'Please select your date of birth.';
    }
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(dob);
    if (match == null) {
      return 'Please select a valid date of birth.';
    }
    final day = int.tryParse(match.group(1) ?? '') ?? 0;
    final month = int.tryParse(match.group(2) ?? '') ?? 0;
    final year = int.tryParse(match.group(3) ?? '') ?? 0;
    if (year < 1900) {
      return 'Please enter a valid birth year.';
    }
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return 'Please enter a valid date.';
    }
    final now = DateTime.now();
    if (date.isAfter(now)) {
      return 'Date of birth cannot be in the future.';
    }
    var age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    if (age > 120) {
      return 'Please enter a valid date of birth.';
    }
    return null;
  }

  /// Parses a stored DD/MM/YYYY date of birth, or null when the
  /// stored value is empty/not a real calendar date.
  static DateTime? parseDateOfBirth(String? value) {
    final dob = value?.trim() ?? '';
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(dob);
    if (match == null) return null;
    final day = int.tryParse(match.group(1) ?? '') ?? 0;
    final month = int.tryParse(match.group(2) ?? '') ?? 0;
    final year = int.tryParse(match.group(3) ?? '') ?? 0;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  /// Formats a picked date in the stored DD/MM/YYYY format, exactly
  /// as signup/profile/Firestore have always saved it.
  static String formatDateOfBirth(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  /// Calendar date-of-birth picker (no typing): opens on the current
  /// value when valid, otherwise about 18 years ago; future dates and
  /// ages over 120 cannot be selected. Returns null when cancelled.
  /// The dialog follows the app theme (see DatePickerThemeData in
  /// AppTheme) in both light and dark mode.
  static Future<DateTime?> pickDateOfBirth(
    BuildContext context, {
    String? currentValue,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(now.year - 120, now.month, now.day);
    final existing = parseDateOfBirth(currentValue);
    var initialDate = DateTime(now.year - 18, now.month, now.day);
    if (existing != null &&
        !existing.isBefore(firstDate) &&
        !existing.isAfter(today)) {
      initialDate = existing;
    }
    try {
      return await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: today,
        helpText: 'Select date of birth',
        cancelText: 'Cancel',
        confirmText: 'Select',
        initialEntryMode: DatePickerEntryMode.calendarOnly,
      );
    } catch (error, stackTrace) {
      debugPrint('Date picker failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  /// Semester dropdown: required, 1-8.
  static String? semester(String? value) {
    final semester = value?.trim() ?? '';
    if (semester.isEmpty) {
      return 'Please select your semester.';
    }
    final number = int.tryParse(semester);
    if (number == null || number < 1 || number > 8) {
      return 'Please select a valid semester (1-8).';
    }
    return null;
  }

  // ------------------------------------------------------------------
  // Passwords
  // ------------------------------------------------------------------

  /// Strong password (signup / change): 8-128, upper, lower, digit,
  /// special. Same rules the signup page already enforced.
  static String? strongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (value.length > 128) {
      return 'Password cannot exceed 128 characters.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Include at least one lowercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one number.';
    }
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      return 'Include at least one special character.';
    }
    return null;
  }

  /// Login password: present and plausible, without revealing the
  /// signup strength rules. Firebase passwords are at least 6 chars.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (value.length > 128) {
      return 'Password cannot exceed 128 characters.';
    }
    return null;
  }

  /// Confirm password must match [password] exactly.
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  // ------------------------------------------------------------------
  // Shop / checkout
  // ------------------------------------------------------------------

  /// Room number: campus format, block letter (C/S/A/Z/K) plus
  /// three digits (e.g. C321, S201, K120). This is the format the
  /// checkout already enforced; kept at full strength.
  static String? roomNumber(String? value) {
    final room = value?.trim() ?? '';
    if (room.isEmpty) {
      return 'Please enter your room number.';
    }
    if (!RegExp(r'^[CcSsAaZzKk]\d{3}$').hasMatch(room)) {
      return 'Enter a valid room number (e.g. C321, S201, K120).';
    }
    return null;
  }

  /// Product name: 2-80 trimmed chars, must contain a letter/digit.
  static String? productName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Enter product name.';
    }
    if (name.length < 2) {
      return 'Product name must be at least 2 characters.';
    }
    if (name.length > 80) {
      return 'Product name cannot exceed 80 characters.';
    }
    if (!RegExp(r'[a-zA-Z0-9]').hasMatch(name)) {
      return 'Enter a valid product name.';
    }
    return null;
  }

  /// Whole-rupee price. Prices are stored as strings and totals are
  /// parsed as whole rupees, so decimals would corrupt totals:
  /// digits only, 1 to 1,000,000, no leading-zero junk.
  static String? price(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter product price.';
    }
    if (!RegExp(r'^\d+$').hasMatch(text)) {
      return 'Price must be a whole number of rupees (no decimals).';
    }
    if (text.length > 1 && text.startsWith('0')) {
      return 'Enter a valid price without leading zeros.';
    }
    final amount = int.tryParse(text);
    if (amount == null || amount <= 0) {
      return 'Price must be greater than 0.';
    }
    if (amount > 1000000) {
      return 'Price cannot exceed Rs. 1,000,000.';
    }
    return null;
  }

  /// Stock quantity: whole number 0 to 100,000, digits only.
  static String? stockQuantity(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter stock quantity.';
    }
    if (!RegExp(r'^\d+$').hasMatch(text)) {
      return 'Enter a whole number, 0 or more.';
    }
    if (text.length > 1 && text.startsWith('0')) {
      return 'Enter the quantity without leading zeros.';
    }
    final stock = int.tryParse(text);
    if (stock == null || stock < 0) {
      return 'Enter a whole number, 0 or more.';
    }
    if (stock > 100000) {
      return 'Stock quantity cannot exceed 100,000.';
    }
    return null;
  }

  /// Product category dropdown: one of the known categories.
  static String? category(String? value) {
    const categories = ['Food', 'Stationery', 'Drinks', 'Other'];
    if (value == null || !categories.contains(value)) {
      return 'Please select a valid category.';
    }
    return null;
  }

  /// Product image asset path under assets/images/products/ with a
  /// real image extension and no traversal.
  static String? productImagePath(String? value) {
    final path = value?.trim() ?? '';
    if (path.isEmpty) {
      return 'Enter product image path.';
    }
    if (path.length > 200) {
      return 'Image path is too long.';
    }
    if (path.contains('..') || path.contains(' ')) {
      return 'Enter a valid product asset path.';
    }
    if (!RegExp(
      r'^assets/images/products/[a-zA-Z0-9_\-]+\.(png|jpg|jpeg|webp)$',
    ).hasMatch(path)) {
      return 'Use assets/images/products/<name>.png (or .jpg/.webp).';
    }
    return null;
  }

  /// Order status dropdown: one of the known statuses.
  static String? orderStatus(String? value) {
    const statuses = [
      'Pending',
      'Accepted',
      'Preparing',
      'Ready',
      'Completed',
      'Cancelled',
    ];
    if (value == null || !statuses.contains(value)) {
      return 'Please select a valid order status.';
    }
    return null;
  }

  // ------------------------------------------------------------------
  // News / feedback (limits mirror the Firestore rules)
  // ------------------------------------------------------------------

  /// Campus news title: 3-150 trimmed chars (rules cap 150).
  static String? newsTitle(String? value) {
    return requiredText(
      value,
      label: 'a news title',
      minLength: 3,
      maxLength: 150,
    );
  }

  /// Campus news details: 10-5000 trimmed chars (rules cap 5000).
  static String? newsBody(String? value) {
    return requiredText(
      value,
      label: 'the news details',
      minLength: 10,
      maxLength: 5000,
    );
  }

  /// Feedback message: 5-1000 trimmed chars.
  static String? feedback(String? value) {
    return requiredText(
      value,
      label: 'your feedback',
      minLength: 5,
      maxLength: 1000,
    );
  }
}
