import 'package:intl/intl.dart';

// helper to format dates and times using intl
class DateTimeFormatter {
  const DateTimeFormatter._();

  static final DateFormat _dateFormat = DateFormat('EEE, MMM d');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dateTimeFormat = DateFormat('EEE, MMM d • h:mm a');

  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  // shows like "In 20 min" or "In 2h 15m"
  static String formatRelativeStart(
    DateTime startTime, {
    DateTime? referenceTime,
  }) {
    final now = referenceTime ?? DateTime.now();
    final diff = startTime.difference(now);

    if (diff.inMinutes <= 1) {
      return 'Starting now';
    }
    if (diff.inMinutes < 60) {
      return 'In ${diff.inMinutes} min';
    }
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    if (minutes == 0) {
      return 'In ${hours}h';
    }
    return 'In ${hours}h ${minutes}m';
  }
}
