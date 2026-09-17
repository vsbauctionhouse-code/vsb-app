import 'package:intl/intl.dart';

String getTimeLeft(DateTime? endDate) {
  if (endDate == null) return "";
  final difference = endDate.toLocal().difference(DateTime.now());
  if (difference.isNegative) return "Ended";
  return "${difference.inDays}d ${difference.inHours % 24}h ${difference.inMinutes % 60}m";
}

String formatDate(DateTime? date) {
  if (date == null) return "";
  return DateFormat('MMM dd, hh:mm a').format(date.toLocal());
}