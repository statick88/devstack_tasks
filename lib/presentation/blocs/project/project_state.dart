// lib/presentation/blocs/project/project_state.dart
import 'package:equatable/equatable.dart';

import 'package:devstack_tasks/domain/entities/project.dart';

class ProjectState extends Equatable {
  final List<Project> projects;
  final Project? selectedProject;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? successMessage;

  const ProjectState({
    this.projects = const [],
    this.selectedProject,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.successMessage,
  });

  ProjectState copyWith({
    List<Project>? projects,
    Project? selectedProject,
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? successMessage,
  }) {
    return ProjectState(
      projects: projects ?? this.projects,
      selectedProject: selectedProject ?? this.selectedProject,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        projects,
        selectedProject,
        isLoading,
        isSaving,
        error,
        successMessage,
      ];
}
