import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/task.dart';

void main() {
  group('Task Entity', () {
    test('should create task with default values', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        projectId: 'project-1',
        assigneeId: 'user-1',
        createdAt: DateTime.now(),
      );

      expect(task.status, TaskStatus.todo);
      expect(task.priority, TaskPriority.medium);
      expect(task.storyPoints, equals(0));
      expect(task.tags.isEmpty, isTrue);
    });

    test('should identify technical debt tasks', () {
      final debtTask = Task(
        id: 'debt-1',
        title: 'Refactor auth',
        projectId: 'project-1',
        assigneeId: 'user-1',
        technicalDebtNote: 'TODO: improve JWT validation',
        createdAt: DateTime.now(),
      );

      expect(debtTask.isTechnicalDebt, isTrue);

      final normalTask = Task(
        id: 'normal-1',
        title: 'Feature implementation',
        projectId: 'project-1',
        assigneeId: 'user-1',
        createdAt: DateTime.now(),
      );

      expect(normalTask.isTechnicalDebt, isFalse);
    });

    test('should copy with modified values', () {
      final original = Task(
        id: 'test-id',
        title: 'Original Title',
        projectId: 'project-1',
        assigneeId: 'user-1',
        createdAt: DateTime.now(),
      );

      final modified = original.copyWith(
        title: 'Modified Title',
        status: TaskStatus.done,
      );

      expect(modified.id, equals(original.id));
      expect(modified.title, equals('Modified Title'));
      expect(modified.status, equals(TaskStatus.done));
      expect(modified.projectId, equals(original.projectId));
    });
  });
}
