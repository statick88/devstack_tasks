// lib/presentation/blocs/pomodoro/pomodoro_state.dart
import 'package:equatable/equatable.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';

class PomodoroState extends Equatable {
  final PomodoroSession? activeSession;
  final List<PomodoroSession> todaySessions;
  final List<PomodoroSession> weekSessions;
  final int dailyGoalMinutes;
  final int todayFocusMinutes;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const PomodoroState({
    this.activeSession,
    this.todaySessions = const [],
    this.weekSessions = const [],
    this.dailyGoalMinutes = 120,
    this.todayFocusMinutes = 0,
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  int get completedSessionsToday =>
      todaySessions.where((s) => s.status == PomodoroStatus.completed).length;

  int get remainingGoalMinutes =>
      (dailyGoalMinutes - todayFocusMinutes).clamp(0, dailyGoalMinutes);

  double get dailyProgress => dailyGoalMinutes > 0
      ? (todayFocusMinutes / dailyGoalMinutes).clamp(0.0, 1.0)
      : 0.0;

  bool get goalReached => todayFocusMinutes >= dailyGoalMinutes;

  Duration get totalSessionDuration {
    return todaySessions.fold(
      Duration.zero,
      (sum, session) => sum + Duration(minutes: session.totalFocusMinutes),
    );
  }

  PomodoroState copyWith({
    PomodoroSession? activeSession,
    List<PomodoroSession>? todaySessions,
    List<PomodoroSession>? weekSessions,
    int? dailyGoalMinutes,
    int? todayFocusMinutes,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return PomodoroState(
      activeSession: activeSession ?? this.activeSession,
      todaySessions: todaySessions ?? this.todaySessions,
      weekSessions: weekSessions ?? this.weekSessions,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      todayFocusMinutes: todayFocusMinutes ?? this.todayFocusMinutes,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
        activeSession,
        todaySessions,
        weekSessions,
        dailyGoalMinutes,
        todayFocusMinutes,
        isLoading,
        error,
        successMessage,
      ];
}
