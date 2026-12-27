import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../data/models/habit_record.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_read_button.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  DateTime _selectedDate = DateTime.now();
  int _coffeeCups = 0;
  bool _lateCoffee = false;
  int _exerciseMinutes = 0;
  int _napMinutes = 0;
  int _mobileMinutes = 0;
  final _notesCtrl = TextEditingController();
  String? _loadedKey;
  bool _saving = false;

  void _syncForDate(AppState state) {
    final key = SleepUtils.formatDateKey(_selectedDate);
    if (_loadedKey == key) return;
    final habit = state.getHabitForDate(key);
    _coffeeCups = habit.coffeeCups;
    _lateCoffee = habit.lateCoffee;
    _exerciseMinutes = habit.exerciseMinutes;
    _napMinutes = habit.napMinutes;
    _mobileMinutes = habit.mobileMinutes;
    _notesCtrl.text = habit.notes;
    _loadedKey = key;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppState state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _loadedKey = null;
        _syncForDate(state);
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final state = context.read<AppState>();
    final dateKey = SleepUtils.formatDateKey(_selectedDate);
    await state.saveHabit(
      HabitRecord(
        userId: state.currentUser!.id!,
        date: dateKey,
        coffeeCups: _coffeeCups,
        lateCoffee: _lateCoffee,
        exerciseMinutes: _exerciseMinutes,
        napMinutes: _napMinutes,
        mobileMinutes: _mobileMinutes,
        notes: _notesCtrl.text.trim(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily habits saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _syncForDate(state);
    final dateKey = SleepUtils.formatDateKey(_selectedDate);
    final voiceSummary =
        'Habits for ${SleepUtils.formatDisplayDate(dateKey)}: '
        '$_coffeeCups cups of coffee, '
        '$_exerciseMinutes minutes of exercise, '
        '$_napMinutes minutes of daytime naps, '
        'and $_mobileMinutes minutes of mobile usage before bed.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
          VoiceReadButton(textToRead: voiceSummary, tooltip: 'Read habits aloud'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              leading: const Icon(Icons.calendar_today_rounded, size: 28),
              title: const Text('Tracking Date'),
              subtitle: Text(
                SleepUtils.formatDisplayDate(dateKey),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              trailing: const Icon(Icons.edit_calendar_rounded),
              onTap: () => _pickDate(state),
            ),
          ),
          const SizedBox(height: 16),

          // Coffee Intake
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HabitHeader(
                    icon: Icons.coffee_rounded,
                    color: const Color(0xFF8B5E3C),
                    title: 'Coffee / Caffeine Intake',
                    value: '$_coffeeCups cup${_coffeeCups == 1 ? '' : 's'}',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        iconSize: 28,
                        onPressed: _coffeeCups > 0
                            ? () => setState(() => _coffeeCups--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          '$_coffeeCups',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      IconButton.filledTonal(
                        iconSize: 28,
                        onPressed: _coffeeCups < 12
                            ? () => setState(() => _coffeeCups++)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Had coffee or tea after 2:00 PM'),
                    value: _lateCoffee,
                    onChanged: (v) => setState(() => _lateCoffee = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Exercise
          _SliderHabitCard(
            icon: Icons.directions_walk_rounded,
            color: AppColors.success,
            title: 'Exercise / Walking',
            valueLabel: '$_exerciseMinutes min',
            value: _exerciseMinutes.toDouble(),
            max: 120,
            divisions: 24,
            helper: 'Even 15–30 minutes of gentle walking improves sleep.',
            onChanged: (v) => setState(() => _exerciseMinutes = v.round()),
          ),
          const SizedBox(height: 14),

          // Daytime Naps
          _SliderHabitCard(
            icon: Icons.chair_rounded,
            color: AppColors.primaryPurple,
            title: 'Daytime Naps',
            valueLabel: '$_napMinutes min',
            value: _napMinutes.toDouble(),
            max: 120,
            divisions: 24,
            helper: 'Best kept under 30 minutes and before 3:00 PM.',
            onChanged: (v) => setState(() => _napMinutes = v.round()),
          ),
          const SizedBox(height: 14),

          // Mobile Usage before bed
          _SliderHabitCard(
            icon: Icons.smartphone_rounded,
            color: AppColors.primaryBlue,
            title: 'Mobile Usage Before Bed',
            valueLabel: '$_mobileMinutes min',
            value: _mobileMinutes.toDouble(),
            max: 120,
            divisions: 24,
            helper: 'Try putting screens away 30–45 minutes before bedtime.',
            onChanged: (v) => setState(() => _mobileMinutes = v.round()),
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _notesCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Habit Notes (optional)',
              hintText: 'e.g., evening walk in the park, herbal tea',
            ),
          ),
          const SizedBox(height: 22),
          SeniorButton(
            label: 'Save Today’s Habits',
            icon: Icons.save_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _HabitHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;

  const _HabitHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _SliderHabitCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String valueLabel;
  final double value;
  final double max;
  final int divisions;
  final String helper;
  final ValueChanged<double> onChanged;

  const _SliderHabitCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.max,
    required this.divisions,
    required this.helper,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HabitHeader(
              icon: icon,
              color: color,
              title: title,
              value: valueLabel,
            ),
            const SizedBox(height: 8),
            Slider(
              value: value.clamp(0, max),
              min: 0,
              max: max,
              divisions: divisions,
              activeColor: color,
              label: valueLabel,
              onChanged: onChanged,
            ),
            Text(helper, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
