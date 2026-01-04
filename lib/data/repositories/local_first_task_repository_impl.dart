// lib/data/repositories/local_first_task_repository_impl.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/network/network_info.dart';
import 'package:devstack_tasks/core/constants/firebase_constants.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as domain_entity;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';
import 'package:devstack_tasks/data/datasources/local_task_datasource.dart';
import 'package:devstack_tasks/data/models/task_model.dart';

enum _OperationType { create, update, delete }

class _PendingOperation {
  final _OperationType type;
  final domain_entity.Task task;

  const _PendingOperation(this.type, this.task);
}

class LocalFirstTaskRepositoryImpl implements TaskRepository {
  final LocalTaskDataSource _localDataSource;
  final FirebaseFirestore _firestore;
  final NetworkInfo _networkInfo;

  // Sync queue for offline operations
  final List<_PendingOperation> _syncQueue = [];
  bool _isInitialized = false;

  LocalFirstTaskRepositoryImpl(
    this._localDataSource,
    this._firestore,
    this._networkInfo,
  );

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      // Hive ya está inicializado en main.dart
      _isInitialized = true;
      // Start background sync
      _startBackgroundSync();
    }
  }

  void _startBackgroundSync() {
    // Sync every 30 seconds when online
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      if (await _networkInfo.isConnected) {
        await _performSync();
      }
    });
  }

  Future<void> _performSync() async {
    // Sync all pending operations
    await _processSyncQueue();

    // Sync remote changes to local
    await _syncAllProjects();
  }

  Future<void> _syncAllProjects() async {
    try {
      // Get all projects from Firestore
      final projectsSnapshot =
          await _firestore.collection(FirebaseCollections.projects).get();

      for (final projectDoc in projectsSnapshot.docs) {
        final projectId = projectDoc.id;
        await _syncTasksForProject(projectId);
      }
    } catch (e) {
      debugPrint('⚠️ Failed to sync all projects: $e');
    }
  }

  @override
  Future<Either<Failure, List<domain_entity.Task>>> getTasks(
      String projectId) async {
    await _ensureInitialized();

    try {
      final localTasks = await _localDataSource.getTasks(projectId);
      final domainTasks = localTasks.map((task) => task.toDomain()).toList();

      // Trigger background sync if online
      if (await _networkInfo.isConnected) {
        await _syncTasksForProject(projectId);
      }

      return Right(domainTasks);
    } catch (e) {
      return Left(DatabaseFailure(message: 'Failed to load tasks: $e'));
    }
  }

  Future<void> _syncTasksForProject(String projectId) async {
    try {
      final remoteSnapshot = await _firestore
          .collection(FirebaseCollections.projects)
          .doc(projectId)
          .collection(FirebaseCollections.tasks)
          .get();

      final remoteTasks = remoteSnapshot.docs.map((doc) {
        final data = doc.data();
        return domain_entity.Task(
          id: doc.id,
          title: data['title'] as String,
          description: data['description'] as String?,
          projectId: projectId,
          assigneeId: data['assigneeId'] as String? ?? '',
          storyPoints: (data['storyPoints'] as int?) ?? 0,
          priority: _parsePriority(data['priority'] as String?),
          status: _parseStatus(data['status'] as String?),
          sprintId: data['sprintId'] as String?,
          dueDate: data['dueDate'] != null
              ? DateTime.parse(data['dueDate'] as String)
              : null,
          createdAt: data['createdAt'] != null
              ? DateTime.parse(data['createdAt'] as String)
              : DateTime.now(),
          completedAt: data['completedAt'] != null
              ? DateTime.parse(data['completedAt'] as String)
              : null,
          tags: _parseTags(data['tags']),
          technicalDebtNote: data['technicalDebtNote'] as String?,
        );
      }).toList();

      // Save remote tasks to local storage
      final taskModels =
          remoteTasks.map((task) => TaskModel.fromDomain(task)).toList();
      await _localDataSource.saveTasks(taskModels);
    } catch (e) {
      debugPrint('⚠️ Sync failed for project $projectId: $e');
    }
  }

  @override
  Future<Either<Failure, domain_entity.Task>> createTask(
      domain_entity.Task task) async {
    await _ensureInitialized();

    try {
      // Save to local storage immediately
      final taskModel = TaskModel.fromDomain(task);
      await _localDataSource.saveTask(taskModel);

      // Add to sync queue if online
      if (await _networkInfo.isConnected) {
        _addToSyncQueue(_OperationType.create, task);
      }

      return Right(task);
    } catch (e) {
      return Left(DatabaseFailure(message: 'Failed to create task: $e'));
    }
  }

  @override
  Future<Either<Failure, domain_entity.Task>> updateTask(
      domain_entity.Task task) async {
    await _ensureInitialized();

    try {
      // Update local storage
      final taskModel = TaskModel.fromDomain(task);
      await _localDataSource.saveTask(taskModel);

      // Add to sync queue if online
      if (await _networkInfo.isConnected) {
        _addToSyncQueue(_OperationType.update, task);
      }

      return Right(task);
    } catch (e) {
      return Left(DatabaseFailure(message: 'Failed to update task: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) async {
    await _ensureInitialized();

    try {
      // Get task before deletion for sync queue
      final task = await _localDataSource.getTask(taskId);

      // Delete from local storage
      await _localDataSource.deleteTask(taskId);

      // Add to sync queue if online and task existed
      if (await _networkInfo.isConnected && task != null) {
        _addToSyncQueue(_OperationType.delete, task.toDomain());
      }

      return Right(null);
    } catch (e) {
      return Left(DatabaseFailure(message: 'Failed to delete task: $e'));
    }
  }

  @override
  Stream<Either<Failure, List<domain_entity.Task>>> watchTasks(
      String projectId) async* {
    await _ensureInitialized();

    try {
      await for (final taskModels in _localDataSource.watchTasks(projectId)) {
        final domainTasks = taskModels.map((task) => task.toDomain()).toList();
        yield Right(domainTasks);
      }
    } catch (e) {
      yield Left(DatabaseFailure(message: 'Failed to watch tasks: $e'));
    }
  }

  void _addToSyncQueue(_OperationType operationType, domain_entity.Task task) {
    _syncQueue.add(_PendingOperation(operationType, task));
    _processSyncQueue();
  }

  Future<void> _processSyncQueue() async {
    if (_syncQueue.isEmpty || !(await _networkInfo.isConnected)) return;

    for (final operation in _syncQueue) {
      try {
        await _syncOperationToFirebase(operation);
        _syncQueue.remove(operation);
      } catch (e) {
        debugPrint('⚠️ Failed to sync operation: $e');
        // Keep in queue for retry
      }
    }
  }

  Future<void> _syncOperationToFirebase(_PendingOperation operation) async {
    final taskData = {
      'title': operation.task.title,
      'description': operation.task.description,
      'assigneeId': operation.task.assigneeId,
      'storyPoints': operation.task.storyPoints,
      'priority': operation.task.priority.name,
      'status': operation.task.status.name,
      'sprintId': operation.task.sprintId,
      'dueDate': operation.task.dueDate?.toIso8601String(),
      'createdAt': operation.task.createdAt.toIso8601String(),
      'completedAt': operation.task.completedAt?.toIso8601String(),
      'tags': operation.task.tags,
      'technicalDebtNote': operation.task.technicalDebtNote,
    };

    final taskRef = _firestore
        .collection(FirebaseCollections.projects)
        .doc(operation.task.projectId)
        .collection(FirebaseCollections.tasks)
        .doc(operation.task.id);

    switch (operation.type) {
      case _OperationType.create:
      case _OperationType.update:
        await taskRef.set(taskData);
        break;
      case _OperationType.delete:
        await taskRef.delete();
        break;
    }
  }

  domain_entity.TaskPriority _parsePriority(String? value) {
    switch (value) {
      case 'low':
        return domain_entity.TaskPriority.low;
      case 'medium':
        return domain_entity.TaskPriority.medium;
      case 'high':
        return domain_entity.TaskPriority.high;
      case 'critical':
        return domain_entity.TaskPriority.critical;
      default:
        return domain_entity.TaskPriority.medium;
    }
  }

  domain_entity.TaskStatus _parseStatus(String? value) {
    switch (value) {
      case 'todo':
        return domain_entity.TaskStatus.todo;
      case 'inProgress':
        return domain_entity.TaskStatus.inProgress;
      case 'review':
        return domain_entity.TaskStatus.review;
      case 'done':
        return domain_entity.TaskStatus.done;
      default:
        return domain_entity.TaskStatus.todo;
    }
  }

  List<String> _parseTags(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }

    if (value is String) {
      if (value.isEmpty) return [];
      return value.split(',').where((t) => t.isNotEmpty).toList();
    }

    return [];
  }
}
