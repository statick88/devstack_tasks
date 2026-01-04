import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/sprint_entity.dart';
import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';

class CreateSprintParams {
  final Sprint sprint;

  const CreateSprintParams({required this.sprint});
}

class CreateSprintUseCase implements UseCase<Sprint, CreateSprintParams> {
  final SprintRepository _repository;

  CreateSprintUseCase(this._repository);

  @override
  Future<Either<Failure, Sprint>> call(CreateSprintParams params) {
    return _repository.createSprint(params.sprint);
  }
}
