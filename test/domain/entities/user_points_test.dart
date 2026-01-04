import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/user_points.dart';

void main() {
  group('UserPoints Entity', () {
    test('should create user points with default values', () {
      const userPoints = UserPoints(
        userId: 'user-1',
      );

      expect(userPoints.totalPoints, equals(0));
      expect(userPoints.currentLevel, equals(1));
      expect(userPoints.streakDays, equals(0));
      expect(userPoints.achievements.isEmpty, isTrue);
    });

    test('should calculate points to next level', () {
      const userPoints = UserPoints(
        userId: 'user-1',
        totalPoints: 50,
        currentLevel: 1,
      );

      expect(userPoints.pointsToNextLevel, equals(50));
    });

    test('should calculate level progress correctly', () {
      const userPoints = UserPoints(
        userId: 'user-1',
        totalPoints: 75,
        currentLevel: 1,
      );

      expect(userPoints.levelProgress, equals(0.75));
    });

    test('should add points correctly', () {
      const userPoints = UserPoints(
        userId: 'user-1',
        totalPoints: 100,
        currentLevel: 1,
        sprintPoints: 60,
        codeReviewPoints: 40,
      );

      final updated = userPoints.copyWith(
        totalPoints: userPoints.totalPoints + 25,
        sprintPoints: userPoints.sprintPoints + 25,
      );

      expect(updated.totalPoints, equals(125));
      expect(updated.sprintPoints, equals(85));
      expect(updated.codeReviewPoints, equals(40));
    });

    test('should level up when threshold reached', () {
      const userPoints = UserPoints(
        userId: 'user-1',
        totalPoints: 90,
        currentLevel: 1,
      );

      final leveledUp = userPoints.copyWith(
        totalPoints: userPoints.totalPoints + 10,
        currentLevel: 2,
      );

      expect(leveledUp.totalPoints, equals(100));
      expect(leveledUp.currentLevel, equals(2));
      expect(leveledUp.pointsToNextLevel, equals(100));
    });

    test('should create achievement', () {
      final achievement = Achievement(
        id: 'first_task',
        name: 'First Blood',
        description: 'Complete your first task',
        pointsAwarded: 50,
        earnedAt: DateTime.now(),
      );

      expect(achievement.id, equals('first_task'));
      expect(achievement.pointsAwarded, equals(50));
    });
  });
}
