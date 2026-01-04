import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/sprint_entity.dart';
import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';

class GetSprintsParams {
  final String projectId;

  const GetSprintsParams({required this.projectId});
}

class GetSprintsUseCase implements UseCase<List<Sprint>, GetSprintsParams> {
  final SprintRepository _repository;

  GetSprintsUseCase(this._repository);

  @override
  Future<Either<Failure, List<Sprint>>> call(GetSprintsParams params) {
    return _repository.getSprints(params.projectId);
  }
}
