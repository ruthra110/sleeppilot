import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/password_helper.dart';
import '../core/utils/sleep_utils.dart';
import '../data/database/database_helper.dart';
import '../data/models/habit_record.dart';
import '../data/models/reminder_settings.dart';
import '../data/models/sleep_insight.dart';
import '../data/models/sleep_record.dart';
import '../data/models/user_model.dart';
import '../data/services/insights_engine.dart';
import '../data/services/notification_service.dart';
import '../data/services/sample_data_service.dart';

class AppState extends ChangeNotifier {
  static const String _sessionUserIdKey = 'logged_in_user_id';
  static const String _routineCompletedKey = 'routine_completed_date';
  static const String _routineIdsKey = 'routine_completed_ids';

  final DatabaseHelper _db = DatabaseHelper.instance;

  UserModel? _currentUser;
  List<SleepRecord> _sleepRecords = [];
  List<HabitRecord> _habitRecords = [];
  ReminderSettings? _reminderSettings;
  Set<String> _completedRoutineIds = {};
  bool _isInitialized = false;
  bool _isBusy = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;
  List<SleepRecord> get sleepRecords => List.unmodifiable(_sleepRecords);
  List<HabitRecord> get habitRecords => List.unmodifiable(_habitRecords);
  ReminderSettings get reminderSettings =>
      _reminderSettings ?? ReminderSettings(userId: _currentUser?.id ?? 0);
  Set<String> get completedRoutineIds => Set.unmodifiable(_completedRoutineIds);

  SleepRecord? get latestSleepRecord =>
      _sleepRecords.isNotEmpty ? _sleepRecords.first : null;

  List<SleepInsight> get insights => InsightsEngine.analyze(
        sleepRecords: _sleepRecords,
        habitRecords: _habitRecords,
        targetHours: _currentUser?.targetHours ?? 8.0,
      );

  HabitRecord getHabitForDate(String dateKey) {
    final userId = _currentUser?.id ?? 0;
    for (final h in _habitRecords) {
      if (h.date == dateKey) return h;
    }
    return HabitRecord(
      userId: userId,
      date: dateKey,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  List<SleepRecord> get lastSevenDaysSleep {
    return _sleepRecords.take(7).toList().reversed.toList();
  }

  double get weeklyAverageHours {
    final recent = _sleepRecords.take(7).toList();
    if (recent.isEmpty) return 0;
    final totalMins = recent.fold<int>(0, (sum, r) => sum + r.durationMinutes);
    return (totalMins / recent.length) / 60.0;
  }

  double get weeklyProgressRatio {
    final target = _currentUser?.targetHours ?? 8.0;
    if (target <= 0) return 0;
    return (weeklyAverageHours / target).clamp(0.0, 1.0);
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getInt(_sessionUserIdKey);
    if (savedId != null) {
      final user = await _db.getUserById(savedId);
      if (user != null) {
        _currentUser = user;
        await _loadUserData(user.id!);
      }
    }

    final today = SleepUtils.formatDateKey(DateTime.now());
    final savedRoutineDate = prefs.getString(_routineCompletedKey);
    if (savedRoutineDate == today) {
      _completedRoutineIds =
          (prefs.getStringList(_routineIdsKey) ?? []).toSet();
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadUserData(int userId) async {
    _sleepRecords = await _db.getSleepRecords(userId);
    _habitRecords = await _db.getHabits(userId);
    _reminderSettings = await _db.getReminderSettings(userId);
  }

  // -------------------- AUTH --------------------

  Future<String?> register({
    required String name,
    required int age,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final normalizedEmail = email.toLowerCase().trim();
      final existing = await _db.getUserByEmail(normalizedEmail);
      if (existing != null) {
        return 'An account with this email already exists.';
      }

      final salt = PasswordHelper.generateSalt();
      final hash = PasswordHelper.hashPassword(password, salt);

      final user = UserModel(
        name: name.trim(),
        age: age,
        email: normalizedEmail,
        phone: phone.trim(),
        passwordHash: hash,
        passwordSalt: salt,
        createdAt: DateTime.now().toIso8601String(),
      );

      final userId = await _db.insertUser(user);
      _currentUser = user.copyWith(id: userId);
      await _persistSession(userId);
      await _loadUserData(userId);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Could not create account: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      final user = await _db.getUserByEmail(email);
      if (user == null) {
        return 'No account found with that email address.';
      }
      final ok = PasswordHelper.verifyPassword(
        password,
        user.passwordSalt,
        user.passwordHash,
      );
      if (!ok) {
        return 'Incorrect password. Please try again.';
      }
      _currentUser = user;
      await _persistSession(user.id!);
      await _loadUserData(user.id!);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Login failed: $e';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    final user = await _db.getUserByEmail(email);
    if (user == null) {
      return 'No account found with that email address.';
    }
    final cleanInput = phone.replaceAll(RegExp(r'\D'), '');
    final cleanStored = user.phone.replaceAll(RegExp(r'\D'), '');
    if (cleanInput.isEmpty || cleanInput != cleanStored) {
      return 'Phone number does not match our record for this email.';
    }
    final newSalt = PasswordHelper.generateSalt();
    final newHash = PasswordHelper.hashPassword(newPassword, newSalt);
    final updated = user.copyWith(
      passwordHash: newHash,
      passwordSalt: newSalt,
    );
    await _db.updateUser(updated);
    if (_currentUser?.id == user.id) {
      _currentUser = updated;
      notifyListeners();
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUserIdKey);
    _currentUser = null;
    _sleepRecords = [];
    _habitRecords = [];
    _reminderSettings = null;
    notifyListeners();
  }

  Future<void> _persistSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionUserIdKey, userId);
  }

  // -------------------- PROFILE --------------------

  Future<String?> updateProfile({
    required String name,
    required int age,
    required String email,
    required String phone,
    String? photoPath,
    bool clearPhoto = false,
    String? targetBedtime,
    String? targetWakeTime,
    double? targetHours,
  }) async {
    final current = _currentUser;
    if (current == null) return 'Not signed in.';
    try {
      final normalizedEmail = email.toLowerCase().trim();
      if (normalizedEmail != current.email) {
        final other = await _db.getUserByEmail(normalizedEmail);
        if (other != null && other.id != current.id) {
          return 'That email is already used by another account.';
        }
      }
      final updated = current.copyWith(
        name: name.trim(),
        age: age,
        email: normalizedEmail,
        phone: phone.trim(),
        photoPath: photoPath,
        clearPhoto: clearPhoto,
        targetBedtime: targetBedtime,
        targetWakeTime: targetWakeTime,
        targetHours: targetHours,
      );
      await _db.updateUser(updated);
      _currentUser = updated;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Could not save profile: $e';
    }
  }

  // -------------------- SLEEP RECORDS --------------------

  Future<void> saveSleepRecord(SleepRecord record) async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    if (record.id == null) {
      await _db.insertSleepRecord(record.copyWith(userId: userId));
    } else {
      await _db.updateSleepRecord(record.copyWith(userId: userId));
    }
    _sleepRecords = await _db.getSleepRecords(userId);
    notifyListeners();
  }

  Future<void> deleteSleepRecord(int recordId) async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    await _db.deleteSleepRecord(recordId, userId);
    _sleepRecords = await _db.getSleepRecords(userId);
    notifyListeners();
  }

  // -------------------- HABITS --------------------

  Future<void> saveHabit(HabitRecord habit) async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    await _db.upsertHabit(
      habit.copyWith(
        userId: userId,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    _habitRecords = await _db.getHabits(userId);
    notifyListeners();
  }

  // -------------------- REMINDERS --------------------

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    final withUser = settings.copyWith(userId: userId);
    await _db.saveReminderSettings(withUser);
    _reminderSettings = withUser;
    await NotificationService.instance.applySettings(withUser);
    notifyListeners();
  }

  // -------------------- ROUTINE CHECKLIST --------------------

  Future<void> toggleRoutineStep(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final today = SleepUtils.formatDateKey(DateTime.now());
    if (_completedRoutineIds.contains(id)) {
      _completedRoutineIds.remove(id);
    } else {
      _completedRoutineIds.add(id);
    }
    await prefs.setString(_routineCompletedKey, today);
    await prefs.setStringList(_routineIdsKey, _completedRoutineIds.toList());
    notifyListeners();
  }

  // -------------------- SAMPLE DATA --------------------

  Future<void> loadSampleData() async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    _setBusy(true);
    try {
      await SampleDataService.seedLastSevenDays(userId);
      await _loadUserData(userId);
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
