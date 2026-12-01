import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_notification_service.dart';

class SettingsService {
  static const String _reminderTimeKey = 'reminder_time';
  static const String _dailyTargetKey = 'daily_learning_target';
  static const String _isReminderEnabledKey = 'is_reminder_enabled';
  static const String _streakKey = 'learning_streak';
  static const String _lastLoginDateKey = 'last_login_date';

  String get _currentUserId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null && uid.isNotEmpty ? uid : 'guest';
  }

  String _userKey(String key) => 'user_${_currentUserId}_$key';

  Future<void> setReminderTime(String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey(_reminderTimeKey), time);
  }

  Future<String?> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userKey(_reminderTimeKey)) ?? prefs.getString(_reminderTimeKey);
  }

  Future<void> setDailyTarget(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userKey(_dailyTargetKey), minutes);
  }

  Future<int> getDailyTarget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userKey(_dailyTargetKey)) ?? prefs.getInt(_dailyTargetKey) ?? 30;
  }

  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userKey(_isReminderEnabledKey), enabled);
  }

  Future<bool> isReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userKey(_isReminderEnabledKey)) ?? prefs.getBool(_isReminderEnabledKey) ?? false;
  }

  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _userKey(_streakKey);
    if (prefs.containsKey(key)) {
      return prefs.getInt(key) ?? 1;
    }
    return prefs.getInt(_streakKey) ?? 1;
  }

  Future<void> setStreak(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userKey(_streakKey), days);
  }

  /// Memeriksa dan memperbarui streak belajar HANYA PADA HARI YANG BERBEDA untuk AKUN TERTENTU.
  Future<int> checkAndUpdateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final streakKey = _userKey(_streakKey);
    final lastLoginKey = _userKey(_lastLoginDateKey);

    final lastLoginStr = prefs.getString(lastLoginKey) ?? prefs.getString(_lastLoginDateKey);
    int currentStreak = prefs.getInt(streakKey) ?? prefs.getInt(_streakKey) ?? 1;

    if (lastLoginStr == null) {
      currentStreak = 1;
      await prefs.setInt(streakKey, currentStreak);
      await prefs.setString(lastLoginKey, todayStr);
    } else if (lastLoginStr != todayStr) {
      try {
        final lastParts = lastLoginStr.split('-');
        final lastDate = DateTime(
          int.parse(lastParts[0]),
          int.parse(lastParts[1]),
          int.parse(lastParts[2]),
        );

        final todayDateOnly = DateTime(now.year, now.month, now.day);
        final diffDays = todayDateOnly.difference(lastDate).inDays;

        if (diffDays == 1) {
          currentStreak += 1;
        } else if (diffDays > 1) {
          currentStreak = 1;
        }

        await prefs.setInt(streakKey, currentStreak);
        await prefs.setString(lastLoginKey, todayStr);
      } catch (e) {
        currentStreak += 1;
        await prefs.setInt(streakKey, currentStreak);
        await prefs.setString(lastLoginKey, todayStr);
      }
    }

    _scheduleStreakWarningNotification(currentStreak);

    return currentStreak;
  }

  Future<void> _scheduleStreakWarningNotification(int streakCount) async {
    try {
      await LocalNotificationService().scheduleDailyReminder(
        hour: 19,
        minute: 0,
        title: 'Streak Belajar Terancam! 🔥',
        body: 'Kamu belum belajar di Netropia hari ini! Buka aplikasi sekarang agar streak $streakCount hari kamu tidak terputus.',
      );
    } catch (_) {}
  }
}
