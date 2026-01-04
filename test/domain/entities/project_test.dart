import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/project.dart';

void main() {
  group('Project Entity', () {
    test('should create project with required fields', () {
      final project = Project(
        id: 'project-1',
        name: 'DevStack Backend',
        description: 'Backend services for DevStack',
        ownerId: 'owner-1',
        members: const ['user-1', 'user-2'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(project.name, equals('DevStack Backend'));
      expect(project.members.length, equals(2));
      expect(project.velocityHistory.isEmpty, isTrue);
    });

    test('should add member correctly', () {
      final project = Project(
        id: 'project-1',
        name: 'Test Project',
        description: 'Test description',
        ownerId: 'owner-1',
        members: const ['user-1'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updated = project.copyWith(
        members: [...project.members, 'user-2'],
      );

      expect(updated.members.length, equals(2));
      expect(updated.members.contains('user-1'), isTrue);
      expect(updated.members.contains('user-2'), isTrue);
    });

    test('should track velocity history', () {
      final project = Project(
        id: 'project-1',
        name: 'Test Project',
        description: 'Test',
        ownerId: 'owner-1',
        members: const ['user-1'],
        velocityHistory: const [45, 52, 48],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(project.velocityHistory.length, equals(3));
      expect(project.averageVelocity, equals(48));
    });

    test('should calculate average velocity correctly', () {
      final project = Project(
        id: 'project-1',
        name: 'Test',
        description: 'Test',
        ownerId: 'owner-1',
        members: const ['user-1'],
        velocityHistory: const [40, 60],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(project.averageVelocity, equals(50));
    });

    test('should return 0 for average when no velocity history', () {
      final project = Project(
        id: 'project-1',
        name: 'Test',
        description: 'Test',
        ownerId: 'owner-1',
        members: const ['user-1'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(project.averageVelocity, equals(0));
    });
  });
}
