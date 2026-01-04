import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class DeleteProjectParams {
  final String projectId;

  const DeleteProjectParams({required this.projectId});
}

class DeleteProjectUseCase implements UseCase<void, DeleteProjectParams> {
  final ProjectRepository _repository;

  DeleteProjectUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(DeleteProjectParams params) {
    return _repository.deleteProject(params.projectId);
  }
}
