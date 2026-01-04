// lib/domain/repositories/task_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_module;

abstract class TaskRepository {
  Future<Either<Failure, List<task_module.Task>>> getTasks(String projectId);
  Future<Either<Failure, task_module.Task>> createTask(task_module.Task task);
  Future<Either<Failure, task_module.Task>> updateTask(task_module.Task task);
  Future<Either<Failure, void>> deleteTask(String taskId);
  Stream<Either<Failure, List<task_module.Task>>> watchTasks(String projectId);
}
