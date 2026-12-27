import '../../core/utils/sleep_utils.dart';
import '../models/habit_record.dart';
import '../models/sleep_insight.dart';
import '../models/sleep_record.dart';

class InsightsEngine {
  InsightsEngine._();

  static List<SleepInsight> analyze({
    required List<SleepRecord> sleepRecords,
    required List<HabitRecord> habitRecords,
    double targetHours = 8.0,
  }) {
    final insights = <SleepInsight>[];

    if (sleepRecords.isEmpty) {
      insights.add(
        const SleepInsight(
          title: 'Start Logging Your Sleep',
          message:
              'Record at least 3 nights of sleep and daily habits so Sleep Pilot can spot patterns for you.',
          recommendation:
              'Tap "Log Sleep" on the Home screen each morning to record your bedtime and wake-up time.',
          severity: InsightSeverity.info,
          category: 'Getting Started',
        ),
      );
      return insights;
    }

    final recentSleep = sleepRecords.take(7).toList();
    final recentHabits = habitRecords.take(7).toList();

    // 1. Average Sleep Duration
    final avgMinutes =
        recentSleep.fold<int>(0, (sum, r) => sum + r.durationMinutes) /
        recentSleep.length;
    final avgHours = avgMinutes / 60.0;

    if (avgHours < targetHours - 1.0) {
      insights.add(
        SleepInsight(
          title: 'Average Sleep Is Below Goal',
          message:
              'You averaged ${avgHours.toStringAsFixed(1)} hours over your last ${recentSleep.length} nights (goal: ${targetHours.toStringAsFixed(1)}h).',
          recommendation:
              'Try starting your bedtime routine 30 minutes earlier to give your body more time for restorative rest.',
          severity: InsightSeverity.warning,
          category: 'Duration',
        ),
      );
    } else if (avgHours > 9.5) {
      insights.add(
        SleepInsight(
          title: 'Longer Than Usual Sleep',
          message:
              'Your recent average is ${avgHours.toStringAsFixed(1)} hours per night.',
          recommendation:
              'If you still feel tired during the day, consider discussing your sleep quality with your doctor.',
          severity: InsightSeverity.info,
          category: 'Duration',
        ),
      );
    } else {
      insights.add(
        SleepInsight(
          title: 'Healthy Sleep Duration',
          message:
              'Great job! You averaged ${avgHours.toStringAsFixed(1)} hours per night, close to your ${targetHours.toStringAsFixed(1)}h goal.',
          recommendation:
              'Keep following your steady evening rhythm to maintain this balance.',
          severity: InsightSeverity.good,
          category: 'Duration',
        ),
      );
    }

    // 2. Irregular Bedtime Detection
    if (recentSleep.length >= 2) {
      final bedMinutes = recentSleep
          .map((r) => SleepUtils.bedtimeMinutesFromNoon(r.bedtime))
          .toList();
      final minBed = bedMinutes.reduce((a, b) => a < b ? a : b);
      final maxBed = bedMinutes.reduce((a, b) => a > b ? a : b);
      final spread = maxBed - minBed;

      if (spread >= 90) {
        final hrs = (spread / 60).toStringAsFixed(1);
        insights.add(
          SleepInsight(
            title: 'Irregular Sleep Schedule',
            message:
                'Your bedtime shifted by about $hrs hours across recent nights.',
            recommendation:
                'Aim to go to bed within the same 30-minute window each evening to strengthen your body clock.',
            severity: InsightSeverity.warning,
            category: 'Consistency',
          ),
        );
      } else {
        insights.add(
          const SleepInsight(
            title: 'Consistent Bedtime Rhythm',
            message:
                'Your recent bedtimes stayed within a steady, predictable window.',
            recommendation:
                'Staying consistent helps seniors fall asleep faster and wake up refreshed.',
            severity: InsightSeverity.good,
            category: 'Consistency',
          ),
        );
      }
    }

    // 3. Sleep Disturbances
    final painCount = recentSleep.where((r) => r.hasPain).length;
    final noiseCount = recentSleep.where((r) => r.hasNoise).length;
    final bathroomCount = recentSleep.where((r) => r.hasBathroom).length;
    final highWakingsCount =
        recentSleep.where((r) => r.nightWakings >= 2).length;

    if (painCount >= 2) {
      insights.add(
        SleepInsight(
          title: 'Pain Interrupted Your Sleep',
          message:
              'You reported pain on $painCount of your last ${recentSleep.length} nights.',
          recommendation:
              'Try supportive pillows or gentle evening stretching, and mention recurring night pain to your healthcare provider.',
          severity: InsightSeverity.warning,
          category: 'Disturbances',
        ),
      );
    }

    if (noiseCount >= 2) {
      insights.add(
        SleepInsight(
          title: 'Noise Disturbed Your Rest',
          message: 'Noise disrupted $noiseCount recent nights.',
          recommendation:
              'Soft earplugs, closed windows, or a gentle fan sound can mask sudden background noises.',
          severity: InsightSeverity.warning,
          category: 'Environment',
        ),
      );
    }

    if (bathroomCount >= 2) {
      insights.add(
        SleepInsight(
          title: 'Frequent Bathroom Trips',
          message: 'Bathroom visits woke you on $bathroomCount recent nights.',
          recommendation:
              'Drink most of your fluids earlier in the day and reduce large drinks within 2 hours of bedtime.',
          severity: InsightSeverity.info,
          category: 'Disturbances',
        ),
      );
    }

    if (highWakingsCount >= 2) {
      insights.add(
        SleepInsight(
          title: 'Multiple Night Wakings',
          message:
              'You woke up 2 or more times on $highWakingsCount recent nights.',
          recommendation:
              'Avoid checking the clock when you wake up—keep lights dim and take slow calming breaths to drift back to sleep.',
          severity: InsightSeverity.warning,
          category: 'Quality',
        ),
      );
    }

    // 4. Habit Patterns
    if (recentHabits.isNotEmpty) {
      final lateCoffeeDays = recentHabits.where((h) => h.lateCoffee).length;
      final avgCoffee =
          recentHabits.fold<int>(0, (s, h) => s + h.coffeeCups) /
          recentHabits.length;
      final avgMobile =
          recentHabits.fold<int>(0, (s, h) => s + h.mobileMinutes) /
          recentHabits.length;
      final avgNap =
          recentHabits.fold<int>(0, (s, h) => s + h.napMinutes) /
          recentHabits.length;
      final avgExercise =
          recentHabits.fold<int>(0, (s, h) => s + h.exerciseMinutes) /
          recentHabits.length;

      if (lateCoffeeDays >= 2 || avgCoffee >= 3) {
        insights.add(
          SleepInsight(
            title: 'High or Late Coffee Intake',
            message:
                'Average ${avgCoffee.toStringAsFixed(1)} cups/day, with late caffeine on $lateCoffeeDays day(s).',
            recommendation:
                'Cut off coffee after 2 PM and try warm chamomile tea or warm milk in the evening.',
            severity: InsightSeverity.warning,
            category: 'Habits',
          ),
        );
      }

      if (avgMobile >= 30) {
        insights.add(
          SleepInsight(
            title: 'High Bedtime Phone Usage',
            message:
                'You averaged ${avgMobile.round()} minutes on your phone before bed.',
            recommendation:
                'Put screens away 30–45 minutes before sleep to reduce eye strain and help your brain unwind.',
            severity: InsightSeverity.warning,
            category: 'Habits',
          ),
        );
      }

      if (avgNap > 45) {
        insights.add(
          SleepInsight(
            title: 'Long Daytime Naps',
            message:
                'Your average daytime nap was ${avgNap.round()} minutes.',
            recommendation:
                'Keeping naps under 30 minutes before 3 PM can help you sleep more soundly at night.',
            severity: InsightSeverity.info,
            category: 'Habits',
          ),
        );
      }

      if (avgExercise >= 20) {
        insights.add(
          SleepInsight(
            title: 'Great Daily Activity',
            message:
                'You averaged ${avgExercise.round()} minutes of movement per day.',
            recommendation:
                'Regular daytime exercise supports deeper, more restful sleep—keep it up!',
            severity: InsightSeverity.good,
            category: 'Habits',
          ),
        );
      } else {
        insights.add(
          SleepInsight(
            title: 'Add Gentle Daily Movement',
            message:
                'You averaged ${avgExercise.round()} minutes of exercise per day.',
            recommendation:
                'Even a light 15-minute morning walk can improve nighttime sleep quality.',
            severity: InsightSeverity.info,
            category: 'Habits',
          ),
        );
      }
    }

    return insights;
  }
}
