import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../data/models/reminder_settings.dart';
import '../../data/services/notification_service.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late ReminderSettings _settings;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _settings = context.read<AppState>().reminderSettings;
  }

  Future<void> _pickTime({
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: SleepUtils.parseStorageTime(current),
    );
    if (picked != null) {
      setState(() => onSelected(SleepUtils.toStorageTime(picked)));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await NotificationService.instance.requestPermission();
    if (!mounted) return;
    await context.read<AppState>().saveReminderSettings(_settings);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification reminders saved!')),
    );
  }

  Future<void> _sendTest() async {
    await NotificationService.instance.sendTestNotification();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Test notification sent!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders & Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _ReminderCard(
            icon: Icons.bedtime_rounded,
            color: AppColors.primaryBlue,
            title: 'Bedtime Reminder',
            subtitle: 'Gentle reminder to wind down before sleep.',
            enabled: _settings.bedtimeEnabled,
            time: _settings.bedtimeTime,
            onToggle: (v) =>
                setState(() => _settings = _settings.copyWith(bedtimeEnabled: v)),
            onTapTime: () => _pickTime(
              current: _settings.bedtimeTime,
              onSelected: (t) => _settings = _settings.copyWith(bedtimeTime: t),
            ),
          ),
          const SizedBox(height: 14),
          _ReminderCard(
            icon: Icons.wb_sunny_rounded,
            color: AppColors.warning,
            title: 'Wake-Up Reminder',
            subtitle: 'Morning prompt to log your night’s sleep.',
            enabled: _settings.wakeEnabled,
            time: _settings.wakeTime,
            onToggle: (v) =>
                setState(() => _settings = _settings.copyWith(wakeEnabled: v)),
            onTapTime: () => _pickTime(
              current: _settings.wakeTime,
              onSelected: (t) => _settings = _settings.copyWith(wakeTime: t),
            ),
          ),
          const SizedBox(height: 14),
          _ReminderCard(
            icon: Icons.tips_and_updates_rounded,
            color: AppColors.primaryPurple,
            title: 'Daily Sleep Tip',
            subtitle: 'Receive one helpful sleep tip every day.',
            enabled: _settings.dailyTipEnabled,
            time: _settings.dailyTipTime,
            onToggle: (v) => setState(
              () => _settings = _settings.copyWith(dailyTipEnabled: v),
            ),
            onTapTime: () => _pickTime(
              current: _settings.dailyTipTime,
              onSelected: (t) => _settings = _settings.copyWith(dailyTipTime: t),
            ),
          ),
          const SizedBox(height: 24),
          SeniorButton(
            label: 'Save Reminders',
            icon: Icons.save_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 12),
          SeniorButton(
            label: 'Send Test Notification',
            icon: Icons.notifications_active_rounded,
            outlined: true,
            onPressed: _sendTest,
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool enabled;
  final String time;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTapTime;

  const _ReminderCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.time,
    required this.onToggle,
    required this.onTapTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              title: Text(title, style: theme.textTheme.titleMedium),
              subtitle: Text(subtitle),
              value: enabled,
              onChanged: onToggle,
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: enabled,
              leading: const Icon(Icons.access_time_rounded),
              title: const Text('Reminder Time'),
              trailing: Text(
                SleepUtils.formatTimeOfDay(SleepUtils.parseStorageTime(time)),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: enabled ? color : theme.disabledColor,
                ),
              ),
              onTap: enabled ? onTapTime : null,
            ),
          ],
        ),
      ),
    );
  }
}
