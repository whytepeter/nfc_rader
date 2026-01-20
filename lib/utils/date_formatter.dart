import 'package:intl/intl.dart';

/// Utility class for date formatting and parsing
class DateFormatter {
  /// Format a DateTime object to yyyy-MM-dd string
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Parse a yyyy-MM-dd string to DateTime
  static DateTime parseDate(String dateStr) {
    try {
      return DateFormat('yyyy-MM-dd').parse(dateStr);
    } catch (e) {
      throw FormatException(
        'Invalid date format. Expected yyyy-MM-dd, got $dateStr',
      );
    }
  }

  /// Format MRZ date (YYMMDD) to full date string (yyyy-MM-dd)
  /// MRZ dates use YY format where:
  /// - 00-49 represents 2000-2049
  /// - 50-99 represents 1950-1999
  static String formatMrzDate(String mrzDate) {
    if (mrzDate.length != 6) {
      throw FormatException(
        'MRZ date must be 6 characters (YYMMDD), got $mrzDate',
      );
    }

    try {
      final yy = int.parse(mrzDate.substring(0, 2));
      final mm = mrzDate.substring(2, 4);
      final dd = mrzDate.substring(4, 6);

      // Determine century based on ICAO 9303 standard
      final yyyy = yy >= 50 ? 1900 + yy : 2000 + yy;

      return '$yyyy-$mm-$dd';
    } catch (e) {
      throw FormatException('Invalid MRZ date format: $mrzDate');
    }
  }

  /// Convert DateTime to MRZ format (YYMMDD)
  static String toMrzDate(DateTime date) {
    final yy = (date.year % 100).toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '$yy$mm$dd';
  }

  /// Check if a date is valid
  static bool isValidDate(String dateStr) {
    try {
      parseDate(dateStr);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Format a date for display (e.g., "January 15, 2026")
  static String formatForDisplay(DateTime date) {
    return DateFormat('MMMM d, y').format(date);
  }

  /// Get human-readable time ago (e.g., "2 days ago")
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
