import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/user.dart';

void main() {
  group('User Entity', () {
    test('should create user with required fields', () {
      final user = User(
        id: 'user-1',
        email: 'dev@example.com',
        createdAt: DateTime.now(),
      );

      expect(user.id, equals('user-1'));
      expect(user.email, equals('dev@example.com'));
      expect(user.displayName, isNull);
      expect(user.avatarUrl, isNull);
    });

    test('should create user with all fields', () {
      final user = User(
        id: 'user-1',
        email: 'dev@example.com',
        displayName: 'John Developer',
        avatarUrl: 'https://avatar.url/image.png',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.displayName, equals('John Developer'));
      expect(user.avatarUrl, equals('https://avatar.url/image.png'));
    });

    test('should copy with modified values', () {
      final original = User(
        id: 'user-1',
        email: 'old@example.com',
        createdAt: DateTime.now(),
      );

      final updated = original.copyWith(
        email: 'new@example.com',
        displayName: 'Updated Name',
      );

      expect(updated.id, equals(original.id));
      expect(updated.email, equals('new@example.com'));
      expect(updated.displayName, equals('Updated Name'));
    });
  });
}
