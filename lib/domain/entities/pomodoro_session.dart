// lib/domain/entities/pomodoro_session.dart
import 'package:equatable/equatable.dart';

enum PomodoroPhase { focus, shortBreak, longBreak }

enum PomodoroStatus { idle, running, paused, completed }

class PomodoroSession extends Equatable {
  final String id;
  final String taskId;
  final String userId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int completedFocusSessions;
  final PomodoroStatus status;
  final PomodoroPhase currentPhase;
  final Duration remainingTime;
  final int totalFocusMinutes;
  final int totalBreakMinutes;

  const PomodoroSession({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.startedAt,
    this.completedAt,
    this.completedFocusSessions = 0,
    this.status = PomodoroStatus.idle,
    this.currentPhase = PomodoroPhase.focus,
    this.remainingTime = const Duration(minutes: 25),
    this.totalFocusMinutes = 0,
    this.totalBreakMinutes = 0,
  });

  static const int focusDurationMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
  static const int sessionsBeforeLongBreak = 4;

  Duration get focusDuration => const Duration(minutes: focusDurationMinutes);
  Duration get shortBreakDuration => const Duration(minutes: shortBreakMinutes);
  Duration get longBreakDuration => const Duration(minutes: longBreakMinutes);

  bool get needsLongBreak =>
      completedFocusSessions % sessionsBeforeLongBreak == 0 &&
      completedFocusSessions > 0;

  PomodoroSession copyWith({
    String? id,
    String? taskId,
    String? userId,
    DateTime? startedAt,
    DateTime? completedAt,
    int? completedFocusSessions,
    PomodoroStatus? status,
    PomodoroPhase? currentPhase,
    Duration? remainingTime,
    int? totalFocusMinutes,
    int? totalBreakMinutes,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      completedFocusSessions:
          completedFocusSessions ?? this.completedFocusSessions,
      status: status ?? this.status,
      currentPhase: currentPhase ?? this.currentPhase,
      remainingTime: remainingTime ?? this.remainingTime,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      totalBreakMinutes: totalBreakMinutes ?? this.totalBreakMinutes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        taskId,
        userId,
        startedAt,
        completedAt,
        completedFocusSessions,
        status,
        currentPhase,
        remainingTime,
        totalFocusMinutes,
        totalBreakMinutes,
      ];
}
