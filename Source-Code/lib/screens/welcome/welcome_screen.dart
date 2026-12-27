import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/moon_logo.dart';
import '../../widgets/senior_button.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: AppColors.nightGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    const MoonLogo(size: 112),
                    const SizedBox(height: 16),
                    const Text(
                      'Welcome to Sleep Pilot',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your gentle, easy-to-use sleep companion designed for peaceful nights and healthier mornings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.45,
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _FeatureTile(
                icon: Icons.bedtime_rounded,
                color: AppColors.primaryBlue,
                title: 'Simple Sleep Tracking',
                subtitle: 'Log bedtime and wake-up time with automatic duration.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.insights_rounded,
                color: AppColors.primaryPurple,
                title: 'Weekly Charts & Insights',
                subtitle: 'Spot irregular schedules, habits, and disturbances.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.accessibility_new_rounded,
                color: AppColors.success,
                title: 'Built for Senior Comfort',
                subtitle: 'Large text, high contrast, voice read-aloud, and reminders.',
              ),
              const SizedBox(height: 30),
              SeniorButton(
                label: 'Get Started',
                icon: Icons.arrow_forward_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              SeniorButton(
                label: 'Login to Existing Account',
                icon: Icons.login_rounded,
                outlined: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              Text(
                'All your data stays safely on your device with SQLite.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _FeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
