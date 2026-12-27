import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../data/models/sleep_record.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';
import 'log_sleep_screen.dart';

class SleepHistoryScreen extends StatelessWidget {
  const SleepHistoryScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    SleepRecord record,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Sleep Record?'),
        content: Text(
          'Remove the sleep record from ${SleepUtils.formatDisplayDate(record.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 48),
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && record.id != null && context.mounted) {
      await context.read<AppState>().deleteSleepRecord(record.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sleep record deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = context.watch<AppState>().sleepRecords;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep History'),
        actions: [
          IconButton(
            tooltip: 'Log Sleep',
            icon: const Icon(Icons.add_circle_outline_rounded, size: 28),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LogSleepScreen()),
            ),
          ),
        ],
      ),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bedtime_outlined,
                      size: 72,
                      color: theme.colorScheme.primary.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Sleep Records Yet',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the button below to record your first night of sleep.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    SeniorButton(
                      label: 'Log Sleep Now',
                      icon: Icons.add_rounded,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LogSleepScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: records.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final r = records[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                SleepUtils.formatDisplayDate(r.date),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                SleepUtils.formatDurationMinutes(r.durationMinutes),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          children: [
                            _MetaItem(
                              icon: Icons.bedtime_rounded,
                              text: SleepUtils.formatTimeOfDay(
                                SleepUtils.parseStorageTime(r.bedtime),
                              ),
                            ),
                            _MetaItem(
                              icon: Icons.wb_sunny_rounded,
                              text: SleepUtils.formatTimeOfDay(
                                SleepUtils.parseStorageTime(r.wakeTime),
                              ),
                            ),
                            _MetaItem(
                              icon: Icons.star_rounded,
                              text:
                                  '${r.quality}/5 (${SleepUtils.qualityLabel(r.quality)})',
                            ),
                          ],
                        ),
                        if (r.hasAnyDisturbance) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: r.disturbanceLabels
                                .map(
                                  (label) => Chip(
                                    label: Text(label),
                                    avatar: const Icon(
                                      Icons.report_problem_outlined,
                                      size: 16,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        if (r.notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            r.notes,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LogSleepScreen(existingRecord: r),
                                ),
                              ),
                              icon: const Icon(Icons.edit_rounded),
                              label: const Text('Edit'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              onPressed: () => _confirmDelete(context, r),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Delete'),
                            ),
                          ],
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

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
