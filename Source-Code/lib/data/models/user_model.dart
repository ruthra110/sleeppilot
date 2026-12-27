class UserModel {
  final int? id;
  final String name;
  final int age;
  final String email;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final String? photoPath;
  final String targetBedtime;
  final String targetWakeTime;
  final double targetHours;
  final String createdAt;

  const UserModel({
    this.id,
    required this.name,
    required this.age,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    this.photoPath,
    this.targetBedtime = '22:00',
    this.targetWakeTime = '06:00',
    this.targetHours = 8.0,
    required this.createdAt,
  });

  UserModel copyWith({
    int? id,
    String? name,
    int? age,
    String? email,
    String? phone,
    String? passwordHash,
    String? passwordSalt,
    String? photoPath,
    bool clearPhoto = false,
    String? targetBedtime,
    String? targetWakeTime,
    double? targetHours,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      targetBedtime: targetBedtime ?? this.targetBedtime,
      targetWakeTime: targetWakeTime ?? this.targetWakeTime,
      targetHours: targetHours ?? this.targetHours,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'email': email.toLowerCase().trim(),
      'phone': phone.trim(),
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'photo_path': photoPath,
      'target_bedtime': targetBedtime,
      'target_wake_time': targetWakeTime,
      'target_hours': targetHours,
      'created_at': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      age: map['age'] as int,
      email: map['email'] as String,
      phone: map['phone'] as String,
      passwordHash: map['password_hash'] as String,
      passwordSalt: map['password_salt'] as String,
      photoPath: map['photo_path'] as String?,
      targetBedtime: (map['target_bedtime'] as String?) ?? '22:00',
      targetWakeTime: (map['target_wake_time'] as String?) ?? '06:00',
      targetHours: ((map['target_hours'] as num?) ?? 8.0).toDouble(),
      createdAt: map['created_at'] as String,
    );
  }
}
