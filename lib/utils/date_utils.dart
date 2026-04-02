import 'package:intl/intl.dart';

/// Utility class for date formatting and calculations
class AppDateUtils {
  /// Format date as "Jan 15, 2024"
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format date as "15 Jan"
  static String formatShortDate(DateTime date) {
    return DateFormat('dd MMM').format(date);
  }

  /// Format date as "January 2024"
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  /// Get relative time string like "2 days ago", "in 3 days"
  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference > 1) return 'In $difference days';
    return '${difference.abs()} days ago';
  }

  /// Get month abbreviation
  static String getMonthAbbr(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  /// Format currency
  static String formatCurrency(double amount) {
    return '₹${NumberFormat('#,##,###.##').format(amount)}';
  }
}
