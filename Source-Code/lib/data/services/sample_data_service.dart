import '../../core/utils/sleep_utils.dart';
import '../database/database_helper.dart';
import '../models/habit_record.dart';
import '../models/sleep_record.dart';

class SampleDataService {
  SampleDataService._();

  /// Inserts 7 days of realistic sleep and habit records for quick demoing.
  static Future<void> seedLastSevenDays(int userId) async {
    final now = DateTime.now();
    final db = DatabaseHelper.instance;

    final sleepSamples = [
      (bed: '22:15', wake: '06:30', qual: 4, wakes: 1, noise: false, pain: false, bath: false),
      (bed: '23:10', wake: '06:10', qual: 3, wakes: 2, noise: true, pain: false, bath: true),
      (bed: '22:00', wake: '06:45', qual: 5, wakes: 0, noise: false, pain: false, bath: false),
      (bed: '00:05', wake: '06:20', qual: 2, wakes: 3, noise: false, pain: true, bath: true),
      (bed: '22:30', wake: '06:30', qual: 4, wakes: 1, noise: false, pain: false, bath: false),
      (bed: '23:45', wake: '06:15', qual: 3, wakes: 2, noise: true, pain: true, bath: false),
      (bed: '21:50', wake: '06:20', qual: 5, wakes: 0, noise: false, pain: false, bath: false),
    ];

    final habitSamples = [
      (coffee: 2, late: false, exercise: 25, nap: 20, mobile: 20),
      (coffee: 3, late: true, exercise: 10, nap: 50, mobile: 45),
      (coffee: 1, late: false, exercise: 35, nap: 15, mobile: 10),
      (coffee: 4, late: true, exercise: 5, nap: 60, mobile: 55),
      (coffee: 2, late: false, exercise: 30, nap: 25, mobile: 15),
      (coffee: 3, late: true, exercise: 15, nap: 40, mobile: 50),
      (coffee: 1, late: false, exercise: 40, nap: 20, mobile: 10),
    ];

    for (var i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      final dateKey = SleepUtils.formatDateKey(day);
      final s = sleepSamples[i];
      final bed = SleepUtils.parseStorageTime(s.bed);
      final wake = SleepUtils.parseStorageTime(s.wake);
      final dur = SleepUtils.calculateDurationMinutes(bed, wake);

      await db.insertSleepRecord(
        SleepRecord(
          userId: userId,
          date: dateKey,
          bedtime: s.bed,
          wakeTime: s.wake,
          durationMinutes: dur,
          quality: s.qual,
          nightWakings: s.wakes,
          hasNoise: s.noise,
          hasPain: s.pain,
          hasBathroom: s.bath,
          notes: i == 6 ? 'Felt very refreshed this morning.' : '',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      final h = habitSamples[i];
      await db.upsertHabit(
        HabitRecord(
          userId: userId,
          date: dateKey,
          coffeeCups: h.coffee,
          lateCoffee: h.late,
          exerciseMinutes: h.exercise,
          napMinutes: h.nap,
          mobileMinutes: h.mobile,
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );
    }
  }
}
