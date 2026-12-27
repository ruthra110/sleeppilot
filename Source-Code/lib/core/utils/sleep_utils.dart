import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class SleepUtils {
  SleepUtils._();

  /// Calculates total minutes between bedtime and wake-up time.
  /// Handles overnight rollover (e.g., 22:30 -> 06:30 = 480 mins).
  static int calculateDurationMinutes(TimeOfDay bedtime, TimeOfDay wakeTime) {
    final bedTotal = bedtime.hour * 60 + bedtime.minute;
    final wakeTotal = wakeTime.hour * 60 + wakeTime.minute;
    var diff = wakeTotal - bedTotal;
    if (diff <= 0) {
      diff += 24 * 60;
    }
    return diff;
  }

  static String formatDurationMinutes(int minutes) {
    if (minutes <= 0) return '0h 0m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  static String toStorageTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static TimeOfDay parseStorageTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 22, minute: 0);
    return TimeOfDay(
      hour: (int.tryParse(parts[0]) ?? 22).clamp(0, 23),
      minute: (int.tryParse(parts[1]) ?? 0).clamp(0, 59),
    );
  }

  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatDisplayDate(String dateKey) {
    try {
      final dt = DateFormat('yyyy-MM-dd').parse(dateKey);
      return DateFormat('EEE, MMM d, yyyy').format(dt);
    } catch (_) {
      return dateKey;
    }
  }

  static String formatShortDay(String dateKey) {
    try {
      final dt = DateFormat('yyyy-MM-dd').parse(dateKey);
      return DateFormat('E').format(dt);
    } catch (_) {
      return dateKey;
    }
  }

  /// Minutes from 12:00 noon (for computing bedtime consistency across midnight).
  /// e.g., 22:00 = 600, 23:30 = 690, 00:30 = 750.
  static int bedtimeMinutesFromNoon(String hhmm) {
    final t = parseStorageTime(hhmm);
    final raw = t.hour * 60 + t.minute;
    return raw >= 12 * 60 ? raw - 12 * 60 : raw + 12 * 60;
  }

  static String qualityLabel(int quality) {
    switch (quality) {
      case 5:
        return 'Excellent';
      case 4:
        return 'Good';
      case 3:
        return 'Fair';
      case 2:
        return 'Poor';
      default:
        return 'Very Poor';
    }
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}
