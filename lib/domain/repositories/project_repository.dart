// lib/domain/repositories/project_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/project.dart';

abstract class ProjectRepository {
  Future<Either<Failure, List<Project>>> getProjects(String userId);
  Future<Either<Failure, Project>> createProject(Project project);
  Future<Either<Failure, Project>> updateProject(Project project);
  Future<Either<Failure, void>> deleteProject(String projectId);
  Future<Either<Failure, Project>> addMember(String projectId, String userId);
  Future<Either<Failure, Project>> removeMember(
      String projectId, String userId);
  Stream<Either<Failure, List<Project>>> watchProjects(String userId);
}
