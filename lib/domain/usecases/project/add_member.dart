import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class AddMemberParams {
  final String projectId;
  final String userId;

  const AddMemberParams({
    required this.projectId,
    required this.userId,
  });
}

class AddMemberUseCase implements UseCase<Project, AddMemberParams> {
  final ProjectRepository _repository;

  AddMemberUseCase(this._repository);

  @override
  Future<Either<Failure, Project>> call(AddMemberParams params) {
    return _repository.addMember(params.projectId, params.userId);
  }
}
