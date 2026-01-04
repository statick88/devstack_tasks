import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';

class DeleteSprintParams {
  final String sprintId;

  const DeleteSprintParams({required this.sprintId});
}

class DeleteSprintUseCase implements UseCase<void, DeleteSprintParams> {
  final SprintRepository _repository;

  DeleteSprintUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(DeleteSprintParams params) {
    return _repository.deleteSprint(params.sprintId);
  }
}
