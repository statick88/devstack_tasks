import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as task_entity;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';

class GetTasksParams {
  final String projectId;

  const GetTasksParams({required this.projectId});
}

class GetTasksUseCase
    implements UseCase<List<task_entity.Task>, GetTasksParams> {
  final TaskRepository _repository;

  GetTasksUseCase(this._repository);

  @override
  Future<Either<Failure, List<task_entity.Task>>> call(GetTasksParams params) {
    return _repository.getTasks(params.projectId);
  }
}
