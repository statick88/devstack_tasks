// lib/domain/entities/project.dart
import 'package:equatable/equatable.dart';

class Project extends Equatable {
  final String id;
  final String name;
  final String description;
  final String ownerId;
  final List<String> members;
  final int sprintDurationDays;
  final List<int> velocityHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    this.members = const [],
    this.sprintDurationDays = 14,
    this.velocityHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  int get averageVelocity {
    if (velocityHistory.isEmpty) return 0;
    return (velocityHistory.reduce((a, b) => a + b) / velocityHistory.length)
        .round();
  }

  Project copyWith({
    String? id,
    String? name,
    String? description,
    String? ownerId,
    List<String>? members,
    int? sprintDurationDays,
    List<int>? velocityHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      members: members ?? this.members,
      sprintDurationDays: sprintDurationDays ?? this.sprintDurationDays,
      velocityHistory: velocityHistory ?? this.velocityHistory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        ownerId,
        members,
        sprintDurationDays,
        velocityHistory,
        createdAt,
        updatedAt,
      ];
}
