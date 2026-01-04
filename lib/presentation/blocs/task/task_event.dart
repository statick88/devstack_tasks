// lib/presentation/blocs/task/task_event.dart
import 'package:equatable/equatable.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_module;

enum TaskFilter { all, myTasks, urgent, completed, inProgress, technicalDebt }

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class TaskLoad extends TaskEvent {
  final String projectId;
  const TaskLoad(this.projectId);

  @override
  List<Object?> get props => [projectId];
}

class TaskCreate extends TaskEvent {
  final task_module.Task task;
  const TaskCreate(this.task);

  @override
  List<Object?> get props => [task];
}

class TaskUpdate extends TaskEvent {
  final task_module.Task task;
  const TaskUpdate(this.task);

  @override
  List<Object?> get props => [task];
}

class TaskDelete extends TaskEvent {
  final String taskId;
  final String projectId;
  const TaskDelete(this.taskId, this.projectId);

  @override
  List<Object?> get props => [taskId, projectId];
}

class TaskMove extends TaskEvent {
  final String taskId;
  final String newStatus;
  final String? sprintId;
  const TaskMove(this.taskId, this.newStatus, {this.sprintId});

  @override
  List<Object?> get props => [taskId, newStatus, sprintId];
}

class TaskReorder extends TaskEvent {
  final String taskId;
  final int newPosition;
  const TaskReorder({required this.taskId, required this.newPosition});

  @override
  List<Object?> get props => [taskId, newPosition];
}

class TaskClearMessages extends TaskEvent {
  const TaskClearMessages();

  @override
  List<Object?> get props => [];
}

class TaskFilterChanged extends TaskEvent {
  final TaskFilter filter;
  const TaskFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

class TaskRefresh extends TaskEvent {
  final String projectId;
  const TaskRefresh(this.projectId);

  @override
  List<Object?> get props => [projectId];
}
