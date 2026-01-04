import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class CreateProjectParams {
  final Project project;

  const CreateProjectParams({required this.project});
}

class CreateProjectUseCase implements UseCase<Project, CreateProjectParams> {
  final ProjectRepository _repository;

  CreateProjectUseCase(this._repository);

  @override
  Future<Either<Failure, Project>> call(CreateProjectParams params) {
    return _repository.createProject(params.project);
  }
}
