// Core constants
class AppConstants {
  static const String appName = 'DevStack Tasks';
  static const String appVersion = '1.0.0';
  static const int cacheTimeoutMinutes = 5;
}

// Firebase collections
class FirebaseCollections {
  static const String users = 'users';
  static const String projects = 'projects';
  static const String tasks = 'tasks';
  static const String sprints = 'sprints';
  static const String pomodoroSessions = 'pomodoro_sessions';
}

// Local storage keys
class LocalStorageKeys {
  static const String currentUserId = 'currentUserId';
  static const String lastSyncTimestamp = 'lastSyncTimestamp';
  static const String userPreferences = 'userPreferences';
}
