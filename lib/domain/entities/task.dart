// lib/domain/entities/task.dart
import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

enum TaskStatus { todo, inProgress, review, done }

enum TaskPriority { low, medium, high, critical }

extension TaskStatusIcon on TaskStatus {
  IconData get icon {
    switch (this) {
      case TaskStatus.todo:
        return Icons.check_box_outline_blank;
      case TaskStatus.inProgress:
        return Icons.sync;
      case TaskStatus.review:
        return Icons.visibility;
      case TaskStatus.done:
        return Icons.check_circle;
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.todo:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.review:
        return Colors.yellow.shade700;
      case TaskStatus.done:
        return Colors.green;
    }
  }
}

extension TaskPriorityColor on TaskPriority {
  Color get color {
    switch (this) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.critical:
        return Colors.purple;
    }
  }
}

class Task extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String projectId;
  final String assigneeId;
  final int storyPoints;
  final TaskPriority priority;
  final TaskStatus status;
  final String? sprintId;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<String> tags;
  final String? technicalDebtNote;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.projectId,
    required this.assigneeId,
    this.storyPoints = 0,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.sprintId,
    this.dueDate,
    required this.createdAt,
    this.completedAt,
    this.tags = const [],
    this.technicalDebtNote,
  });

  bool get isTechnicalDebt => technicalDebtNote != null;

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? projectId,
    String? assigneeId,
    int? storyPoints,
    TaskPriority? priority,
    TaskStatus? status,
    String? sprintId,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? completedAt,
    List<String>? tags,
    String? technicalDebtNote,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        projectId: projectId ?? this.projectId,
        assigneeId: assigneeId ?? this.assigneeId,
        storyPoints: storyPoints ?? this.storyPoints,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        sprintId: sprintId ?? this.sprintId,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt ?? this.createdAt,
        completedAt: completedAt ?? this.completedAt,
        tags: tags ?? this.tags,
        technicalDebtNote: technicalDebtNote ?? this.technicalDebtNote,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        projectId,
        assigneeId,
        storyPoints,
        priority,
        status,
        sprintId,
        dueDate,
        createdAt,
        completedAt,
        tags,
        technicalDebtNote,
      ];
}
