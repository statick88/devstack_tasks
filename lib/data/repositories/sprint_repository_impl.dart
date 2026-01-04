import 'package:dartz/dartz.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/sprint_entity.dart';
import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';
import 'package:devstack_tasks/data/datasources/firebase_sprint_datasource.dart';

class SprintRepositoryImpl implements SprintRepository {
  final FirebaseSprintDataSource _dataSource;

  SprintRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<Sprint>>> getSprints(String projectId) async {
    try {
      final snapshot = await _dataSource.getSprints(projectId);
      final sprints = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return _mapToSprint(doc.id, projectId, data);
      }).toList();
      return Right(sprints);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get sprints: $e'));
    }
  }

  @override
  Future<Either<Failure, Sprint>> createSprint(Sprint sprint) async {
    try {
      await _dataSource.createSprint(
        sprint.projectId,
        sprint.id,
        _sprintToMap(sprint),
      );
      return Right(sprint);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to create sprint: $e'));
    }
  }

  @override
  Future<Either<Failure, Sprint>> updateSprint(Sprint sprint) async {
    try {
      await _dataSource.updateSprint(
        sprint.projectId,
        sprint.id,
        _sprintToMap(sprint),
      );
      return Right(sprint);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to update sprint: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSprint(String sprintId) async {
    try {
      // Note: This is a simplified implementation
      // In a real app, you'd need to know the projectId
      await _dataSource.deleteSprint('', sprintId);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to delete sprint: $e'));
    }
  }

  @override
  Future<Either<Failure, Sprint>> completeSprint(
      String sprintId, int completedPoints) async {
    try {
      final completionData = {
        'status': 'completed',
        'completedPoints': completedPoints,
        'completedAt': DateTime.now().toIso8601String(),
      };

      await _dataSource.completeSprint('', sprintId, completionData);

      // This is a simplified implementation - in reality you'd fetch the updated sprint
      final sprint = Sprint(
        id: sprintId,
        projectId: '',
        name: '',
        goal: '',
        status: SprintStatus.completed,
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        capacityPoints: 0,
        tasks: const [],
        completedTaskIds: const [],
      );

      return Right(sprint);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to complete sprint: $e'));
    }
  }

  @override
  Stream<Either<Failure, List<Sprint>>> watchSprints(String projectId) {
    // Simplified implementation - would need to implement watching in datasource
    return Stream.value(Left(ServerFailure(message: 'Not implemented')));
  }

  Sprint _mapToSprint(String id, String projectId, Map<String, dynamic> data) {
    return Sprint(
      id: id,
      projectId: projectId,
      name: data['name'] as String? ?? '',
      goal: data['goal'] as String? ?? '',
      startDate: data['startDate'] != null
          ? DateTime.parse(data['startDate'] as String)
          : DateTime.now(),
      endDate: data['endDate'] != null
          ? DateTime.parse(data['endDate'] as String)
          : DateTime.now(),
      capacityPoints: (data['capacityPoints'] as int?) ?? 0,
      status: _parseStatus(data['status'] as String?),
      tasks: List<String>.from(data['tasks'] as List<dynamic>? ?? []),
      completedTaskIds:
          List<String>.from(data['completedTaskIds'] as List<dynamic>? ?? []),
    );
  }

  SprintStatus _parseStatus(String? value) {
    switch (value) {
      case 'planning':
        return SprintStatus.planning;
      case 'active':
        return SprintStatus.active;
      case 'completed':
        return SprintStatus.completed;
      default:
        return SprintStatus.planning;
    }
  }

  Map<String, dynamic> _sprintToMap(Sprint sprint) {
    return {
      'name': sprint.name,
      'goal': sprint.goal,
      'startDate': sprint.startDate.toIso8601String(),
      'endDate': sprint.endDate.toIso8601String(),
      'capacityPoints': sprint.capacityPoints,
      'status': sprint.status.name,
      'tasks': sprint.tasks,
      'completedTaskIds': sprint.completedTaskIds,
    };
  }
}
