// lib/domain/entities/user_points.dart
import 'package:equatable/equatable.dart';

class UserPoints extends Equatable {
  final String userId;
  final int totalPoints;
  final int currentLevel;
  final int sprintPoints;
  final int codeReviewPoints;
  final int techDebtReductionPoints;
  final int streakDays;
  final List<Achievement> achievements;

  static const int pointsPerLevel = 100;

  const UserPoints({
    required this.userId,
    this.totalPoints = 0,
    this.currentLevel = 1,
    this.sprintPoints = 0,
    this.codeReviewPoints = 0,
    this.techDebtReductionPoints = 0,
    this.streakDays = 0,
    this.achievements = const [],
  });

  int get pointsToNextLevel => pointsPerLevel - (totalPoints % pointsPerLevel);

  double get levelProgress => (totalPoints % pointsPerLevel) / pointsPerLevel;

  UserPoints copyWith({
    String? userId,
    int? totalPoints,
    int? currentLevel,
    int? sprintPoints,
    int? codeReviewPoints,
    int? techDebtReductionPoints,
    int? streakDays,
    List<Achievement>? achievements,
  }) =>
      UserPoints(
        userId: userId ?? this.userId,
        totalPoints: totalPoints ?? this.totalPoints,
        currentLevel: currentLevel ?? this.currentLevel,
        sprintPoints: sprintPoints ?? this.sprintPoints,
        codeReviewPoints: codeReviewPoints ?? this.codeReviewPoints,
        techDebtReductionPoints:
            techDebtReductionPoints ?? this.techDebtReductionPoints,
        streakDays: streakDays ?? this.streakDays,
        achievements: achievements ?? this.achievements,
      );

  @override
  List<Object?> get props => [
        userId,
        totalPoints,
        currentLevel,
        sprintPoints,
        codeReviewPoints,
        techDebtReductionPoints,
        streakDays,
        achievements,
      ];
}

class Achievement extends Equatable {
  final String id;
  final String name;
  final String description;
  final int pointsAwarded;
  final DateTime earnedAt;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.pointsAwarded,
    required this.earnedAt,
  });

  @override
  List<Object?> get props => [id, name, description, pointsAwarded, earnedAt];
}
