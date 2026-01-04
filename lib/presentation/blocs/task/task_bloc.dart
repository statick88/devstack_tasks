// lib/presentation/blocs/task/task_bloc.dart
import 'dart:async';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devstack_tasks/domain/entities/task.dart' as task_module;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';
import 'package:devstack_tasks/core/network/network_info.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_event.dart';
import 'package:devstack_tasks/presentation/blocs/task/task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;
  final NetworkInfo? _networkInfo;

  StreamSubscription? _taskSubscription;

  TaskBloc(this._repository, [this._networkInfo]) : super(const TaskState()) {
    on<TaskLoad>(_onLoad, transformer: restartable());
    on<TaskCreate>(_onCreate);
    on<TaskUpdate>(_onUpdate);
    on<TaskDelete>(_onDelete);
    on<TaskMove>(_onMove);
    on<TaskReorder>(_onReorder);
    on<TaskFilterChanged>(_onFilterChanged);
    on<TaskClearMessages>(_onClearMessages);
    on<TaskRefresh>(_onRefresh, transformer: restartable());
  }

  Future<void> _onLoad(TaskLoad event, Emitter<TaskState> emit) async {
    // Clear current tasks and set loading state
    emit(
      state.copyWith(
        isLoading: true,
        error: null,
        projectId: event.projectId,
        tasks: [], // Clear previous tasks
      ),
    );

    final connected =
        _networkInfo != null ? await _networkInfo!.isConnected : true;
    emit(state.copyWith(isConnected: connected));

    // Set up listener first
    _listenToTaskChanges(event.projectId);

    // Then load initial tasks
    final result = await _repository.getTasks(event.projectId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          error: _mapFailureToMessage(failure),
          isOfflineMode: true, // Sin datos disponibles
        ),
      ),
      (tasks) => emit(state.copyWith(
        isLoading: false,
        tasks: tasks,
        isOfflineMode: true, // Datos de cache local inicialmente
        isSyncing: connected, // Si hay conexión, está sincronizando
      )),
    );
  }

  void _listenToTaskChanges(String projectId) {
    // Cancel previous subscription if exists
    _taskSubscription?.cancel();

    _taskSubscription = _repository.watchTasks(projectId).listen((result) {
      result.fold(
        (failure) => emit(state.copyWith(error: _mapFailureToMessage(failure))),
        (tasks) => emit(state.copyWith(
          tasks: tasks,
          isOfflineMode: false, // Datos sincronizados con server
          isSyncing: false, // Sync completado
          error: null, // Limpiar errores previos
        )),
      );
    }, onError: (error) {
      emit(state.copyWith(error: 'Stream error occurred'));
    });
  }

  Future<void> _onCreate(TaskCreate event, Emitter<TaskState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.createTask(event.task);

    result.fold(
      (failure) => emit(
        state.copyWith(isSaving: false, error: _mapFailureToMessage(failure)),
      ),
      (task) {
        emit(
          state.copyWith(
            isSaving: false,
            successMessage: 'Task created successfully',
          ),
        );
      },
    );
  }

  Future<void> _onUpdate(TaskUpdate event, Emitter<TaskState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.updateTask(event.task);

    result.fold(
      (failure) => emit(
        state.copyWith(isSaving: false, error: _mapFailureToMessage(failure)),
      ),
      (task) {
        emit(
          state.copyWith(
            isSaving: false,
            successMessage: 'Task updated successfully',
          ),
        );
      },
    );
  }

  Future<void> _onDelete(TaskDelete event, Emitter<TaskState> emit) async {
    emit(state.copyWith(isSaving: true, error: null));

    final result = await _repository.deleteTask(event.taskId);

    result.fold(
      (failure) => emit(
        state.copyWith(isSaving: false, error: _mapFailureToMessage(failure)),
      ),
      (_) {
        emit(
          state.copyWith(
            isSaving: false,
            successMessage: 'Task deleted successfully',
          ),
        );
      },
    );
  }

  Future<void> _onMove(TaskMove event, Emitter<TaskState> emit) async {
    final task = state.tasks.firstWhere((t) => t.id == event.taskId);
    final updatedTask = task.copyWith(
      status: _parseStatus(event.newStatus),
      sprintId: event.sprintId ?? task.sprintId,
      completedAt: event.newStatus == 'done' ? DateTime.now() : null,
    );

    add(TaskUpdate(updatedTask));
  }

  Future<void> _onReorder(TaskReorder event, Emitter<TaskState> emit) async {}

  void _onFilterChanged(TaskFilterChanged event, Emitter<TaskState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onRefresh(TaskRefresh event, Emitter<TaskState> emit) async {
    add(TaskLoad(event.projectId));
  }

  void _onClearMessages(TaskClearMessages event, Emitter<TaskState> emit) {
    emit(state.copyWith(error: null, successMessage: null));
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case ServerFailure():
        return 'Server error. Please try again.';
      case NetworkFailure():
        return 'No internet connection. Changes will be synced when online.';
      case NotFoundFailure():
        return 'Task not found.';
      case ValidationFailure():
        return 'Invalid task data.';
      case DatabaseFailure():
        return 'Database error. Please try again.';
      default:
        return 'An unexpected error occurred.';
    }
  }

  task_module.TaskStatus _parseStatus(String value) {
    switch (value) {
      case 'todo':
        return task_module.TaskStatus.todo;
      case 'inProgress':
        return task_module.TaskStatus.inProgress;
      case 'review':
        return task_module.TaskStatus.review;
      case 'done':
        return task_module.TaskStatus.done;
      default:
        return task_module.TaskStatus.todo;
    }
  }

  @override
  Future<void> close() {
    _taskSubscription?.cancel();
    return super.close();
  }
}
