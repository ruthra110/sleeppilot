import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';
import '../settings/accessibility_screen.dart';
import '../settings/notifications_screen.dart';
import '../tips/sleep_tips_screen.dart';
import '../welcome/welcome_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to log out? Your sleep records will stay saved safely on this device.',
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
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await context.read<AppState>().logout();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return const Center(child: Text('Not signed in'));
    }

    final hasPhoto =
        user.photoPath != null && File(user.photoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.white.withValues(alpha: 0.2),
                  backgroundImage:
                      hasPhoto ? FileImage(File(user.photoPath!)) : null,
                  child: !hasPhoto
                      ? Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'S',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Age ${user.age} • Goal ${user.targetHours.toStringAsFixed(1)}h/night',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.white.withValues(alpha: 0.85),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal Details', style: theme.textTheme.titleMedium),
                  const Divider(height: 24),
                  _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: user.phone),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.bedtime_rounded,
                    label: 'Target Bedtime',
                    value: SleepUtils.formatTimeOfDay(
                      SleepUtils.parseStorageTime(user.targetBedtime),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.wb_sunny_rounded,
                    label: 'Target Wake-Up',
                    value: SleepUtils.formatTimeOfDay(
                      SleepUtils.parseStorageTime(user.targetWakeTime),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.storage_rounded,
                    label: 'Saved Records',
                    value: '${state.sleepRecords.length} nights • ${state.habitRecords.length} habit days',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SeniorButton(
            label: 'Edit Profile & Photo',
            icon: Icons.edit_rounded,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('App Settings', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.notifications_active_rounded,
            color: AppColors.primaryPurple,
            title: 'Reminders & Notifications',
            subtitle: 'Bedtime, wake-up, and daily tip alerts',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.accessibility_new_rounded,
            color: AppColors.primaryBlue,
            title: 'Accessibility & Voice',
            subtitle: 'Large text, high contrast, read-aloud speed',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AccessibilityScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.lightbulb_rounded,
            color: AppColors.warning,
            title: 'Daily Sleep Tips & Routine',
            subtitle: 'Healthy habits and bedtime checklist',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SleepTipsScreen()),
            ),
          ),
          const SizedBox(height: 20),
          SeniorButton(
            label: 'Log Out',
            icon: Icons.logout_rounded,
            outlined: true,
            onPressed: () => _confirmLogout(context),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: theme.textTheme.bodyMedium),
        ),
        Flexible(
          child: Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded, size: 28),
        onTap: onTap,
      ),
    );
  }
}
