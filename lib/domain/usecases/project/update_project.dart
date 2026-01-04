import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class UpdateProjectParams {
  final Project project;

  const UpdateProjectParams({required this.project});
}

class UpdateProjectUseCase implements UseCase<Project, UpdateProjectParams> {
  final ProjectRepository _repository;

  UpdateProjectUseCase(this._repository);

  @override
  Future<Either<Failure, Project>> call(UpdateProjectParams params) {
    return _repository.updateProject(params.project);
  }
}
