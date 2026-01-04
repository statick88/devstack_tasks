import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class RemoveMemberParams {
  final String projectId;
  final String userId;

  const RemoveMemberParams({
    required this.projectId,
    required this.userId,
  });
}

class RemoveMemberUseCase implements UseCase<Project, RemoveMemberParams> {
  final ProjectRepository _repository;

  RemoveMemberUseCase(this._repository);

  @override
  Future<Either<Failure, Project>> call(RemoveMemberParams params) {
    return _repository.removeMember(params.projectId, params.userId);
  }
}
