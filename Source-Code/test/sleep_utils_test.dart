import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_pilot/core/utils/password_helper.dart';
import 'package:sleep_pilot/core/utils/sleep_utils.dart';
import 'package:sleep_pilot/data/models/habit_record.dart';
import 'package:sleep_pilot/data/models/sleep_insight.dart';
import 'package:sleep_pilot/data/models/sleep_record.dart';
import 'package:sleep_pilot/data/services/insights_engine.dart';

void main() {
  group('SleepUtils', () {
    test('calculates overnight sleep duration correctly', () {
      final mins = SleepUtils.calculateDurationMinutes(
        const TimeOfDay(hour: 22, minute: 30),
        const TimeOfDay(hour: 6, minute: 30),
      );
      expect(mins, 480);
      expect(SleepUtils.formatDurationMinutes(mins), '8h');
    });

    test('calculates same-day duration with minutes', () {
      final mins = SleepUtils.calculateDurationMinutes(
        const TimeOfDay(hour: 23, minute: 15),
        const TimeOfDay(hour: 7, minute: 0),
      );
      expect(mins, 465);
      expect(SleepUtils.formatDurationMinutes(mins), '7h 45m');
    });

    test('formats TimeOfDay in 12-hour format', () {
      expect(
        SleepUtils.formatTimeOfDay(const TimeOfDay(hour: 0, minute: 5)),
        '12:05 AM',
      );
      expect(
        SleepUtils.formatTimeOfDay(const TimeOfDay(hour: 21, minute: 30)),
        '9:30 PM',
      );
    });

    test('normalizes bedtimes across midnight from noon', () {
      final early = SleepUtils.bedtimeMinutesFromNoon('22:00');
      final afterMidnight = SleepUtils.bedtimeMinutesFromNoon('00:30');
      expect(afterMidnight - early, 150);
    });
  });

  group('PasswordHelper', () {
    test('hashes and verifies matching password', () {
      final salt = PasswordHelper.generateSalt();
      final hash = PasswordHelper.hashPassword('SecurePass1', salt);
      expect(PasswordHelper.verifyPassword('SecurePass1', salt, hash), isTrue);
      expect(PasswordHelper.verifyPassword('WrongPass', salt, hash), isFalse);
    });
  });

  group('InsightsEngine', () {
    test('returns starter insight when no records exist', () {
      final results = InsightsEngine.analyze(
        sleepRecords: const [],
        habitRecords: const [],
      );
      expect(results, isNotEmpty);
      expect(results.first.category, 'Getting Started');
    });

    test('detects irregular schedule, late coffee, and pain', () {
      final records = [
        SleepRecord(
          userId: 1,
          date: '2026-12-27',
          bedtime: '21:30',
          wakeTime: '06:00',
          durationMinutes: 510,
          quality: 4,
          hasPain: true,
          createdAt: '2026-12-27T06:00:00',
        ),
        SleepRecord(
          userId: 1,
          date: '2026-12-26',
          bedtime: '00:15',
          wakeTime: '06:00',
          durationMinutes: 345,
          quality: 2,
          hasPain: true,
          nightWakings: 3,
          createdAt: '2026-12-26T06:00:00',
        ),
      ];
      final habits = [
        HabitRecord(
          userId: 1,
          date: '2026-12-27',
          coffeeCups: 4,
          lateCoffee: true,
          mobileMinutes: 45,
          updatedAt: '2026-12-27T21:00:00',
        ),
        HabitRecord(
          userId: 1,
          date: '2026-12-26',
          coffeeCups: 3,
          lateCoffee: true,
          mobileMinutes: 50,
          updatedAt: '2026-12-26T21:00:00',
        ),
      ];

      final insights = InsightsEngine.analyze(
        sleepRecords: records,
        habitRecords: habits,
      );
      final titles = insights.map((i) => i.title).toList();
      expect(titles, contains('Irregular Sleep Schedule'));
      expect(titles, contains('Pain Interrupted Your Sleep'));
      expect(titles, contains('High or Late Coffee Intake'));
      expect(titles, contains('High Bedtime Phone Usage'));
      expect(
        insights.any((i) => i.severity == InsightSeverity.warning),
        isTrue,
      );
    });
  });
}
