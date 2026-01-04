import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devstack_tasks/domain/repositories/sprint_repository.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/presentation/blocs/sprint/sprint_event.dart';
import 'package:devstack_tasks/presentation/blocs/sprint/sprint_state.dart';

class SprintBloc extends Bloc<SprintEvent, SprintState> {
  final SprintRepository _repository;

  SprintBloc(this._repository) : super(const SprintState()) {
    on<SprintLoad>(_onLoad);
    on<SprintCreate>(_onCreate);
    on<SprintUpdate>(_onUpdate);
    on<SprintDelete>(_onDelete);
    on<SprintComplete>(_onComplete);
  }

  Future<void> _onLoad(SprintLoad event, Emitter<SprintState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.getSprints(event.projectId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
        ),
      ),
      (sprints) => emit(
        state.copyWith(
          isLoading: false,
          sprints: sprints,
        ),
      ),
    );
  }

  Future<void> _onCreate(SprintCreate event, Emitter<SprintState> emit) async {
    emit(state.copyWith(isLoading: true, error: null, successMessage: null));

    final result = await _repository.createSprint(event.sprint);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
        ),
      ),
      (sprint) => emit(
        state.copyWith(
          isLoading: false,
          successMessage: 'Sprint created successfully',
          sprints: [...state.sprints, sprint],
        ),
      ),
    );
  }

  Future<void> _onUpdate(SprintUpdate event, Emitter<SprintState> emit) async {
    emit(state.copyWith(isLoading: true, error: null, successMessage: null));

    final result = await _repository.updateSprint(event.sprint);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
        ),
      ),
      (updatedSprint) {
        final updatedSprints = state.sprints.map((s) {
          return s.id == updatedSprint.id ? updatedSprint : s;
        }).toList();

        emit(
          state.copyWith(
            isLoading: false,
            successMessage: 'Sprint updated successfully',
            sprints: updatedSprints,
          ),
        );
      },
    );
  }

  Future<void> _onDelete(SprintDelete event, Emitter<SprintState> emit) async {
    emit(state.copyWith(isLoading: true, error: null, successMessage: null));

    final result = await _repository.deleteSprint(event.sprintId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
        ),
      ),
      (_) {
        final updatedSprints =
            state.sprints.where((s) => s.id != event.sprintId).toList();

        emit(
          state.copyWith(
            isLoading: false,
            successMessage: 'Sprint deleted successfully',
            sprints: updatedSprints,
          ),
        );
      },
    );
  }

  Future<void> _onComplete(
      SprintComplete event, Emitter<SprintState> emit) async {
    emit(state.copyWith(isLoading: true, error: null, successMessage: null));

    final result =
        await _repository.completeSprint(event.sprintId, event.completedPoints);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            isLoading: false,
            successMessage: 'Sprint completed successfully',
          ),
        );
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case ServerFailure():
        return 'Server error. Please try again.';
      case NetworkFailure():
        return 'No internet connection.';
      case NotFoundFailure():
        return 'Resource not found.';
      case ValidationFailure():
        return 'Invalid data.';
      case DatabaseFailure():
        return 'Database error. Please try again.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
