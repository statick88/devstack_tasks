import 'package:flutter_test/flutter_test.dart';

import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';

void main() {
  group('PomodoroSession Entity', () {
    test('should create session with default values', () {
      final session = PomodoroSession(
        id: 'test-id',
        taskId: 'task-123',
        userId: 'user-456',
        startedAt: DateTime.now(),
      );

      expect(session.status, PomodoroStatus.idle);
      expect(session.currentPhase, PomodoroPhase.focus);
      expect(session.remainingTime.inMinutes, equals(25));
      expect(session.completedFocusSessions, equals(0));
    });

    test('should return correct focus duration', () {
      expect(PomodoroSession.focusDurationMinutes, equals(25));
      expect(PomodoroSession.shortBreakMinutes, equals(5));
      expect(PomodoroSession.longBreakMinutes, equals(15));
      expect(PomodoroSession.sessionsBeforeLongBreak, equals(4));
    });

    test('should identify needsLongBreak correctly', () {
      final sessionWith4Sessions = PomodoroSession(
        id: 'test-id',
        taskId: 'task-123',
        userId: 'user-456',
        startedAt: DateTime.now(),
        completedFocusSessions: 4,
      );

      expect(sessionWith4Sessions.needsLongBreak, isTrue);

      final sessionWith3Sessions = PomodoroSession(
        id: 'test-id',
        taskId: 'task-123',
        userId: 'user-456',
        startedAt: DateTime.now(),
        completedFocusSessions: 3,
      );

      expect(sessionWith3Sessions.needsLongBreak, isFalse);
    });
  });
}
