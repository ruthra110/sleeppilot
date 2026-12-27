import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/habit_record.dart';
import '../models/reminder_settings.dart';
import '../models/sleep_record.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'sleep_pilot.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        photo_path TEXT,
        target_bedtime TEXT NOT NULL DEFAULT '22:00',
        target_wake_time TEXT NOT NULL DEFAULT '06:00',
        target_hours REAL NOT NULL DEFAULT 8.0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sleep_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        bedtime TEXT NOT NULL,
        wake_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        quality INTEGER NOT NULL DEFAULT 3,
        night_wakings INTEGER NOT NULL DEFAULT 0,
        has_noise INTEGER NOT NULL DEFAULT 0,
        has_pain INTEGER NOT NULL DEFAULT 0,
        has_bathroom INTEGER NOT NULL DEFAULT 0,
        has_temperature INTEGER NOT NULL DEFAULT 0,
        has_anxiety INTEGER NOT NULL DEFAULT 0,
        has_other_disturbance INTEGER NOT NULL DEFAULT 0,
        other_disturbance_note TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        coffee_cups INTEGER NOT NULL DEFAULT 0,
        late_coffee INTEGER NOT NULL DEFAULT 0,
        exercise_minutes INTEGER NOT NULL DEFAULT 0,
        nap_minutes INTEGER NOT NULL DEFAULT 0,
        mobile_minutes INTEGER NOT NULL DEFAULT 0,
        notes TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL,
        UNIQUE(user_id, date),
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reminder_settings (
        user_id INTEGER PRIMARY KEY,
        bedtime_enabled INTEGER NOT NULL DEFAULT 1,
        bedtime_time TEXT NOT NULL DEFAULT '21:30',
        wake_enabled INTEGER NOT NULL DEFAULT 1,
        wake_time TEXT NOT NULL DEFAULT '06:30',
        daily_tip_enabled INTEGER NOT NULL DEFAULT 0,
        daily_tip_time TEXT NOT NULL DEFAULT '19:00',
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_sleep_user_date ON sleep_records (user_id, date DESC)
    ''');
  }

  // -------------------- USERS --------------------

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    final id = await db.insert('users', user.toMap());
    await db.insert(
      'reminder_settings',
      ReminderSettings(userId: id).toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return id;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // -------------------- SLEEP RECORDS --------------------

  Future<int> insertSleepRecord(SleepRecord record) async {
    final db = await database;
    return db.insert('sleep_records', record.toMap());
  }

  Future<int> updateSleepRecord(SleepRecord record) async {
    final db = await database;
    return db.update(
      'sleep_records',
      record.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [record.id, record.userId],
    );
  }

  Future<int> deleteSleepRecord(int id, int userId) async {
    final db = await database;
    return db.delete(
      'sleep_records',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<List<SleepRecord>> getSleepRecords(int userId) async {
    final db = await database;
    final rows = await db.query(
      'sleep_records',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(SleepRecord.fromMap).toList();
  }

  // -------------------- HABITS --------------------

  Future<int> upsertHabit(HabitRecord habit) async {
    final db = await database;
    final existing = await db.query(
      'habits',
      where: 'user_id = ? AND date = ?',
      whereArgs: [habit.userId, habit.date],
      limit: 1,
    );
    if (existing.isEmpty) {
      return db.insert('habits', habit.toMap());
    }
    return db.update(
      'habits',
      habit.toMap()..remove('id'),
      where: 'user_id = ? AND date = ?',
      whereArgs: [habit.userId, habit.date],
    );
  }

  Future<List<HabitRecord>> getHabits(int userId) async {
    final db = await database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map(HabitRecord.fromMap).toList();
  }

  // -------------------- REMINDER SETTINGS --------------------

  Future<ReminderSettings> getReminderSettings(int userId) async {
    final db = await database;
    final rows = await db.query(
      'reminder_settings',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) {
      final defaults = ReminderSettings(userId: userId);
      await db.insert('reminder_settings', defaults.toMap());
      return defaults;
    }
    return ReminderSettings.fromMap(rows.first);
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final db = await database;
    await db.insert(
      'reminder_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
