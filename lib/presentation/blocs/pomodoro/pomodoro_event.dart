// lib/presentation/blocs/pomodoro/pomodoro_event.dart
import 'package:equatable/equatable.dart';

abstract class PomodoroEvent extends Equatable {
  const PomodoroEvent();

  @override
  List<Object?> get props => [];
}

class PomodoroInitialize extends PomodoroEvent {
  final String taskId;
  final String userId;
  const PomodoroInitialize({required this.taskId, required this.userId});

  @override
  List<Object?> get props => [taskId, userId];
}

class PomodoroStart extends PomodoroEvent {
  const PomodoroStart();

  @override
  List<Object?> get props => [];
}

class PomodoroPause extends PomodoroEvent {
  const PomodoroPause();

  @override
  List<Object?> get props => [];
}

class PomodoroResume extends PomodoroEvent {
  const PomodoroResume();

  @override
  List<Object?> get props => [];
}

class PomodoroStop extends PomodoroEvent {
  const PomodoroStop();

  @override
  List<Object?> get props => [];
}

class PomodoroSkipBreak extends PomodoroEvent {
  const PomodoroSkipBreak();

  @override
  List<Object?> get props => [];
}

class PomodoroSwitchBreak extends PomodoroEvent {
  final bool toLongBreak;
  const PomodoroSwitchBreak({required this.toLongBreak});

  @override
  List<Object?> get props => [toLongBreak];
}

class PomodoroTick extends PomodoroEvent {
  final Duration elapsed;
  const PomodoroTick({required this.elapsed});

  @override
  List<Object?> get props => [elapsed];
}

class PomodoroSessionCompleted extends PomodoroEvent {
  final String sessionId;
  const PomodoroSessionCompleted(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class PomodoroLoadHistory extends PomodoroEvent {
  final String userId;
  const PomodoroLoadHistory(this.userId);

  @override
  List<Object?> get props => [userId];
}

class PomodoroUpdateGoal extends PomodoroEvent {
  final int dailyGoalMinutes;
  const PomodoroUpdateGoal(this.dailyGoalMinutes);

  @override
  List<Object?> get props => [dailyGoalMinutes];
}
