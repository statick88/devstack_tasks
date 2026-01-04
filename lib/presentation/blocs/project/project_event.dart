// lib/presentation/blocs/project/project_event.dart
import 'package:equatable/equatable.dart';

import 'package:devstack_tasks/domain/entities/project.dart';

abstract class ProjectEvent extends Equatable {
  const ProjectEvent();

  @override
  List<Object?> get props => [];
}

class ProjectLoad extends ProjectEvent {
  final String userId;

  const ProjectLoad({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class ProjectCreate extends ProjectEvent {
  final Project project;

  const ProjectCreate({required this.project});

  @override
  List<Object?> get props => [project];
}

class ProjectUpdate extends ProjectEvent {
  final Project project;

  const ProjectUpdate({required this.project});

  @override
  List<Object?> get props => [project];
}

class ProjectDelete extends ProjectEvent {
  final String projectId;

  const ProjectDelete({required this.projectId});

  @override
  List<Object?> get props => [projectId];
}

class ProjectAddMember extends ProjectEvent {
  final String projectId;
  final String userId;

  const ProjectAddMember({required this.projectId, required this.userId});

  @override
  List<Object?> get props => [projectId, userId];
}

class ProjectRemoveMember extends ProjectEvent {
  final String projectId;
  final String userId;

  const ProjectRemoveMember({required this.projectId, required this.userId});

  @override
  List<Object?> get props => [projectId, userId];
}

class ProjectSelect extends ProjectEvent {
  final Project? project;

  const ProjectSelect({this.project});

  @override
  List<Object?> get props => [project];
}
