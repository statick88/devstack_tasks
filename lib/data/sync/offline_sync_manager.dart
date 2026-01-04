import 'package:devstack_tasks/core/network/network_info.dart';

class OfflineSyncManager {
  final NetworkInfo _networkInfo;

  OfflineSyncManager(this._networkInfo);

  Future<void> syncAll() async {
    if (!await _networkInfo.isConnected) {
      return;
    }

    await syncTasks();
    await syncPomodoroSessions();
  }

  Future<void> syncTasks() async {
    // Task sync is handled within TaskRepositoryImpl
    // This is a placeholder for future batch sync operations
  }

  Future<void> syncPomodoroSessions() async {
    // Pomodoro session sync is handled within PomodoroRepositoryImpl
    // This is a placeholder for future batch sync operations
  }

  Future<bool> get isConnected => _networkInfo.isConnected;
}
