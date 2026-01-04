// lib/domain/entities/sprint.dart
import 'package:equatable/equatable.dart';

enum SprintStatus { planning, active, completed }

class Sprint extends Equatable {
  final String id;
  final String projectId;
  final String name;
  final String? goal;
  final DateTime startDate;
  final DateTime endDate;
  final int capacityPoints;
  final SprintStatus status;
  final List<String> tasks;
  final List<String> completedTaskIds;

  const Sprint({
    required this.id,
    required this.projectId,
    required this.name,
    this.goal,
    required this.startDate,
    required this.endDate,
    required this.capacityPoints,
    this.status = SprintStatus.planning,
    this.tasks = const [],
    this.completedTaskIds = const [],
  });

  int get durationDays => endDate.difference(startDate).inDays;

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) &&
        now.isBefore(endDate) &&
        status == SprintStatus.active;
  }

  bool get isCompleted => status == SprintStatus.completed;

  double get completionPercentage {
    if (tasks.isEmpty) return 0.0;
    return (completedTaskIds.length / tasks.length) * 100;
  }

  Sprint copyWith({
    String? id,
    String? projectId,
    String? name,
    String? goal,
    DateTime? startDate,
    DateTime? endDate,
    int? capacityPoints,
    SprintStatus? status,
    List<String>? tasks,
    List<String>? completedTaskIds,
  }) =>
      Sprint(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        name: name ?? this.name,
        goal: goal ?? this.goal,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        capacityPoints: capacityPoints ?? this.capacityPoints,
        status: status ?? this.status,
        tasks: tasks ?? this.tasks,
        completedTaskIds: completedTaskIds ?? this.completedTaskIds,
      );

  @override
  List<Object?> get props => [
        id,
        projectId,
        name,
        goal,
        startDate,
        endDate,
        capacityPoints,
        status,
        tasks,
        completedTaskIds,
      ];
}
