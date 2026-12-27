class HabitRecord {
  final int? id;
  final int userId;
  final String date; // yyyy-MM-dd
  final int coffeeCups;
  final bool lateCoffee; // after 2 PM
  final int exerciseMinutes;
  final int napMinutes;
  final int mobileMinutes; // before bed
  final String notes;
  final String updatedAt;

  const HabitRecord({
    this.id,
    required this.userId,
    required this.date,
    this.coffeeCups = 0,
    this.lateCoffee = false,
    this.exerciseMinutes = 0,
    this.napMinutes = 0,
    this.mobileMinutes = 0,
    this.notes = '',
    required this.updatedAt,
  });

  HabitRecord copyWith({
    int? id,
    int? userId,
    String? date,
    int? coffeeCups,
    bool? lateCoffee,
    int? exerciseMinutes,
    int? napMinutes,
    int? mobileMinutes,
    String? notes,
    String? updatedAt,
  }) {
    return HabitRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      coffeeCups: coffeeCups ?? this.coffeeCups,
      lateCoffee: lateCoffee ?? this.lateCoffee,
      exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
      napMinutes: napMinutes ?? this.napMinutes,
      mobileMinutes: mobileMinutes ?? this.mobileMinutes,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'date': date,
      'coffee_cups': coffeeCups,
      'late_coffee': lateCoffee ? 1 : 0,
      'exercise_minutes': exerciseMinutes,
      'nap_minutes': napMinutes,
      'mobile_minutes': mobileMinutes,
      'notes': notes,
      'updated_at': updatedAt,
    };
  }

  factory HabitRecord.fromMap(Map<String, dynamic> map) {
    return HabitRecord(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      date: map['date'] as String,
      coffeeCups: (map['coffee_cups'] as int?) ?? 0,
      lateCoffee: (map['late_coffee'] as int? ?? 0) == 1,
      exerciseMinutes: (map['exercise_minutes'] as int?) ?? 0,
      napMinutes: (map['nap_minutes'] as int?) ?? 0,
      mobileMinutes: (map['mobile_minutes'] as int?) ?? 0,
      notes: (map['notes'] as String?) ?? '',
      updatedAt: map['updated_at'] as String,
    );
  }
}
