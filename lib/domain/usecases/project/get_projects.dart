import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class GetProjectsParams {
  final String userId;

  const GetProjectsParams({required this.userId});
}

class GetProjectsUseCase implements UseCase<List<Project>, GetProjectsParams> {
  final ProjectRepository _repository;

  GetProjectsUseCase(this._repository);

  @override
  Future<Either<Failure, List<Project>>> call(GetProjectsParams params) {
    return _repository.getProjects(params.userId);
  }
}
