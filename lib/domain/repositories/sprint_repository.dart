// lib/domain/repositories/sprint_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/sprint_entity.dart';

abstract class SprintRepository {
  Future<Either<Failure, List<Sprint>>> getSprints(String projectId);
  Future<Either<Failure, Sprint>> createSprint(Sprint sprint);
  Future<Either<Failure, Sprint>> updateSprint(Sprint sprint);
  Future<Either<Failure, void>> deleteSprint(String sprintId);
  Future<Either<Failure, Sprint>> completeSprint(
      String sprintId, int completedPoints);
  Stream<Either<Failure, List<Sprint>>> watchSprints(String projectId);
}
