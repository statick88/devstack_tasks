// lib/domain/repositories/pomodoro_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';

abstract class PomodoroRepository {
  Future<Either<Failure, PomodoroSession>> startSession(
      PomodoroSession session);
  Future<Either<Failure, PomodoroSession>> updateSession(
      PomodoroSession session);
  Future<Either<Failure, void>> completeSession(String sessionId);
  Future<Either<Failure, void>> cancelSession(String sessionId);
  Future<Either<Failure, List<PomodoroSession>>> getUserSessions(String userId);
  Future<Either<Failure, List<PomodoroSession>>> getTaskSessions(String taskId);
  Future<Either<Failure, PomodoroSession?>> getActiveSession(String userId);
  Stream<Either<Failure, PomodoroSession?>> watchActiveSession(String userId);
}
