class ReminderSettings {
  final int userId;
  final bool bedtimeEnabled;
  final String bedtimeTime; // HH:mm
  final bool wakeEnabled;
  final String wakeTime; // HH:mm
  final bool dailyTipEnabled;
  final String dailyTipTime; // HH:mm

  const ReminderSettings({
    required this.userId,
    this.bedtimeEnabled = true,
    this.bedtimeTime = '21:30',
    this.wakeEnabled = true,
    this.wakeTime = '06:30',
    this.dailyTipEnabled = false,
    this.dailyTipTime = '19:00',
  });

  ReminderSettings copyWith({
    int? userId,
    bool? bedtimeEnabled,
    String? bedtimeTime,
    bool? wakeEnabled,
    String? wakeTime,
    bool? dailyTipEnabled,
    String? dailyTipTime,
  }) {
    return ReminderSettings(
      userId: userId ?? this.userId,
      bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
      bedtimeTime: bedtimeTime ?? this.bedtimeTime,
      wakeEnabled: wakeEnabled ?? this.wakeEnabled,
      wakeTime: wakeTime ?? this.wakeTime,
      dailyTipEnabled: dailyTipEnabled ?? this.dailyTipEnabled,
      dailyTipTime: dailyTipTime ?? this.dailyTipTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'bedtime_enabled': bedtimeEnabled ? 1 : 0,
      'bedtime_time': bedtimeTime,
      'wake_enabled': wakeEnabled ? 1 : 0,
      'wake_time': wakeTime,
      'daily_tip_enabled': dailyTipEnabled ? 1 : 0,
      'daily_tip_time': dailyTipTime,
    };
  }

  factory ReminderSettings.fromMap(Map<String, dynamic> map) {
    return ReminderSettings(
      userId: map['user_id'] as int,
      bedtimeEnabled: (map['bedtime_enabled'] as int? ?? 1) == 1,
      bedtimeTime: (map['bedtime_time'] as String?) ?? '21:30',
      wakeEnabled: (map['wake_enabled'] as int? ?? 1) == 1,
      wakeTime: (map['wake_time'] as String?) ?? '06:30',
      dailyTipEnabled: (map['daily_tip_enabled'] as int? ?? 0) == 1,
      dailyTipTime: (map['daily_tip_time'] as String?) ?? '19:00',
    );
  }
}
