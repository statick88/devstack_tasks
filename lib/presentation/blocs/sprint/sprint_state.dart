import 'package:equatable/equatable.dart';

import 'package:devstack_tasks/domain/entities/sprint_entity.dart';

class SprintState extends Equatable {
  final bool isLoading;
  final List<Sprint> sprints;
  final String? error;
  final String? successMessage;

  const SprintState({
    this.isLoading = false,
    this.sprints = const [],
    this.error,
    this.successMessage,
  });

  SprintState copyWith({
    bool? isLoading,
    List<Sprint>? sprints,
    String? error,
    String? successMessage,
  }) {
    return SprintState(
      isLoading: isLoading ?? this.isLoading,
      sprints: sprints ?? this.sprints,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, sprints, error, successMessage];
}
