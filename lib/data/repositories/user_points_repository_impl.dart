import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/user_points.dart';
import 'package:devstack_tasks/domain/repositories/user_points_repository.dart';

class UserPointsRepositoryImpl implements UserPointsRepository {
  final FirebaseFirestore _firestore;

  UserPointsRepositoryImpl(this._firestore);

  @override
  Future<Either<Failure, UserPoints>> getUserPoints(String userId) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .get();

      if (!userDoc.exists) {
        final defaultPoints = _createDefaultPoints(userId);
        return Right(defaultPoints);
      }

      return Right(_userPointsFromFirestore(userDoc.data()!, userId));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPoints>> addPoints(
      String userId, int points, String category) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .get();

      UserPoints currentPoints;
      if (!userDoc.exists) {
        currentPoints = _createDefaultPoints(userId);
      } else {
        currentPoints = _userPointsFromFirestore(userDoc.data()!, userId);
      }

      final updatedPoints = currentPoints.copyWith(
        totalPoints: currentPoints.totalPoints + points,
      );

      switch (category) {
        case 'sprint':
          updatedPoints.copyWith(
              sprintPoints: currentPoints.sprintPoints + points);
          break;
        case 'codeReview':
          updatedPoints.copyWith(
              codeReviewPoints: currentPoints.codeReviewPoints + points);
          break;
        case 'techDebt':
          updatedPoints.copyWith(
              techDebtReductionPoints:
                  currentPoints.techDebtReductionPoints + points);
          break;
      }

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .set({
        'totalPoints': updatedPoints.totalPoints,
        'currentLevel': updatedPoints.currentLevel,
        'sprintPoints': updatedPoints.sprintPoints,
        'codeReviewPoints': updatedPoints.codeReviewPoints,
        'techDebtReductionPoints': updatedPoints.techDebtReductionPoints,
        'streakDays': updatedPoints.streakDays,
      });

      return Right(updatedPoints);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPoints>> deductPoints(
      String userId, int points) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .get();

      if (!userDoc.exists) {
        return const Left(NotFoundFailure(message: 'User points not found'));
      }

      final currentPoints = _userPointsFromFirestore(userDoc.data()!, userId);
      final newTotal = (currentPoints.totalPoints - points)
          .clamp(0, double.infinity)
          .toInt();

      final updatedPoints = currentPoints.copyWith(totalPoints: newTotal);

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .update({'totalPoints': updatedPoints.totalPoints});

      return Right(updatedPoints);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPoints>> addAchievement(
      String userId, Achievement achievement) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('achievements')
          .doc(achievement.id)
          .set({
        'name': achievement.name,
        'description': achievement.description,
        'pointsAwarded': achievement.pointsAwarded,
        'earnedAt': Timestamp.fromDate(achievement.earnedAt),
      });

      final pointsResult = await getUserPoints(userId);
      return pointsResult;
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getStreak(String userId) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .get();

      if (!userDoc.exists) {
        return const Right(0);
      }

      final streakDays = (userDoc.data()!['streakDays'] as num?)?.toInt() ?? 0;
      return Right(streakDays);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserPoints>> updateStreak(
      String userId, int days) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .get();

      if (!userDoc.exists) {
        final defaultPoints = _createDefaultPoints(userId);
        final newPoints = defaultPoints.copyWith(streakDays: days);
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('points')
            .doc('current')
            .set({'streakDays': days});
        return Right(newPoints);
      }

      final currentPoints = _userPointsFromFirestore(userDoc.data()!, userId);
      final updatedPoints = currentPoints.copyWith(streakDays: days);

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('points')
          .doc('current')
          .update({'streakDays': days});

      return Right(updatedPoints);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  UserPoints _createDefaultPoints(String userId) {
    return UserPoints(
      userId: userId,
      totalPoints: 0,
      currentLevel: 1,
      sprintPoints: 0,
      codeReviewPoints: 0,
      techDebtReductionPoints: 0,
      streakDays: 0,
      achievements: const [],
    );
  }

  UserPoints _userPointsFromFirestore(
      Map<String, dynamic> data, String userId) {
    return UserPoints(
      userId: userId,
      totalPoints: (data['totalPoints'] as num?)?.toInt() ?? 0,
      currentLevel: (data['currentLevel'] as num?)?.toInt() ?? 1,
      sprintPoints: (data['sprintPoints'] as num?)?.toInt() ?? 0,
      codeReviewPoints: (data['codeReviewPoints'] as num?)?.toInt() ?? 0,
      techDebtReductionPoints:
          (data['techDebtReductionPoints'] as num?)?.toInt() ?? 0,
      streakDays: (data['streakDays'] as num?)?.toInt() ?? 0,
      achievements: const [],
    );
  }
}
