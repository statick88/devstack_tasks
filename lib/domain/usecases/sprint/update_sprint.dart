import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/sprint_entity.dart';
import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';

class UpdateSprintParams {
  final Sprint sprint;

  const UpdateSprintParams({required this.sprint});
}

class UpdateSprintUseCase implements UseCase<Sprint, UpdateSprintParams> {
  final SprintRepository _repository;

  UpdateSprintUseCase(this._repository);

  @override
  Future<Either<Failure, Sprint>> call(UpdateSprintParams params) {
    return _repository.updateSprint(params.sprint);
  }
}
