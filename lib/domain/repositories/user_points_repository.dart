// lib/domain/repositories/user_points_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/user_points.dart';

abstract class UserPointsRepository {
  Future<Either<Failure, UserPoints>> getUserPoints(String userId);
  Future<Either<Failure, UserPoints>> addPoints(
      String userId, int points, String category);
  Future<Either<Failure, UserPoints>> deductPoints(String userId, int points);
  Future<Either<Failure, UserPoints>> addAchievement(
      String userId, Achievement achievement);
  Future<Either<Failure, int>> getStreak(String userId);
  Future<Either<Failure, UserPoints>> updateStreak(String userId, int days);
}
