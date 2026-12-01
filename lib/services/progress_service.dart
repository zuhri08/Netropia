import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _activityKey = 'recent_activities';

  static const List<String> modules = [
    'k3',
    'komponen_komputer',
    'perangkat_jaringan',
    'dasar_jaringan',
    'ip_address',
    'kabel_jaringan',
  ];

  static const List<String> featureSuffixes = [
    'pre_test',
    'post_test',
    'penugasan',
    'portofolio',
    'peta_konsep',
    'forum_diskusi',
    'evaluasi',
  ];

  String get _currentUserId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null && uid.isNotEmpty ? uid : 'guest';
  }

  String _userKey(String key) => 'user_${_currentUserId}_$key';

  Future<bool> isLessonCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = _currentUserId;
    final userSpecificKey = 'progress_${uid}_$lessonId';

    if (prefs.containsKey(userSpecificKey)) {
      return prefs.getBool(userSpecificKey) ?? false;
    }

    // Fallback migrasi jika pernah ada progress legacy tanpa userId
    final legacyVal = prefs.getBool('progress_$lessonId');
    if (legacyVal != null) {
      await prefs.setBool(userSpecificKey, legacyVal);
      return legacyVal;
    }

    return false;
  }

  Future<void> setLessonCompleted(String lessonId, [bool completed = true]) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = _currentUserId;
    await prefs.setBool('progress_${uid}_$lessonId', completed);
  }

  Future<int> getOverallProgress() async {
    final List<String> allKeys = [];

    // All module features
    for (final module in modules) {
      for (final suffix in featureSuffixes) {
        allKeys.add('${module}_$suffix');
      }
    }

    // Legacy dasar_jaringan sub-lessons
    allKeys.addAll([
      'pengertian_jaringan',
      'tujuan_manfaat_jaringan',
      'cara_kerja_jaringan',
      'jenis_jaringan',
      'topologi_jaringan',
      'protokol_jaringan',
      'keamanan_jaringan',
      'penerapan_jaringan',
    ]);

    int completedCount = 0;

    for (final key in allKeys) {
      final isDone = await isLessonCompleted(key);
      if (isDone) {
        completedCount++;
      }
    }

    if (allKeys.isEmpty) {
      return 0;
    }

    return ((completedCount / allKeys.length) * 100).round();
  }

  Future<int> getModuleProgress(String materiId) async {
    final List<String> keys = featureSuffixes.map((s) => '${materiId}_$s').toList();
    int completedCount = 0;

    for (final key in keys) {
      if (await isLessonCompleted(key)) {
        completedCount++;
      }
    }

    if (keys.isEmpty) return 0;
    return ((completedCount / keys.length) * 100).round();
  }

  Future<void> saveActivity({
    required String title,
    required String subtitle,
    required String time,
    required String type,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _userKey(_activityKey);
    final activities = prefs.getStringList(key) ?? [];

    final activity = [title, subtitle, time, type].join('|||');

    activities.removeWhere((item) => item.startsWith('$title|||'));
    activities.insert(0, activity);

    if (activities.length > 15) {
      activities.removeRange(15, activities.length);
    }

    await prefs.setStringList(key, activities);
  }

  Future<List<Map<String, String>>> getRecentActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _userKey(_activityKey);
    final activities = prefs.getStringList(key) ?? [];

    return activities.map((item) {
      final parts = item.split('|||');
      return {
        'title': parts.isNotEmpty ? parts[0] : '',
        'subtitle': parts.length > 1 ? parts[1] : '',
        'time': parts.length > 2 ? parts[2] : '',
        'type': parts.length > 3 ? parts[3] : '',
      };
    }).toList();
  }

  Future<void> clearActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _userKey(_activityKey);
    await prefs.remove(key);
  }
}
