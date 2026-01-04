import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';

class GetPomodoroSessionsParams {
  final String userId;

  const GetPomodoroSessionsParams({required this.userId});
}

class GetPomodoroSessionsUseCase
    implements UseCase<List<PomodoroSession>, GetPomodoroSessionsParams> {
  final PomodoroRepository _repository;

  GetPomodoroSessionsUseCase(this._repository);

  @override
  Future<Either<Failure, List<PomodoroSession>>> call(
      GetPomodoroSessionsParams params) {
    return _repository.getUserSessions(params.userId);
  }
}
