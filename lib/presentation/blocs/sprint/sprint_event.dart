import 'package:equatable/equatable.dart';

import 'package:devstack_tasks/domain/entities/sprint_entity.dart';

class SprintEvent extends Equatable {
  const SprintEvent();

  @override
  List<Object?> get props => [];
}

class SprintLoad extends SprintEvent {
  final String projectId;

  const SprintLoad({required this.projectId});

  @override
  List<Object?> get props => [projectId];
}

class SprintCreate extends SprintEvent {
  final Sprint sprint;

  const SprintCreate({required this.sprint});

  @override
  List<Object?> get props => [sprint];
}

class SprintUpdate extends SprintEvent {
  final Sprint sprint;

  const SprintUpdate({required this.sprint});

  @override
  List<Object?> get props => [sprint];
}

class SprintDelete extends SprintEvent {
  final String sprintId;

  const SprintDelete({required this.sprintId});

  @override
  List<Object?> get props => [sprintId];
}

class SprintComplete extends SprintEvent {
  final String sprintId;
  final int completedPoints;

  const SprintComplete({
    required this.sprintId,
    required this.completedPoints,
  });

  @override
  List<Object?> get props => [sprintId, completedPoints];
}
