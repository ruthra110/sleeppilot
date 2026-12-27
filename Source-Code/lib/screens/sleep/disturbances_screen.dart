import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/utils/sleep_utils.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';
import 'log_sleep_screen.dart';

/// Focused screen to record night waking, noise, pain, and other disturbances.
class DisturbancesScreen extends StatefulWidget {
  const DisturbancesScreen({super.key});

  @override
  State<DisturbancesScreen> createState() => _DisturbancesScreenState();
}

class _DisturbancesScreenState extends State<DisturbancesScreen> {
  int _nightWakings = 0;
  bool _hasNoise = false;
  bool _hasPain = false;
  bool _hasBathroom = false;
  bool _hasTemperature = false;
  bool _hasAnxiety = false;
  bool _hasOther = false;
  final _otherCtrl = TextEditingController();
  bool _saving = false;
  bool _loadedFromLatest = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedFromLatest) return;
    final latest = context.read<AppState>().latestSleepRecord;
    if (latest != null) {
      _nightWakings = latest.nightWakings;
      _hasNoise = latest.hasNoise;
      _hasPain = latest.hasPain;
      _hasBathroom = latest.hasBathroom;
      _hasTemperature = latest.hasTemperature;
      _hasAnxiety = latest.hasAnxiety;
      _hasOther = latest.hasOtherDisturbance;
      _otherCtrl.text = latest.otherDisturbanceNote;
    }
    _loadedFromLatest = true;
  }

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveToLatest() async {
    final state = context.read<AppState>();
    final latest = state.latestSleepRecord;
    if (latest == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LogSleepScreen()),
      );
      return;
    }
    setState(() => _saving = true);
    await state.saveSleepRecord(
      latest.copyWith(
        nightWakings: _nightWakings,
        hasNoise: _hasNoise,
        hasPain: _hasPain,
        hasBathroom: _hasBathroom,
        hasTemperature: _hasTemperature,
        hasAnxiety: _hasAnxiety,
        hasOtherDisturbance: _hasOther,
        otherDisturbanceNote: _otherCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sleep disturbances saved to your latest night!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final latest = context.watch<AppState>().latestSleepRecord;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Disturbances')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                latest != null
                    ? 'Updating disturbances for ${SleepUtils.formatDisplayDate(latest.date)}'
                    : 'No sleep record yet. Tap below to log a night first.',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Night Waking Count',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text('How many times did you wake up?'),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: _nightWakings > 0
                            ? () => setState(() => _nightWakings--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$_nightWakings',
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _nightWakings++),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DisturbanceSwitch(
            icon: Icons.volume_up_rounded,
            title: 'Noise',
            subtitle: 'Traffic, neighbors, TV, or loud sounds',
            value: _hasNoise,
            onChanged: (v) => setState(() => _hasNoise = v),
          ),
          const SizedBox(height: 10),
          _DisturbanceSwitch(
            icon: Icons.healing_rounded,
            title: 'Pain or Discomfort',
            subtitle: 'Joint ache, back pain, or cramps',
            value: _hasPain,
            onChanged: (v) => setState(() => _hasPain = v),
          ),
          const SizedBox(height: 10),
          _DisturbanceSwitch(
            icon: Icons.wc_rounded,
            title: 'Bathroom Trips',
            subtitle: 'Woke up needing the restroom',
            value: _hasBathroom,
            onChanged: (v) => setState(() => _hasBathroom = v),
          ),
          const SizedBox(height: 10),
          _DisturbanceSwitch(
            icon: Icons.thermostat_rounded,
            title: 'Room Temperature',
            subtitle: 'Bedroom felt too warm or too cold',
            value: _hasTemperature,
            onChanged: (v) => setState(() => _hasTemperature = v),
          ),
          const SizedBox(height: 10),
          _DisturbanceSwitch(
            icon: Icons.psychology_rounded,
            title: 'Stress or Restlessness',
            subtitle: 'Racing thoughts or difficulty relaxing',
            value: _hasAnxiety,
            onChanged: (v) => setState(() => _hasAnxiety = v),
          ),
          const SizedBox(height: 10),
          _DisturbanceSwitch(
            icon: Icons.more_horiz_rounded,
            title: 'Other Disturbance',
            subtitle: 'Anything else that woke you up',
            value: _hasOther,
            onChanged: (v) => setState(() => _hasOther = v),
          ),
          if (_hasOther) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _otherCtrl,
              decoration: const InputDecoration(
                labelText: 'Describe other disturbance',
                hintText: 'e.g., cough, bright streetlight, dreams',
              ),
            ),
          ],
          const SizedBox(height: 24),
          SeniorButton(
            label: latest != null ? 'Save Disturbances' : 'Log First Sleep Night',
            icon: Icons.save_rounded,
            isLoading: _saving,
            onPressed: _saveToLatest,
          ),
        ],
      ),
    );
  }
}

class _DisturbanceSwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DisturbanceSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        secondary: Icon(icon, size: 28),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
