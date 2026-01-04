// lib/presentation/blocs/project/project_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devstack_tasks/domain/repositories/project_repository.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_event.dart';
import 'package:devstack_tasks/presentation/blocs/project/project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  final ProjectRepository _repository;

  ProjectBloc(this._repository) : super(const ProjectState()) {
    on<ProjectLoad>(_onLoad);
    on<ProjectCreate>(_onCreate);
    on<ProjectUpdate>(_onUpdate);
    on<ProjectDelete>(_onDelete);
    on<ProjectAddMember>(_onAddMember);
    on<ProjectRemoveMember>(_onRemoveMember);
    on<ProjectSelect>(_onSelect);
  }

  Future<void> _onLoad(ProjectLoad event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.getProjects(event.userId);

    result.fold(
      (failure) => emit(state.copyWith(
          isLoading: false, error: _mapFailureToMessage(failure))),
      (projects) => emit(state.copyWith(isLoading: false, projects: projects)),
    );

    _listenToProjectChanges(event.userId);
  }

  void _listenToProjectChanges(String userId) {
    _repository.watchProjects(userId).listen((result) {
      result.fold(
        (failure) {},
        (projects) => add(ProjectLoad(userId: userId)),
      );
    });
  }

  Future<void> _onCreate(
      ProjectCreate event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.createProject(event.project);

    result.fold(
      (failure) => emit(state.copyWith(
          isSaving: false, error: _mapFailureToMessage(failure))),
      (project) => emit(state.copyWith(
        isSaving: false,
        successMessage: 'Project created successfully',
        projects: [...state.projects, project],
      )),
    );
  }

  Future<void> _onUpdate(
      ProjectUpdate event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.updateProject(event.project);

    result.fold(
      (failure) => emit(state.copyWith(
          isSaving: false, error: _mapFailureToMessage(failure))),
      (project) {
        final updatedProjects = state.projects
            .map((p) => p.id == project.id ? project : p)
            .toList();
        emit(state.copyWith(
          isSaving: false,
          successMessage: 'Project updated successfully',
          projects: updatedProjects,
        ));
      },
    );
  }

  Future<void> _onDelete(
      ProjectDelete event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.deleteProject(event.projectId);

    result.fold(
      (failure) => emit(state.copyWith(
          isSaving: false, error: _mapFailureToMessage(failure))),
      (_) {
        final updatedProjects =
            state.projects.where((p) => p.id != event.projectId).toList();
        emit(state.copyWith(
          isSaving: false,
          successMessage: 'Project deleted successfully',
          projects: updatedProjects,
          selectedProject: state.selectedProject?.id == event.projectId
              ? null
              : state.selectedProject,
        ));
      },
    );
  }

  Future<void> _onAddMember(
      ProjectAddMember event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.addMember(event.projectId, event.userId);

    result.fold(
      (failure) => emit(state.copyWith(
          isSaving: false, error: _mapFailureToMessage(failure))),
      (project) {
        final updatedProjects = state.projects
            .map((p) => p.id == project.id ? project : p)
            .toList();
        emit(state.copyWith(
          isSaving: false,
          successMessage: 'Member added successfully',
          projects: updatedProjects,
          selectedProject: state.selectedProject?.id == project.id
              ? project
              : state.selectedProject,
        ));
      },
    );
  }

  Future<void> _onRemoveMember(
      ProjectRemoveMember event, Emitter<ProjectState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result =
        await _repository.removeMember(event.projectId, event.userId);

    result.fold(
      (failure) => emit(state.copyWith(
          isSaving: false, error: _mapFailureToMessage(failure))),
      (project) {
        final updatedProjects = state.projects
            .map((p) => p.id == project.id ? project : p)
            .toList();
        emit(state.copyWith(
          isSaving: false,
          successMessage: 'Member removed successfully',
          projects: updatedProjects,
          selectedProject: state.selectedProject?.id == project.id
              ? project
              : state.selectedProject,
        ));
      },
    );
  }

  void _onSelect(ProjectSelect event, Emitter<ProjectState> emit) {
    emit(state.copyWith(selectedProject: event.project));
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
