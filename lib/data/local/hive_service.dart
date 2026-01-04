// lib/data/local/hive_service.dart
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String boxUser = 'user_preferences';
  static const String boxSync = 'sync_queue';
  static const String keyCurrentUserId = 'currentUserId';
  static const String keyLastSync = 'lastSyncTimestamp';
  static const String keyOnlineMode = 'onlineMode';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(boxUser);
    await Hive.openBox<dynamic>(boxSync);
  }

  Future<String?> getCurrentUserId() async {
    final box = Hive.box<String>(boxUser);
    return box.get(keyCurrentUserId);
  }

  Future<void> setCurrentUserId(String userId) async {
    final box = Hive.box<String>(boxUser);
    await box.put(keyCurrentUserId, userId);
  }

  Future<DateTime?> getLastSyncTimestamp() async {
    final box = Hive.box<String>(boxUser);
    final timestamp = box.get(keyLastSync);
    return timestamp != null ? DateTime.parse(timestamp) : null;
  }

  Future<void> setLastSyncTimestamp(DateTime timestamp) async {
    final box = Hive.box<String>(boxUser);
    await box.put(keyLastSync, timestamp.toIso8601String());
  }

  Future<bool> isOnlineMode() async {
    final box = Hive.box<dynamic>(boxUser);
    return box.get(keyOnlineMode, defaultValue: true) as bool;
  }

  Future<void> setOnlineMode(bool online) async {
    final box = Hive.box<dynamic>(boxUser);
    await box.put(keyOnlineMode, online);
  }

  Future<void> clearUserData() async {
    final userBox = Hive.box<dynamic>(boxUser);
    final syncBox = Hive.box<dynamic>(boxSync);
    await userBox.clear();
    await syncBox.clear();
  }
}
