import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/sleep_insight.dart';
import '../../providers/app_state.dart';
import '../../widgets/voice_read_button.dart';

class SleepInsightsScreen extends StatelessWidget {
  const SleepInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final insights = context.watch<AppState>().insights;
    final theme = Theme.of(context);
    final voiceText = insights
        .map((i) => '${i.title}. ${i.message} Recommendation: ${i.recommendation}')
        .join(' ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Insights'),
        actions: [
          VoiceReadButton(
            textToRead: voiceText,
            tooltip: 'Read insights aloud',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: insights.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final insight = insights[index];
          final (color, icon, badge) = switch (insight.severity) {
            InsightSeverity.good => (
                AppColors.success,
                Icons.check_circle_rounded,
                'Healthy Pattern',
              ),
            InsightSeverity.warning => (
                AppColors.warning,
                Icons.warning_amber_rounded,
                'Needs Attention',
              ),
            InsightSeverity.info => (
                AppColors.primaryBlue,
                Icons.info_rounded,
                'Helpful Note',
              ),
          };

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${insight.category} • $badge',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              insight.title,
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(insight.message, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Tip: ${insight.recommendation}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
