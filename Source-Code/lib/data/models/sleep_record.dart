class SleepRecord {
  final int? id;
  final int userId;
  final String date; // yyyy-MM-dd
  final String bedtime; // HH:mm
  final String wakeTime; // HH:mm
  final int durationMinutes;
  final int quality; // 1 to 5
  final int nightWakings;
  final bool hasNoise;
  final bool hasPain;
  final bool hasBathroom;
  final bool hasTemperature;
  final bool hasAnxiety;
  final bool hasOtherDisturbance;
  final String otherDisturbanceNote;
  final String notes;
  final String createdAt;

  const SleepRecord({
    this.id,
    required this.userId,
    required this.date,
    required this.bedtime,
    required this.wakeTime,
    required this.durationMinutes,
    this.quality = 3,
    this.nightWakings = 0,
    this.hasNoise = false,
    this.hasPain = false,
    this.hasBathroom = false,
    this.hasTemperature = false,
    this.hasAnxiety = false,
    this.hasOtherDisturbance = false,
    this.otherDisturbanceNote = '',
    this.notes = '',
    required this.createdAt,
  });

  double get durationHours => durationMinutes / 60.0;

  List<String> get disturbanceLabels {
    final labels = <String>[];
    if (nightWakings > 0) {
      labels.add('Woke $nightWakings×');
    }
    if (hasNoise) labels.add('Noise');
    if (hasPain) labels.add('Pain');
    if (hasBathroom) labels.add('Bathroom');
    if (hasTemperature) labels.add('Temperature');
    if (hasAnxiety) labels.add('Stress');
    if (hasOtherDisturbance) {
      labels.add(
        otherDisturbanceNote.trim().isNotEmpty
            ? otherDisturbanceNote.trim()
            : 'Other',
      );
    }
    return labels;
  }

  bool get hasAnyDisturbance => disturbanceLabels.isNotEmpty;

  SleepRecord copyWith({
    int? id,
    int? userId,
    String? date,
    String? bedtime,
    String? wakeTime,
    int? durationMinutes,
    int? quality,
    int? nightWakings,
    bool? hasNoise,
    bool? hasPain,
    bool? hasBathroom,
    bool? hasTemperature,
    bool? hasAnxiety,
    bool? hasOtherDisturbance,
    String? otherDisturbanceNote,
    String? notes,
    String? createdAt,
  }) {
    return SleepRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      bedtime: bedtime ?? this.bedtime,
      wakeTime: wakeTime ?? this.wakeTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      quality: quality ?? this.quality,
      nightWakings: nightWakings ?? this.nightWakings,
      hasNoise: hasNoise ?? this.hasNoise,
      hasPain: hasPain ?? this.hasPain,
      hasBathroom: hasBathroom ?? this.hasBathroom,
      hasTemperature: hasTemperature ?? this.hasTemperature,
      hasAnxiety: hasAnxiety ?? this.hasAnxiety,
      hasOtherDisturbance: hasOtherDisturbance ?? this.hasOtherDisturbance,
      otherDisturbanceNote: otherDisturbanceNote ?? this.otherDisturbanceNote,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': date,
      'bedtime': bedtime,
      'wake_time': wakeTime,
      'duration_minutes': durationMinutes,
      'quality': quality,
      'night_wakings': nightWakings,
      'has_noise': hasNoise ? 1 : 0,
      'has_pain': hasPain ? 1 : 0,
      'has_bathroom': hasBathroom ? 1 : 0,
      'has_temperature': hasTemperature ? 1 : 0,
      'has_anxiety': hasAnxiety ? 1 : 0,
      'has_other_disturbance': hasOtherDisturbance ? 1 : 0,
      'other_disturbance_note': otherDisturbanceNote,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory SleepRecord.fromMap(Map<String, dynamic> map) {
    return SleepRecord(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      date: map['date'] as String,
      bedtime: map['bedtime'] as String,
      wakeTime: map['wake_time'] as String,
      durationMinutes: map['duration_minutes'] as int,
      quality: (map['quality'] as int?) ?? 3,
      nightWakings: (map['night_wakings'] as int?) ?? 0,
      hasNoise: (map['has_noise'] as int? ?? 0) == 1,
      hasPain: (map['has_pain'] as int? ?? 0) == 1,
      hasBathroom: (map['has_bathroom'] as int? ?? 0) == 1,
      hasTemperature: (map['has_temperature'] as int? ?? 0) == 1,
      hasAnxiety: (map['has_anxiety'] as int? ?? 0) == 1,
      hasOtherDisturbance: (map['has_other_disturbance'] as int? ?? 0) == 1,
      otherDisturbanceNote: (map['other_disturbance_note'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      createdAt: map['created_at'] as String,
    );
  }
}
