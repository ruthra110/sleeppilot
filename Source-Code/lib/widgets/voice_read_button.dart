import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/accessibility_provider.dart';

class VoiceReadButton extends StatelessWidget {
  final String textToRead;
  final String tooltip;

  const VoiceReadButton({
    super.key,
    required this.textToRead,
    this.tooltip = 'Read aloud',
  });

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityProvider>();
    if (!a11y.voiceEnabled) return const SizedBox.shrink();

    return Semantics(
      button: true,
      label: tooltip,
      child: IconButton(
        tooltip: tooltip,
        icon: const Icon(Icons.volume_up_rounded, size: 28),
        onPressed: () {
          a11y.speak(textToRead);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reading summary aloud...'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }
}
