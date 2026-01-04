// lib/domain/usecases/gamification/award_points.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/usecases/usecase.dart';
import 'package:devstack_tasks/domain/entities/user_points.dart';
import 'package:devstack_tasks/domain/repositories/user_points_repository.dart';

enum PointAction {
  sprintCompleted,
  codeReviewGiven,
  techDebtResolved,
  dailyLogin,
}

class AwardPointsParams {
  final String userId;
  final PointAction action;
  final Map<String, dynamic> metadata;

  const AwardPointsParams({
    required this.userId,
    required this.action,
    this.metadata = const {},
  });
}

class AwardPointsUseCase implements UseCase<UserPoints, AwardPointsParams> {
  final UserPointsRepository _repository;

  AwardPointsUseCase(this._repository);

  @override
  Future<Either<Failure, UserPoints>> call(AwardPointsParams params) {
    final points = _calculatePoints(params.action, params.metadata);
    return _repository.addPoints(
        params.userId, points, _getCategory(params.action));
  }

  int _calculatePoints(PointAction action, Map<String, dynamic> metadata) {
    switch (action) {
      case PointAction.sprintCompleted:
        final storyPoints = metadata['storyPoints'] as int? ?? 0;
        final bonus = metadata['completionBonus'] == true ? 100 : 0;
        return (storyPoints * 10) + bonus;

      case PointAction.codeReviewGiven:
        return 15;

      case PointAction.techDebtResolved:
        final isCritical = metadata['isCritical'] as bool? ?? false;
        return isCritical ? 50 : 25;

      case PointAction.dailyLogin:
        return 5;
    }
  }

  String _getCategory(PointAction action) {
    switch (action) {
      case PointAction.sprintCompleted:
        return 'sprint';
      case PointAction.codeReviewGiven:
        return 'codeReview';
      case PointAction.techDebtResolved:
        return 'techDebt';
      case PointAction.dailyLogin:
        return 'login';
    }
  }
}
