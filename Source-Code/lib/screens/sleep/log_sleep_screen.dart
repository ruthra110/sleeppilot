import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../data/models/sleep_record.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';

class LogSleepScreen extends StatefulWidget {
  final SleepRecord? existingRecord;

  const LogSleepScreen({super.key, this.existingRecord});

  @override
  State<LogSleepScreen> createState() => _LogSleepScreenState();
}

class _LogSleepScreenState extends State<LogSleepScreen> {
  late DateTime _selectedDate;
  late TimeOfDay _bedtime;
  late TimeOfDay _wakeTime;
  late int _quality;
  late int _nightWakings;
  late bool _hasNoise;
  late bool _hasPain;
  late bool _hasBathroom;
  late bool _hasTemperature;
  late bool _hasAnxiety;
  late bool _hasOther;
  late final TextEditingController _otherCtrl;
  late final TextEditingController _notesCtrl;
  bool _saving = false;

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existingRecord;
    if (r != null) {
      _selectedDate = DateTime.tryParse(r.date) ?? DateTime.now();
      _bedtime = SleepUtils.parseStorageTime(r.bedtime);
      _wakeTime = SleepUtils.parseStorageTime(r.wakeTime);
      _quality = r.quality;
      _nightWakings = r.nightWakings;
      _hasNoise = r.hasNoise;
      _hasPain = r.hasPain;
      _hasBathroom = r.hasBathroom;
      _hasTemperature = r.hasTemperature;
      _hasAnxiety = r.hasAnxiety;
      _hasOther = r.hasOtherDisturbance;
      _otherCtrl = TextEditingController(text: r.otherDisturbanceNote);
      _notesCtrl = TextEditingController(text: r.notes);
    } else {
      final user = context.read<AppState>().currentUser;
      _selectedDate = DateTime.now();
      _bedtime = SleepUtils.parseStorageTime(user?.targetBedtime ?? '22:00');
      _wakeTime = SleepUtils.parseStorageTime(user?.targetWakeTime ?? '06:00');
      _quality = 4;
      _nightWakings = 0;
      _hasNoise = false;
      _hasPain = false;
      _hasBathroom = false;
      _hasTemperature = false;
      _hasAnxiety = false;
      _hasOther = false;
      _otherCtrl = TextEditingController();
      _notesCtrl = TextEditingController();
    }
  }

  @override
  void dispose() {
    _otherCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime({required bool isBedtime}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isBedtime ? _bedtime : _wakeTime,
    );
    if (picked != null) {
      setState(() {
        if (isBedtime) {
          _bedtime = picked;
        } else {
          _wakeTime = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final duration = SleepUtils.calculateDurationMinutes(_bedtime, _wakeTime);
    final state = context.read<AppState>();
    final record = SleepRecord(
      id: widget.existingRecord?.id,
      userId: state.currentUser!.id!,
      date: SleepUtils.formatDateKey(_selectedDate),
      bedtime: SleepUtils.toStorageTime(_bedtime),
      wakeTime: SleepUtils.toStorageTime(_wakeTime),
      durationMinutes: duration,
      quality: _quality,
      nightWakings: _nightWakings,
      hasNoise: _hasNoise,
      hasPain: _hasPain,
      hasBathroom: _hasBathroom,
      hasTemperature: _hasTemperature,
      hasAnxiety: _hasAnxiety,
      hasOtherDisturbance: _hasOther,
      otherDisturbanceNote: _otherCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      createdAt:
          widget.existingRecord?.createdAt ?? DateTime.now().toIso8601String(),
    );

    await state.saveSleepRecord(record);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Sleep record updated!'
              : 'Sleep record saved (${SleepUtils.formatDurationMinutes(duration)})!',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final durationMins = SleepUtils.calculateDurationMinutes(_bedtime, _wakeTime);
    final dateKey = SleepUtils.formatDateKey(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Sleep Record' : 'Log Sleep'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Automatic Duration Preview Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.cardGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Text(
                  'Calculated Sleep Duration',
                  style: TextStyle(color: Color(0xFFE3EBFF), fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  SleepUtils.formatDurationMinutes(durationMins),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Automatically calculated from bedtime to wake-up',
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Date Picker
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              leading: const Icon(Icons.calendar_today_rounded, size: 28),
              title: const Text('Morning Date'),
              subtitle: Text(
                SleepUtils.formatDisplayDate(dateKey),
                style: theme.textTheme.titleMedium,
              ),
              trailing: const Icon(Icons.edit_calendar_rounded),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 14),

          // Bedtime & Wake-up Pickers
          Row(
            children: [
              Expanded(
                child: _TimePickerCard(
                  icon: Icons.bedtime_rounded,
                  color: AppColors.primaryBlue,
                  label: 'Bedtime',
                  value: SleepUtils.formatTimeOfDay(_bedtime),
                  onTap: () => _pickTime(isBedtime: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimePickerCard(
                  icon: Icons.wb_sunny_rounded,
                  color: AppColors.warning,
                  label: 'Wake-Up Time',
                  value: SleepUtils.formatTimeOfDay(_wakeTime),
                  onTap: () => _pickTime(isBedtime: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Sleep Quality Rating
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Sleep Quality', style: theme.textTheme.titleMedium),
                      Text(
                        SleepUtils.qualityLabel(_quality),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      final selected = star <= _quality;
                      return IconButton(
                        iconSize: 38,
                        tooltip: 'Rate $star stars',
                        onPressed: () => setState(() => _quality = star),
                        icon: Icon(
                          selected ? Icons.star_rounded : Icons.star_border_rounded,
                          color: selected
                              ? AppColors.moonGold
                              : theme.colorScheme.outline,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Disturbances Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sleep Disturbances', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Record anything that interrupted your sleep.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Night Wakings', style: TextStyle(fontSize: 16)),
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
                              style: theme.textTheme.titleLarge,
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
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Noise'),
                        avatar: const Icon(Icons.volume_up_rounded, size: 18),
                        selected: _hasNoise,
                        onSelected: (v) => setState(() => _hasNoise = v),
                      ),
                      FilterChip(
                        label: const Text('Pain'),
                        avatar: const Icon(Icons.healing_rounded, size: 18),
                        selected: _hasPain,
                        onSelected: (v) => setState(() => _hasPain = v),
                      ),
                      FilterChip(
                        label: const Text('Bathroom'),
                        avatar: const Icon(Icons.wc_rounded, size: 18),
                        selected: _hasBathroom,
                        onSelected: (v) => setState(() => _hasBathroom = v),
                      ),
                      FilterChip(
                        label: const Text('Too Hot/Cold'),
                        avatar: const Icon(Icons.thermostat_rounded, size: 18),
                        selected: _hasTemperature,
                        onSelected: (v) => setState(() => _hasTemperature = v),
                      ),
                      FilterChip(
                        label: const Text('Stress/Worry'),
                        avatar: const Icon(Icons.psychology_rounded, size: 18),
                        selected: _hasAnxiety,
                        onSelected: (v) => setState(() => _hasAnxiety = v),
                      ),
                      FilterChip(
                        label: const Text('Other'),
                        avatar: const Icon(Icons.more_horiz_rounded, size: 18),
                        selected: _hasOther,
                        onSelected: (v) => setState(() => _hasOther = v),
                      ),
                    ],
                  ),
                  if (_hasOther) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _otherCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Describe other disturbance',
                        hintText: 'e.g., cough, bright light, pet',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Morning Notes (optional)',
              hintText: 'How did you feel when you woke up?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          SeniorButton(
            label: _isEditing ? 'Update Sleep Record' : 'Save Sleep Record',
            icon: Icons.save_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _TimePickerCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimePickerCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
