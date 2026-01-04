import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class StopPomodoroParams {
  final String sessionId;

  const StopPomodoroParams({required this.sessionId});
}

class StopPomodoroUseCase implements UseCase<void, StopPomodoroParams> {
  final PomodoroRepository _repository;

  StopPomodoroUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(StopPomodoroParams params) async {
    final activeSessionResult = await _repository.getActiveSession('');
    return activeSessionResult.fold(
      (failure) => Left(failure),
      (activeSession) {
        if (activeSession == null || activeSession.id != params.sessionId) {
          return const Left(NotFoundFailure(message: 'Session not found'));
        }

        return _repository.cancelSession(params.sessionId);
      },
    );
  }
}
