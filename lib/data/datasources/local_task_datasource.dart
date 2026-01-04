// lib/data/datasources/local_task_datasource.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:devstack_tasks/data/models/task_model.dart';

class LocalTaskDataSource {
  static const String tasksBoxName = 'tasks';

  Future<Box<TaskModel>> _getTasksBox() async {
    return await Hive.openBox<TaskModel>(tasksBoxName);
  }

  Future<List<TaskModel>> getTasks(String projectId) async {
    final box = await _getTasksBox();
    return box.values.where((task) => task.projectId == projectId).toList();
  }

  Future<TaskModel?> getTask(String taskId) async {
    final box = await _getTasksBox();
    return box.get(taskId);
  }

  Future<void> saveTask(TaskModel task) async {
    final box = await _getTasksBox();
    await box.put(task.id, task);
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    final box = await _getTasksBox();
    final Map<String, TaskModel> taskMap = {
      for (var task in tasks) task.id: task
    };
    await box.putAll(taskMap);
  }

  Future<void> deleteTask(String taskId) async {
    final box = await _getTasksBox();
    await box.delete(taskId);
  }

  Future<void> deleteTasksForProject(String projectId) async {
    final box = await _getTasksBox();
    final keysToDelete = box.keys.where((key) {
      final task = box.get(key);
      return task?.projectId == projectId;
    }).toList();

    await box.deleteAll(keysToDelete);
  }

  Future<void> clearAllTasks() async {
    final box = await _getTasksBox();
    await box.clear();
  }

  Stream<List<TaskModel>> watchTasks(String projectId) async* {
    final box = await _getTasksBox();

    // Emit initial state
    yield box.values.where((task) => task.projectId == projectId).toList();

    // Listen to box changes
    await for (final _ in box.watch()) {
      yield box.values.where((task) => task.projectId == projectId).toList();
    }
  }

  Stream<TaskModel?> watchTask(String taskId) async* {
    final box = await _getTasksBox();

    // Emit initial state
    yield box.get(taskId);

    // Listen to specific key changes
    await for (final BoxEvent event in box.watch(key: taskId)) {
      yield event.value as TaskModel?;
    }
  }
}
