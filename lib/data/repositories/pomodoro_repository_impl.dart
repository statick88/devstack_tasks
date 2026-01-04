// lib/data/repositories/pomodoro_repository_impl.dart
import 'dart:async';
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/network/network_info.dart';
import 'package:devstack_tasks/data/datasources/firebase_pomodoro_datasource.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class PomodoroRepositoryImpl implements PomodoroRepository {
  final FirebasePomodoroDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  PomodoroRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
  );

  @override
  Future<Either<Failure, PomodoroSession>> startSession(
      PomodoroSession session) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.createSession(
          session.userId,
          _sessionToMap(session),
        );
        return Right(session);
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to start session: $e'));
    }
  }

  @override
  Future<Either<Failure, PomodoroSession>> updateSession(
      PomodoroSession session) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.updateSession(
          session.userId,
          session.id,
          _sessionToMap(session),
        );
        return Right(session);
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to update session: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> completeSession(String sessionId) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.completeSession('', sessionId);
        return Right(null);
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to complete session: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelSession(String sessionId) async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.updateSession(
          '',
          sessionId,
          {'status': 'completed'},
        );
        return Right(null);
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to cancel session: $e'));
    }
  }

  @override
  Future<Either<Failure, List<PomodoroSession>>> getUserSessions(
      String userId) async {
    try {
      final snapshot = await _remoteDataSource.getUserSessions(userId);
      final sessions = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return _mapToSession(doc.id, data);
      }).toList();

      return Right(sessions);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get user sessions: $e'));
    }
  }

  @override
  Future<Either<Failure, List<PomodoroSession>>> getTaskSessions(
      String taskId) async {
    try {
      final snapshot = await _remoteDataSource.getUserSessions('');
      final sessions = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return _mapToSession(doc.id, data);
      }).toList();

      return Right(sessions);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get task sessions: $e'));
    }
  }

  @override
  Future<Either<Failure, PomodoroSession?>> getActiveSession(
      String userId) async {
    try {
      final snapshot = await _remoteDataSource.getActiveSession(userId);
      if (!snapshot.exists) {
        return Right(null);
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final status = data['status'] as String?;
      if (status != 'running') {
        return Right(null);
      }

      return Right(_mapToSession(snapshot.id, data));
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get active session: $e'));
    }
  }

  @override
  Stream<Either<Failure, PomodoroSession?>> watchActiveSession(String userId) {
    try {
      return _remoteDataSource.watchActiveSession(userId).map((snapshot) {
        try {
          if (snapshot.docs.isEmpty) {
            return Right(null);
          }

          final doc = snapshot.docs.first;
          final data = doc.data() as Map<String, dynamic>;
          return Right(_mapToSession(doc.id, data));
        } catch (e) {
          return Left(DatabaseFailure(message: 'Failed to parse session: $e'));
        }
      });
    } catch (e) {
      return Stream.value(
          Left(DatabaseFailure(message: 'Failed to watch session: $e')));
    }
  }

  PomodoroSession _mapToSession(String id, Map<String, dynamic> data) {
    return PomodoroSession(
      id: id,
      taskId: data['taskId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      startedAt: data['startedAt'] != null
          ? DateTime.tryParse(data['startedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      completedAt: data['completedAt'] != null
          ? DateTime.tryParse(data['completedAt'] as String)
          : null,
      completedFocusSessions: (data['completedFocusSessions'] as int?) ?? 0,
      status: _parseStatus(data['status'] as String?),
      currentPhase: _parsePhase(data['currentPhase'] as String?),
      remainingTime: _parseDuration(data['remainingTime'] as int?),
      totalFocusMinutes: (data['totalFocusMinutes'] as int?) ?? 0,
      totalBreakMinutes: (data['totalBreakMinutes'] as int?) ?? 0,
    );
  }

  PomodoroStatus _parseStatus(String? value) {
    switch (value) {
      case 'idle':
        return PomodoroStatus.idle;
      case 'running':
        return PomodoroStatus.running;
      case 'paused':
        return PomodoroStatus.paused;
      case 'completed':
        return PomodoroStatus.completed;
      default:
        return PomodoroStatus.idle;
    }
  }

  PomodoroPhase _parsePhase(String? value) {
    switch (value) {
      case 'focus':
        return PomodoroPhase.focus;
      case 'shortBreak':
        return PomodoroPhase.shortBreak;
      case 'longBreak':
        return PomodoroPhase.longBreak;
      default:
        return PomodoroPhase.focus;
    }
  }

  Duration _parseDuration(int? seconds) {
    if (seconds == null) {
      return const Duration(minutes: 25);
    }
    return Duration(seconds: seconds);
  }

  Map<String, dynamic> _sessionToMap(PomodoroSession session) {
    return {
      'id': session.id,
      'taskId': session.taskId,
      'userId': session.userId,
      'startedAt': session.startedAt.toIso8601String(),
      'completedAt': session.completedAt?.toIso8601String(),
      'completedFocusSessions': session.completedFocusSessions,
      'status': session.status.name,
      'currentPhase': session.currentPhase.name,
      'remainingTime': session.remainingTime.inSeconds,
      'totalFocusMinutes': session.totalFocusMinutes,
      'totalBreakMinutes': session.totalBreakMinutes,
    };
  }
}
