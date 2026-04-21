import 'package:hive_flutter/hive_flutter.dart';

class LocalStorage {
  static const String taskBoxName = 'tasks';
  static const String timeLogBoxName = 'timeLogs';
  static const String syncQueueBoxName = 'syncQueue';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(taskBoxName);
    await Hive.openBox(timeLogBoxName);
    await Hive.openBox(syncQueueBoxName);
  }

  static Box get taskBox => Hive.box(taskBoxName);
  static Box get timeLogBox => Hive.box(timeLogBoxName);
  static Box get syncQueueBox => Hive.box(syncQueueBoxName);

  // Sync Logic
  static Future<void> addToSyncQueue(Map<String, dynamic> data) async {
    await syncQueueBox.add(data);
  }

  static List<dynamic> getPendingSyncItems() {
    return syncQueueBox.values.toList();
  }

  static Future<void> clearSyncQueue() async {
    await syncQueueBox.clear();
  }
}
