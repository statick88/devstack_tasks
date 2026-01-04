// lib/presentation/blocs/pomodoro/pomodoro_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_event.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_state.dart';

class PomodoroBloc extends Bloc<PomodoroEvent, PomodoroState> {
  final PomodoroRepository _repository;
  final uuid = const Uuid();
  StreamSubscription<PomodoroSession?>? _sessionSubscription;

  PomodoroBloc(this._repository) : super(const PomodoroState()) {
    on<PomodoroInitialize>(_onInitialize);
    on<PomodoroStart>(_onStart);
    on<PomodoroPause>(_onPause);
    on<PomodoroResume>(_onResume);
    on<PomodoroStop>(_onStop);
    on<PomodoroSkipBreak>(_onSkipBreak);
    on<PomodoroSwitchBreak>(_onSwitchBreak);
    on<PomodoroTick>(_onTick);
    on<PomodoroSessionCompleted>(_onSessionCompleted);
    on<PomodoroLoadHistory>(_onLoadHistory);
    on<PomodoroUpdateGoal>(_onUpdateGoal);
  }

  @override
  Future<void> close() {
    _sessionSubscription?.cancel();
    return super.close();
  }

  Future<void> _onInitialize(
    PomodoroInitialize event,
    Emitter<PomodoroState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    add(PomodoroLoadHistory(event.userId));
  }

  Future<void> _onStart(
    PomodoroStart event,
    Emitter<PomodoroState> emit,
  ) async {
    if (state.activeSession != null &&
        state.activeSession!.status == PomodoroStatus.running) {
      emit(state.copyWith(error: 'A session is already running'));
      return;
    }

    final session = PomodoroSession(
      id: uuid.v4(),
      taskId: '',
      userId: 'current_user',
      startedAt: DateTime.now(),
      status: PomodoroStatus.running,
      currentPhase: PomodoroPhase.focus,
      remainingTime: const Duration(minutes: 25),
      completedFocusSessions: 0,
    );

    emit(state.copyWith(
      activeSession: session,
      isLoading: true,
      error: null,
      successMessage: null,
    ));

    try {
      final result = await _repository.startSession(session);
      result.fold(
        (failure) => emit(
          state.copyWith(
            isLoading: false,
            activeSession: null,
            error: _mapFailureToMessage(failure),
          ),
        ),
        (savedSession) => emit(
          state.copyWith(
            isLoading: false,
            activeSession: savedSession,
            successMessage: 'Focus session started! 25 minutes',
          ),
        ),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        activeSession: null,
        error: 'Failed to start session: $e',
      ));
    }
  }

  Future<void> _onPause(
    PomodoroPause event,
    Emitter<PomodoroState> emit,
  ) async {
    final session = state.activeSession;
    if (session == null || session.status != PomodoroStatus.running) {
      return;
    }

    final pausedSession = session.copyWith(
      status: PomodoroStatus.paused,
    );

    emit(state.copyWith(activeSession: pausedSession));

    try {
      final result = await _repository.updateSession(pausedSession);
      result.fold(
        (failure) => emit(state.copyWith(
          error: _mapFailureToMessage(failure),
          activeSession: session,
        )),
        (updatedSession) => emit(state.copyWith(
          activeSession: updatedSession,
          successMessage: 'Session paused',
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        activeSession: session,
        error: 'Failed to pause session',
      ));
    }
  }

  Future<void> _onResume(
    PomodoroResume event,
    Emitter<PomodoroState> emit,
  ) async {
    final session = state.activeSession;
    if (session == null || session.status != PomodoroStatus.paused) {
      return;
    }

    final resumedSession = session.copyWith(
      status: PomodoroStatus.running,
    );

    emit(state.copyWith(activeSession: resumedSession));

    try {
      final result = await _repository.updateSession(resumedSession);
      result.fold(
        (failure) => emit(state.copyWith(
          error: _mapFailureToMessage(failure),
          activeSession: session,
        )),
        (updatedSession) => emit(state.copyWith(
          activeSession: updatedSession,
          successMessage: 'Session resumed',
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        activeSession: session,
        error: 'Failed to resume session',
      ));
    }
  }

  Future<void> _onStop(PomodoroStop event, Emitter<PomodoroState> emit) async {
    final session = state.activeSession;
    if (session == null) return;

    final previousSession = session;
    emit(state.copyWith(
      activeSession: null,
      isLoading: true,
      error: null,
      successMessage: null,
    ));

    try {
      if (session.status == PomodoroStatus.running ||
          session.status == PomodoroStatus.paused) {
        await _repository.cancelSession(session.id);
      }
      emit(state.copyWith(
        isLoading: false,
        successMessage: 'Session stopped',
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        activeSession: previousSession,
        error: 'Failed to stop session',
      ));
    }
  }

  Future<void> _onSkipBreak(
    PomodoroSkipBreak event,
    Emitter<PomodoroState> emit,
  ) async {
    final session = state.activeSession;
    if (session == null || session.currentPhase == PomodoroPhase.focus) {
      return;
    }

    final nextSession = session.copyWith(
      status: PomodoroStatus.running,
      currentPhase: PomodoroPhase.focus,
      remainingTime: const Duration(minutes: 25),
    );

    emit(state.copyWith(activeSession: nextSession));

    try {
      final result = await _repository.updateSession(nextSession);
      result.fold(
        (failure) => emit(state.copyWith(
          error: _mapFailureToMessage(failure),
          activeSession: session,
        )),
        (updated) => emit(state.copyWith(
          activeSession: updated,
          successMessage: 'Skipped break. Ready for focus!',
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        activeSession: session,
        error: 'Failed to skip break',
      ));
    }
  }

  Future<void> _onSwitchBreak(
    PomodoroSwitchBreak event,
    Emitter<PomodoroState> emit,
  ) async {
    final session = state.activeSession;
    if (session == null || session.currentPhase == PomodoroPhase.focus) {
      return;
    }

    final newPhase =
        event.toLongBreak ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak;

    final newDuration = event.toLongBreak
        ? const Duration(minutes: 15)
        : const Duration(minutes: 5);

    final updatedSession = session.copyWith(
      currentPhase: newPhase,
      remainingTime: newDuration,
    );

    emit(state.copyWith(activeSession: updatedSession));

    try {
      final result = await _repository.updateSession(updatedSession);
      result.fold(
        (failure) => emit(state.copyWith(
          error: _mapFailureToMessage(failure),
          activeSession: session,
        )),
        (updated) => emit(state.copyWith(
          activeSession: updated,
          successMessage: event.toLongBreak
              ? 'Switched to long break (15 min)'
              : 'Switched to short break (5 min)',
        )),
      );
    } catch (e) {
      emit(state.copyWith(
        activeSession: session,
        error: 'Failed to switch break type',
      ));
    }
  }

  void _onTick(PomodoroTick event, Emitter<PomodoroState> emit) {
    final session = state.activeSession;
    if (session == null || session.status != PomodoroStatus.running) return;

    final newRemainingTime = session.remainingTime - event.elapsed;

    if (newRemainingTime <= Duration.zero) {
      add(PomodoroSessionCompleted(session.id));
      return;
    }

    final updatedSession = session.copyWith(
      remainingTime: newRemainingTime,
    );

    emit(state.copyWith(activeSession: updatedSession));
  }

  Future<void> _onSessionCompleted(
    PomodoroSessionCompleted event,
    Emitter<PomodoroState> emit,
  ) async {
    final session = state.activeSession;
    if (session == null || session.id != event.sessionId) return;

    final isBreak = session.currentPhase != PomodoroPhase.focus;
    final previousSessionsCompleted = session.completedFocusSessions;

    if (isBreak) {
      final focusSession = session.copyWith(
        status: PomodoroStatus.running,
        currentPhase: PomodoroPhase.focus,
        remainingTime: const Duration(minutes: 25),
      );

      emit(state.copyWith(
        activeSession: focusSession,
        successMessage: 'Break over! Ready for another focus session?',
      ));

      try {
        await _repository.updateSession(focusSession);
      } catch (e) {
        emit(state.copyWith(error: 'Failed to start focus session'));
      }
      return;
    }

    final newCompletedSessions = previousSessionsCompleted + 1;
    final isLongBreakNeeded =
        newCompletedSessions % PomodoroSession.sessionsBeforeLongBreak == 0;

    final newTotalFocusMinutes =
        session.totalFocusMinutes + PomodoroSession.focusDurationMinutes;

    await _repository.completeSession(session.id);

    if (isLongBreakNeeded) {
      final longBreakSession = PomodoroSession(
        id: uuid.v4(),
        taskId: session.taskId,
        userId: session.userId,
        startedAt: DateTime.now(),
        status: PomodoroStatus.running,
        currentPhase: PomodoroPhase.longBreak,
        remainingTime: const Duration(minutes: 15),
        completedFocusSessions: newCompletedSessions,
        totalFocusMinutes: newTotalFocusMinutes,
      );

      emit(state.copyWith(
        activeSession: longBreakSession,
        todayFocusMinutes:
            state.todayFocusMinutes + PomodoroSession.focusDurationMinutes,
        successMessage: 'Great work! 4 sessions completed. Long break (15 min)',
      ));

      try {
        final result = await _repository.startSession(longBreakSession);
        result.fold(
          (failure) => emit(state.copyWith(
            activeSession: null,
            error: _mapFailureToMessage(failure),
          )),
          (savedSession) => emit(state.copyWith(
            activeSession: savedSession,
          )),
        );
      } catch (e) {
        emit(state.copyWith(
          activeSession: null,
          error: 'Failed to start long break',
        ));
      }
    } else {
      final shortBreakSession = PomodoroSession(
        id: uuid.v4(),
        taskId: session.taskId,
        userId: session.userId,
        startedAt: DateTime.now(),
        status: PomodoroStatus.running,
        currentPhase: PomodoroPhase.shortBreak,
        remainingTime: const Duration(minutes: 5),
        completedFocusSessions: newCompletedSessions,
        totalFocusMinutes: newTotalFocusMinutes,
      );

      emit(state.copyWith(
        activeSession: shortBreakSession,
        todayFocusMinutes:
            state.todayFocusMinutes + PomodoroSession.focusDurationMinutes,
        successMessage: 'Session complete! Short break (5 min)',
      ));

      try {
        final result = await _repository.startSession(shortBreakSession);
        result.fold(
          (failure) => emit(state.copyWith(
            activeSession: null,
            error: _mapFailureToMessage(failure),
          )),
          (savedSession) => emit(state.copyWith(
            activeSession: savedSession,
          )),
        );
      } catch (e) {
        emit(state.copyWith(
          activeSession: null,
          error: 'Failed to start short break',
        ));
      }
    }

    if (session.userId.isNotEmpty) {
      add(PomodoroLoadHistory(session.userId));
    }
  }

  Future<void> _onLoadHistory(
    PomodoroLoadHistory event,
    Emitter<PomodoroState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getUserSessions(event.userId);

    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, error: _mapFailureToMessage(failure)),
      ),
      (sessions) {
        final today = DateTime.now();
        final todaySessions = sessions
            .where((s) =>
                s.startedAt.year == today.year &&
                s.startedAt.month == today.month &&
                s.startedAt.day == today.day)
            .toList();

        final totalTodayMinutes = todaySessions.fold(
          0,
          (sum, s) => sum + s.totalFocusMinutes,
        );

        emit(
          state.copyWith(
            isLoading: false,
            todaySessions: todaySessions,
            weekSessions: sessions,
            todayFocusMinutes: totalTodayMinutes,
            error: null,
          ),
        );
      },
    );
  }

  void _onUpdateGoal(
    PomodoroUpdateGoal event,
    Emitter<PomodoroState> emit,
  ) {
    emit(state.copyWith(
      dailyGoalMinutes: event.dailyGoalMinutes,
      successMessage: 'Daily goal updated to ${event.dailyGoalMinutes} min',
    ));
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case ServerFailure():
        return 'Server error. Please try again.';
      case NetworkFailure():
        return 'No internet connection.';
      case DatabaseFailure():
        return 'Database error. Please try again.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
