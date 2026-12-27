import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_tips.dart';
import '../../providers/app_state.dart';
import '../../widgets/voice_read_button.dart';

class SleepTipsScreen extends StatelessWidget {
  const SleepTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final todayTip = AppTips.getTipForToday();
    final theme = Theme.of(context);
    final completed = state.completedRoutineIds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Tips & Routine'),
        actions: [
          VoiceReadButton(
            textToRead: 'Today’s sleep tip: ${todayTip.title}. ${todayTip.description}',
            tooltip: 'Read today’s tip aloud',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.nightGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tips_and_updates_rounded,
                        color: AppColors.moonGold, size: 28),
                    SizedBox(width: 8),
                    Text(
                      'Tip of the Day',
                      style: TextStyle(
                        color: AppColors.moonGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  todayTip.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  todayTip.description,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.45,
                    color: AppColors.white.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Text('Tonight’s Bedtime Routine', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Tap each step as you prepare for bed (${completed.length}/${AppTips.bedtimeRoutine.length} done).',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: AppTips.bedtimeRoutine.map((step) {
                final done = completed.contains(step.id);
                return CheckboxListTile(
                  value: done,
                  onChanged: (_) => state.toggleRoutineStep(step.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    '${step.routineStep}  •  ${step.title}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(step.description),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          Text('More Healthy Sleep Tips', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...AppTips.dailyTips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.category,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(tip.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(tip.description, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
