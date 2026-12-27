import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/accessibility_provider.dart';
import '../../widgets/senior_button.dart';

class AccessibilityScreen extends StatelessWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityProvider>();
    final theme = Theme.of(context);

    final sizeLabel = a11y.textScale >= 1.3
        ? 'Extra Large'
        : a11y.textScale >= 1.15
            ? 'Large'
            : 'Comfortable';

    return Scaffold(
      appBar: AppBar(title: const Text('Accessibility')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Large Text Control
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.text_fields_rounded,
                          color: AppColors.primaryBlue, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Text Size',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        sizeLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: a11y.textScale,
                    min: 0.95,
                    max: 1.45,
                    divisions: 10,
                    label: '${(a11y.textScale * 100).round()}%',
                    onChanged: a11y.setTextScale,
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Standard'),
                        selected: a11y.textScale < 1.1,
                        onSelected: (_) => a11y.setTextScale(1.0),
                      ),
                      ChoiceChip(
                        label: const Text('Large'),
                        selected: a11y.textScale >= 1.1 && a11y.textScale < 1.3,
                        onSelected: (_) => a11y.setTextScale(1.2),
                      ),
                      ChoiceChip(
                        label: const Text('Extra Large'),
                        selected: a11y.textScale >= 1.3,
                        onSelected: (_) => a11y.setTextScale(1.38),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // High Contrast Mode
          Card(
            child: SwitchListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              secondary: const Icon(
                Icons.contrast_rounded,
                color: AppColors.primaryPurple,
                size: 28,
              ),
              title: Text(
                'High Contrast Mode',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: const Text(
                'Dark background with bold borders and bright yellow highlights for clearer reading.',
              ),
              value: a11y.highContrast,
              onChanged: a11y.setHighContrast,
            ),
          ),
          const SizedBox(height: 14),

          // Voice Assistance
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(
                      Icons.record_voice_over_rounded,
                      color: AppColors.success,
                      size: 28,
                    ),
                    title: Text(
                      'Voice Assistance',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: const Text(
                      'Show speaker buttons to read sleep summaries, habits, and tips aloud.',
                    ),
                    value: a11y.voiceEnabled,
                    onChanged: a11y.setVoiceEnabled,
                  ),
                  const Divider(),
                  Text(
                    'Speaking Speed: ${a11y.speechRate <= 0.35 ? 'Slow' : a11y.speechRate >= 0.58 ? 'Fast' : 'Calm'}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  Slider(
                    value: a11y.speechRate,
                    min: 0.25,
                    max: 0.75,
                    divisions: 10,
                    onChanged: a11y.voiceEnabled ? a11y.setSpeechRate : null,
                  ),
                  const SizedBox(height: 8),
                  SeniorButton(
                    label: 'Test Voice Assistance',
                    icon: Icons.volume_up_rounded,
                    outlined: true,
                    onPressed: a11y.voiceEnabled
                        ? () => a11y.speak(
                              'Hello! Voice assistance in Sleep Pilot is active and ready to read your sleep report aloud.',
                            )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Easy Navigation Preview',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'All buttons in Sleep Pilot are sized at least 56dp tall with clear labels, large icons, and high legibility for comfortable daily use.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
