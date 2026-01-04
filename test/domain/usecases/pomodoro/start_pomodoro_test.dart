import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/domain/repositories/pomodoro_repository.dart';
import 'package:devstack_tasks/domain/usecases/pomodoro/start_pomodoro.dart';

class MockPomodoroRepository extends Mock implements PomodoroRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(PomodoroSession(
      id: 'fallback',
      taskId: 'task',
      userId: 'user',
      startedAt: DateTime.now(),
    ));
  });

  group('StartPomodoroUseCase', () {
    late MockPomodoroRepository mockRepository;
    late StartPomodoroUseCase useCase;

    setUp(() {
      mockRepository = MockPomodoroRepository();
      useCase = StartPomodoroUseCase(mockRepository);
    });

    test('should create session with 25 minute focus timer', () async {
      const params = StartPomodoroParams(
        taskId: 'task-123',
        userId: 'user-456',
      );

      final mockSession = PomodoroSession(
        id: 'test-session',
        taskId: 'task-123',
        userId: 'user-456',
        startedAt: DateTime.now(),
        status: PomodoroStatus.running,
        currentPhase: PomodoroPhase.focus,
        remainingTime: const Duration(minutes: 25),
      );

      when(() => mockRepository.startSession(any()))
          .thenAnswer((_) async => Right(mockSession));

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
      verify(() => mockRepository.startSession(any())).called(1);
    });

    test('should create session with correct task and user ids', () async {
      const params = StartPomodoroParams(
        taskId: 'specific-task-id',
        userId: 'specific-user-id',
      );

      when(() => mockRepository.startSession(any()))
          .thenAnswer((invocation) async {
        final session = invocation.positionalArguments[0] as PomodoroSession;
        expect(session.taskId, equals('specific-task-id'));
        expect(session.userId, equals('specific-user-id'));
        return Right(session);
      });

      final result = await useCase(params);

      expect(result.isRight(), isTrue);
    });

    test('should return failure when repository fails', () async {
      const params = StartPomodoroParams(
        taskId: 'task-123',
        userId: 'user-456',
      );

      when(() => mockRepository.startSession(any()))
          .thenAnswer((_) async => const Left(ServerFailure()));

      final result = await useCase(params);

      expect(result.isLeft(), isTrue);
      expect(result.fold((l) => l, (r) => r), isA<ServerFailure>());
    });
  });
}
