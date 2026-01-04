// lib/domain/usecases/pomodoro/start_pomodoro.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class StartPomodoroParams {
  final String taskId;
  final String userId;

  const StartPomodoroParams({
    required this.taskId,
    required this.userId,
  });
}

class StartPomodoroUseCase
    implements UseCase<PomodoroSession, StartPomodoroParams> {
  final PomodoroRepository _repository;

  StartPomodoroUseCase(this._repository);

  @override
  Future<Either<Failure, PomodoroSession>> call(StartPomodoroParams params) {
    final session = PomodoroSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      taskId: params.taskId,
      userId: params.userId,
      startedAt: DateTime.now(),
      status: PomodoroStatus.running,
      currentPhase: PomodoroPhase.focus,
      remainingTime: const Duration(minutes: 25),
    );

    return _repository.startSession(session);
  }
}
