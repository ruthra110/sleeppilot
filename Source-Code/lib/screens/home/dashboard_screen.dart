import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_tips.dart';
import '../../core/utils/sleep_utils.dart';
import '../../providers/app_state.dart';
import '../../widgets/moon_logo.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/voice_read_button.dart';
import '../insights/sleep_insights_screen.dart';
import '../settings/accessibility_screen.dart';
import '../settings/notifications_screen.dart';
import '../sleep/disturbances_screen.dart';
import '../sleep/log_sleep_screen.dart';
import '../tips/sleep_tips_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final latest = state.latestSleepRecord;
    final theme = Theme.of(context);
    final greeting = SleepUtils.greetingForHour(DateTime.now().hour);
    final tip = AppTips.getTipForToday();
    final targetHours = user?.targetHours ?? 8.0;
    final avgHours = state.weeklyAverageHours;
    final progress = state.weeklyProgressRatio;

    final voiceSummary = latest != null
        ? '$greeting ${user?.name ?? ''}. Your last recorded sleep was '
            '${SleepUtils.formatDurationMinutes(latest.durationMinutes)}. '
            'Bedtime ${SleepUtils.formatTimeOfDay(SleepUtils.parseStorageTime(latest.bedtime))}, '
            'wake up ${SleepUtils.formatTimeOfDay(SleepUtils.parseStorageTime(latest.wakeTime))}. '
            'Your weekly average is ${avgHours.toStringAsFixed(1)} hours. '
            'Today’s tip: ${tip.title}. ${tip.description}'
        : '$greeting ${user?.name ?? ''}. Welcome to Sleep Pilot. '
            'Tap Log Sleep to record your first night. '
            'Today’s tip: ${tip.title}. ${tip.description}';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const MoonLogo(size: 36, showStars: false),
            const SizedBox(width: 8),
            const Text('Sleep Pilot'),
          ],
        ),
        actions: [
          VoiceReadButton(
            textToRead: voiceSummary,
            tooltip: 'Read dashboard summary aloud',
          ),
          IconButton(
            tooltip: 'Accessibility settings',
            icon: const Icon(Icons.accessibility_new_rounded, size: 26),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AccessibilityScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Reminders',
            icon: const Icon(Icons.notifications_outlined, size: 26),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              '$greeting, ${user?.name.split(' ').first ?? 'Friend'}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Here is your sleep overview and daily plan.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),

            // Hero Last Night Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.nightGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Last Night’s Sleep',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDDE5FF),
                        ),
                      ),
                      if (latest != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            SleepUtils.qualityLabel(latest.quality),
                            style: const TextStyle(
                              color: AppColors.moonGold,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    latest != null
                        ? SleepUtils.formatDurationMinutes(latest.durationMinutes)
                        : 'No record yet',
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroTimeChip(
                          icon: Icons.bedtime_rounded,
                          label: 'Bedtime',
                          value: latest != null
                              ? SleepUtils.formatTimeOfDay(
                                  SleepUtils.parseStorageTime(latest.bedtime),
                                )
                              : '--:--',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HeroTimeChip(
                          icon: Icons.wb_sunny_rounded,
                          label: 'Wake-Up',
                          value: latest != null
                              ? SleepUtils.formatTimeOfDay(
                                  SleepUtils.parseStorageTime(latest.wakeTime),
                                )
                              : '--:--',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.moonGold,
                            foregroundColor: AppColors.darkBlue,
                            minimumSize: const Size(0, 50),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LogSleepScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Log Sleep'),
                        ),
                      ),
                      if (latest == null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: const BorderSide(
                                color: AppColors.white,
                                width: 1.5,
                              ),
                              minimumSize: const Size(0, 50),
                            ),
                            onPressed: state.isBusy
                                ? null
                                : () async {
                                    await state.loadSampleData();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Loaded 7 days of sample sleep & habit data!',
                                        ),
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.auto_graph_rounded),
                            label: const Text('Sample Data'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Weekly Progress Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Weekly Progress', style: theme.textTheme.titleMedium),
                        Text(
                          '${(progress * 100).round()}%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 14,
                        backgroundColor: AppColors.softBlue,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      state.sleepRecords.isEmpty
                          ? 'Goal: ${targetHours.toStringAsFixed(1)}h/night. Log nights to track your weekly average.'
                          : 'Average: ${avgHours.toStringAsFixed(1)}h of ${targetHours.toStringAsFixed(1)}h daily goal (${state.lastSevenDaysSleep.length} recent nights).',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Quick Actions Grid
            const SectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                StatCard(
                  title: 'Log Sleep',
                  value: 'Add Night',
                  subtitle: 'Bedtime & wake-up',
                  icon: Icons.bedtime_rounded,
                  accentColor: AppColors.primaryBlue,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LogSleepScreen()),
                  ),
                ),
                StatCard(
                  title: 'Disturbances',
                  value: latest != null && latest.hasAnyDisturbance
                      ? '${latest.disturbanceLabels.length} Noted'
                      : 'Record',
                  subtitle: 'Waking, noise, pain',
                  icon: Icons.report_problem_outlined,
                  accentColor: AppColors.warning,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DisturbancesScreen(),
                    ),
                  ),
                ),
                StatCard(
                  title: 'Habit Tracker',
                  value: 'Daily Log',
                  subtitle: 'Coffee, walk, naps',
                  icon: Icons.coffee_rounded,
                  accentColor: AppColors.primaryPurple,
                  onTap: () => onNavigateTab(2),
                ),
                StatCard(
                  title: 'Weekly Report',
                  value: '7-Day Chart',
                  subtitle: 'Patterns & quality',
                  icon: Icons.bar_chart_rounded,
                  accentColor: AppColors.success,
                  onTap: () => onNavigateTab(3),
                ),
                StatCard(
                  title: 'Sleep Insights',
                  value: '${state.insights.length} Tips',
                  subtitle: 'Schedule & habits',
                  icon: Icons.insights_rounded,
                  accentColor: AppColors.skyBlue,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SleepInsightsScreen(),
                    ),
                  ),
                ),
                StatCard(
                  title: 'Sleep Tips',
                  value: 'Routine',
                  subtitle: 'Bedtime checklist',
                  icon: Icons.lightbulb_rounded,
                  accentColor: AppColors.deepPurple,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SleepTipsScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Daily Tip Banner
            Card(
              color: theme.brightness == Brightness.dark
                  ? AppColors.hcSurface
                  : AppColors.softPurple,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SleepTipsScreen()),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.tips_and_updates_rounded,
                          color: AppColors.primaryPurple,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Tip • ${tip.category}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.brightness == Brightness.dark
                                    ? AppColors.hcPrimary
                                    : AppColors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(tip.title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(tip.description, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroTimeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeroTimeChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.moonGold, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFDDE5FF),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
