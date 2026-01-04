import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class ResumePomodoroParams {
  final String sessionId;

  const ResumePomodoroParams({required this.sessionId});
}

class ResumePomodoroUseCase
    implements UseCase<PomodoroSession, ResumePomodoroParams> {
  final PomodoroRepository _repository;

  ResumePomodoroUseCase(this._repository);

  @override
  Future<Either<Failure, PomodoroSession>> call(
      ResumePomodoroParams params) async {
    final activeSessionResult = await _repository.getActiveSession('');
    return activeSessionResult.fold(
      (failure) => Left(failure),
      (activeSession) {
        if (activeSession == null || activeSession.id != params.sessionId) {
          return const Left(NotFoundFailure(message: 'Session not found'));
        }

        final resumedSession = activeSession.copyWith(
          status: PomodoroStatus.running,
        );

        return _repository.updateSession(resumedSession);
      },
    );
  }
}
