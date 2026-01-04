// lib/presentation/blocs/task/task_state.dart
import 'package:equatable/equatable.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_module;
import 'package:devstack_tasks/presentation/blocs/task/task_event.dart';

class TaskState extends Equatable {
  final List<task_module.Task> tasks;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? successMessage;
  final TaskFilter filter;
  final String projectId;
  final bool isConnected;
  final bool isOfflineMode; // true si datos son solo de cache local
  final bool isSyncing; // true mientras sincroniza con server

  const TaskState({
    this.tasks = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.successMessage,
    this.filter = TaskFilter.all,
    this.projectId = '',
    this.isConnected = true,
    this.isOfflineMode = false,
    this.isSyncing = false,
  });

  List<task_module.Task> get filteredTasks {
    switch (filter) {
      case TaskFilter.all:
      case TaskFilter.myTasks:
        return tasks;
      case TaskFilter.urgent:
        return tasks
            .where(
              (t) =>
                  t.priority == task_module.TaskPriority.high ||
                  t.priority == task_module.TaskPriority.critical,
            )
            .toList();
      case TaskFilter.completed:
        return tasks
            .where((t) => t.status == task_module.TaskStatus.done)
            .toList();
      case TaskFilter.inProgress:
        return tasks
            .where((t) => t.status == task_module.TaskStatus.inProgress)
            .toList();
      case TaskFilter.technicalDebt:
        return tasks.where((t) => t.isTechnicalDebt).toList();
    }
  }

  Map<task_module.TaskStatus, List<task_module.Task>> get tasksByStatus {
    return {
      task_module.TaskStatus.todo: filteredTasks
          .where((t) => t.status == task_module.TaskStatus.todo)
          .toList(),
      task_module.TaskStatus.inProgress: filteredTasks
          .where((t) => t.status == task_module.TaskStatus.inProgress)
          .toList(),
      task_module.TaskStatus.review: filteredTasks
          .where((t) => t.status == task_module.TaskStatus.review)
          .toList(),
      task_module.TaskStatus.done: filteredTasks
          .where((t) => t.status == task_module.TaskStatus.done)
          .toList(),
    };
  }

  TaskState copyWith({
    List<task_module.Task>? tasks,
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? successMessage,
    TaskFilter? filter,
    String? projectId,
    bool? isConnected,
    bool? isOfflineMode,
    bool? isSyncing,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
      filter: filter ?? this.filter,
      projectId: projectId ?? this.projectId,
      isConnected: isConnected ?? this.isConnected,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [
        tasks,
        isLoading,
        isSaving,
        error,
        successMessage,
        filter,
        projectId,
        isConnected,
        isOfflineMode,
        isSyncing,
      ];
}
