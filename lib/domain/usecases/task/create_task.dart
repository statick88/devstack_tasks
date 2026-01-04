import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_entity;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';

class CreateTaskParams {
  final task_entity.Task task;

  const CreateTaskParams({required this.task});
}

class CreateTaskUseCase implements UseCase<task_entity.Task, CreateTaskParams> {
  final TaskRepository _repository;

  CreateTaskUseCase(this._repository);

  @override
  Future<Either<Failure, task_entity.Task>> call(CreateTaskParams params) {
    return _repository.createTask(params.task);
  }
}
