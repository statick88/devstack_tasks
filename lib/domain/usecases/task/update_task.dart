import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_entity;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';

class UpdateTaskParams {
  final task_entity.Task task;

  const UpdateTaskParams({required this.task});
}

class UpdateTaskUseCase implements UseCase<task_entity.Task, UpdateTaskParams> {
  final TaskRepository _repository;

  UpdateTaskUseCase(this._repository);

  @override
  Future<Either<Failure, task_entity.Task>> call(UpdateTaskParams params) {
    return _repository.updateTask(params.task);
  }
}
