import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('MMM d').format(date);
  }

  static String fullDate(DateTime date) =>
      DateFormat('MMMM d, yyyy').format(date);

  static String shortDate(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date);

  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);

  static String time(DateTime date) =>
      DateFormat('h:mm a').format(date);

  static String dateTime(DateTime date) =>
      DateFormat('MMM d, yyyy • h:mm a').format(date);

  /// Returns 'YYYY-MM' for scan usage tracking
  static String monthKey(DateTime date) =>
      DateFormat('yyyy-MM').format(date);
}
