// lib/data/models/task_model.dart
import 'package:hive/hive.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as domain;

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String projectId;

  @HiveField(4)
  String assigneeId;

  @HiveField(5)
  int storyPoints;

  @HiveField(6)
  String priority;

  @HiveField(7)
  String status;

  @HiveField(8)
  String? sprintId;

  @HiveField(9)
  String? dueDate;

  @HiveField(10)
  String createdAt;

  @HiveField(11)
  String? completedAt;

  @HiveField(12)
  List<String> tags;

  @HiveField(13)
  String? technicalDebtNote;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.projectId,
    required this.assigneeId,
    required this.storyPoints,
    required this.priority,
    required this.status,
    this.sprintId,
    this.dueDate,
    required this.createdAt,
    this.completedAt,
    required this.tags,
    this.technicalDebtNote,
  });

  factory TaskModel.fromDomain(domain.Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      projectId: task.projectId,
      assigneeId: task.assigneeId,
      storyPoints: task.storyPoints,
      priority: task.priority.name,
      status: task.status.name,
      sprintId: task.sprintId,
      dueDate: task.dueDate?.toIso8601String(),
      createdAt: task.createdAt.toIso8601String(),
      completedAt: task.completedAt?.toIso8601String(),
      tags: task.tags,
      technicalDebtNote: task.technicalDebtNote,
    );
  }

  domain.Task toDomain() {
    return domain.Task(
      id: id,
      title: title,
      description: description,
      projectId: projectId,
      assigneeId: assigneeId,
      storyPoints: storyPoints,
      priority: _parsePriority(priority),
      status: _parseStatus(status),
      sprintId: sprintId,
      dueDate: dueDate != null ? DateTime.parse(dueDate!) : null,
      createdAt: DateTime.parse(createdAt),
      completedAt: completedAt != null ? DateTime.parse(completedAt!) : null,
      tags: tags,
      technicalDebtNote: technicalDebtNote,
    );
  }

  domain.TaskPriority _parsePriority(String value) {
    switch (value) {
      case 'low':
        return domain.TaskPriority.low;
      case 'medium':
        return domain.TaskPriority.medium;
      case 'high':
        return domain.TaskPriority.high;
      case 'critical':
        return domain.TaskPriority.critical;
      default:
        return domain.TaskPriority.medium;
    }
  }

  domain.TaskStatus _parseStatus(String value) {
    switch (value) {
      case 'todo':
        return domain.TaskStatus.todo;
      case 'inProgress':
        return domain.TaskStatus.inProgress;
      case 'review':
        return domain.TaskStatus.review;
      case 'done':
        return domain.TaskStatus.done;
      default:
        return domain.TaskStatus.todo;
    }
  }
}
