import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/sprint_entity.dart';

void main() {
  group('Sprint Entity', () {
    test('should create sprint with required fields', () {
      final sprint = Sprint(
        id: 'sprint-1',
        projectId: 'project-1',
        name: 'Sprint 1',
        goal: 'Complete authentication',
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 14),
        capacityPoints: 40,
        status: SprintStatus.planning,
        tasks: const ['task-1', 'task-2'],
      );

      expect(sprint.name, equals('Sprint 1'));
      expect(sprint.capacityPoints, equals(40));
      expect(sprint.tasks.length, equals(2));
    });

    test('should calculate sprint duration correctly', () {
      final sprint = Sprint(
        id: 'sprint-1',
        projectId: 'project-1',
        name: 'Sprint 1',
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 15),
        capacityPoints: 40,
        status: SprintStatus.active,
        tasks: const [],
      );

      expect(sprint.durationDays, equals(14));
    });

    test('should identify active sprint', () {
      final activeSprint = Sprint(
        id: 'sprint-1',
        projectId: 'project-1',
        name: 'Active Sprint',
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        endDate: DateTime.now().add(const Duration(days: 9)),
        capacityPoints: 40,
        status: SprintStatus.active,
        tasks: const [],
      );

      expect(activeSprint.isActive, isTrue);
      expect(activeSprint.isCompleted, isFalse);
    });

    test('should identify completed sprint', () {
      final completedSprint = Sprint(
        id: 'sprint-1',
        projectId: 'project-1',
        name: 'Completed Sprint',
        startDate: DateTime.now().subtract(const Duration(days: 20)),
        endDate: DateTime.now().subtract(const Duration(days: 6)),
        capacityPoints: 40,
        status: SprintStatus.completed,
        tasks: const [],
      );

      expect(completedSprint.isActive, isFalse);
      expect(completedSprint.isCompleted, isTrue);
    });

    test('should calculate completion percentage', () {
      final sprint = Sprint(
        id: 'sprint-1',
        projectId: 'project-1',
        name: 'Sprint 1',
        startDate: DateTime.now().subtract(const Duration(days: 7)),
        endDate: DateTime.now().add(const Duration(days: 7)),
        capacityPoints: 40,
        status: SprintStatus.active,
        tasks: const ['t1', 't2', 't3', 't4'],
        completedTaskIds: const ['t1', 't2'],
      );

      expect(sprint.completionPercentage, equals(50.0));
    });
  });
}
