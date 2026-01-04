import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/repositories/task_repository.dart';

class DeleteTaskParams {
  final String taskId;

  const DeleteTaskParams({required this.taskId});
}

class DeleteTaskUseCase implements UseCase<void, DeleteTaskParams> {
  final TaskRepository _repository;

  DeleteTaskUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(DeleteTaskParams params) {
    return _repository.deleteTask(params.taskId);
  }
}
