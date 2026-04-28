import 'package:hive_flutter/hive_flutter.dart';

class OfflineCacheService {
  static const String taskBox = 'tasks_cache';
  static const String profileBox = 'profile_cache';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(taskBox);
    await Hive.openBox(profileBox);
  }

  static Future<void> cacheTasks(List<dynamic> tasks) async {
    final box = Hive.box(taskBox);
    await box.put('all_tasks', tasks);
  }

  static List<dynamic> getCachedTasks() {
    final box = Hive.box(taskBox);
    return box.get('all_tasks', defaultValue: []);
  }

  static Future<void> cacheProfile(Map<String, dynamic> profile) async {
    final box = Hive.box(profileBox);
    await box.put('user_profile', profile);
  }

  static Map<String, dynamic> getCachedProfile() {
    final box = Hive.box(profileBox);
    return Map<String, dynamic>.from(box.get('user_profile', defaultValue: {}));
  }

  static Future<void> clearCache() async {
    await Hive.box(taskBox).clear();
    await Hive.box(profileBox).clear();
  }
}
