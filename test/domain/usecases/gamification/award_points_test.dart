import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/user_points.dart';
import 'package:devstack_tasks/domain/repositories/user_points_repository.dart';
import 'package:devstack_tasks/domain/usecases/gamification/award_points.dart';

class MockUserPointsRepository extends Mock implements UserPointsRepository {}

void main() {
  group('AwardPointsUseCase', () {
    late MockUserPointsRepository mockRepository;
    late AwardPointsUseCase useCase;

    setUp(() {
      mockRepository = MockUserPointsRepository();
      useCase = AwardPointsUseCase(mockRepository);
    });

    test('should award 10 points per story point', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.sprintCompleted,
        metadata: {'storyPoints': 8},
      );

      when(() => mockRepository.addPoints('user-1', 80, 'sprint')).thenAnswer(
          (_) async => const Right(UserPoints(userId: 'user-1', totalPoints: 80)));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.addPoints('user-1', 80, 'sprint')).called(1);
    });

    test('should award 15 points for code review given', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.codeReviewGiven,
        metadata: {},
      );

      when(() => mockRepository.addPoints('user-1', 15, 'codeReview'))
          .thenAnswer((_) async =>
              const Right(UserPoints(userId: 'user-1', totalPoints: 15)));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.addPoints('user-1', 15, 'codeReview'))
          .called(1);
    });

    test('should award 25 points for technical debt resolved', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.techDebtResolved,
        metadata: {'isCritical': false},
      );

      when(() => mockRepository.addPoints('user-1', 25, 'techDebt')).thenAnswer(
          (_) async => const Right(UserPoints(userId: 'user-1', totalPoints: 25)));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.addPoints('user-1', 25, 'techDebt'))
          .called(1);
    });

    test('should award bonus 50 points for critical tech debt', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.techDebtResolved,
        metadata: {'isCritical': true},
      );

      when(() => mockRepository.addPoints('user-1', 50, 'techDebt')).thenAnswer(
          (_) async => const Right(UserPoints(userId: 'user-1', totalPoints: 50)));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.addPoints('user-1', 50, 'techDebt'))
          .called(1);
    });

    test('should award 100 points for sprint completion bonus', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.sprintCompleted,
        metadata: {'storyPoints': 40, 'completionBonus': true},
      );

      when(() => mockRepository.addPoints('user-1', 500, 'sprint')).thenAnswer(
          (_) async => const Right(UserPoints(userId: 'user-1', totalPoints: 500)));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.addPoints('user-1', 500, 'sprint')).called(1);
    });

    test('should return failure when repository fails', () async {
      const params = AwardPointsParams(
        userId: 'user-1',
        action: PointAction.sprintCompleted,
        metadata: {'storyPoints': 5},
      );

      when(() => mockRepository.addPoints(any(), any(), any()))
          .thenAnswer((_) async => const Left(ServerFailure()));

      final result = await useCase(params);

      expect(result.isLeft(), isTrue);
    });
  });
}
