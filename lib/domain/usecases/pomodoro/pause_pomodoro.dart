import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class PausePomodoroParams {
  final String sessionId;

  const PausePomodoroParams({required this.sessionId});
}

class PausePomodoroUseCase
    implements UseCase<PomodoroSession, PausePomodoroParams> {
  final PomodoroRepository _repository;

  PausePomodoroUseCase(this._repository);

  @override
  Future<Either<Failure, PomodoroSession>> call(
      PausePomodoroParams params) async {
    final activeSessionResult = await _repository.getActiveSession('');
    return activeSessionResult.fold(
      (failure) => Left(failure),
      (activeSession) {
        if (activeSession == null || activeSession.id != params.sessionId) {
          return const Left(NotFoundFailure(message: 'Session not found'));
        }

        final pausedSession = activeSession.copyWith(
          status: PomodoroStatus.paused,
        );

        return _repository.updateSession(pausedSession);
      },
    );
  }
}
