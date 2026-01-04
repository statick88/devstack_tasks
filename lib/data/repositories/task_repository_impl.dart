import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/core/network/network_info.dart';
import 'package:devstack_tasks/core/constants/firebase_constants.dart';
import 'package:devstack_tasks/domain/entities/task.dart' as domain_entity;
import 'package:devstack_tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _firestore;
  final NetworkInfo _networkInfo;

  TaskRepositoryImpl(this._firestore, this._networkInfo);

  @override
  Future<Either<Failure, List<domain_entity.Task>>> getTasks(
      String projectId) async {
    debugPrint('🔍 TaskRepositoryImpl: Getting tasks for project: $projectId');

    // PRIORIDAD ABSOLUTA A CACHE LOCAL
    try {
      debugPrint('💾 TaskRepositoryImpl: Attempting to load from cache first');
      final cacheSnapshot = await _firestore
          .collection(FirebaseCollections.projects)
          .doc(projectId)
          .collection(FirebaseCollections.tasks)
          .get(const GetOptions(source: Source.cache));

      final tasks = _parseTaskDocuments(cacheSnapshot.docs, projectId);
      debugPrint(
          '✅ TaskRepositoryImpl: Loaded ${tasks.length} tasks from cache');
      return Right(tasks);
    } catch (cacheError) {
      debugPrint('⚠️ TaskRepositoryImpl: Cache unavailable, trying server');

      // FALLBACK A SERVER
      try {
        if (await _networkInfo.isConnected) {
          final serverSnapshot = await _firestore
              .collection(FirebaseCollections.projects)
              .doc(projectId)
              .collection(FirebaseCollections.tasks)
              .get();

          final tasks = _parseTaskDocuments(serverSnapshot.docs, projectId);
          debugPrint(
              '✅ TaskRepositoryImpl: Loaded ${tasks.length} tasks from server');
          return Right(tasks);
        } else {
          return Left(NetworkFailure(
              message: 'No internet connection and no cached data'));
        }
      } catch (serverError) {
        return Left(ServerFailure(message: 'Failed to load tasks'));
      }
    }
  }

  List<domain_entity.Task> _parseTaskDocuments(
      List<QueryDocumentSnapshot> docs, String projectId) {
    return docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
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
  }

  @override
  Future<Either<Failure, domain_entity.Task>> createTask(
      domain_entity.Task task) async {
    debugPrint(
        '💾 TaskRepositoryImpl: Creating task "${task.title}" for project: ${task.projectId}');
    try {
      if (await _networkInfo.isConnected) {
        final taskData = {
          'title': task.title,
          'description': task.description,
          'assigneeId': task.assigneeId,
          'storyPoints': task.storyPoints,
          'priority': task.priority.name,
          'status': task.status.name,
          'sprintId': task.sprintId,
          'dueDate': task.dueDate?.toIso8601String(),
          'createdAt': task.createdAt.toIso8601String(),
          'completedAt': task.completedAt?.toIso8601String(),
          'tags': task.tags,
          'technicalDebtNote': task.technicalDebtNote,
        };

        debugPrint('💾 TaskRepositoryImpl: Saving task data: $taskData');
        debugPrint(
            '📁 TaskRepositoryImpl: Saving to path: projects/${task.projectId}/tasks/${task.id}');

        await _firestore
            .collection(FirebaseCollections.projects)
            .doc(task.projectId)
            .collection(FirebaseCollections.tasks)
            .doc(task.id)
            .set(taskData);

        debugPrint(
            '✅ TaskRepositoryImpl: Task "${task.title}" created successfully in project: ${task.projectId}');
        return Right(task);
      } else {
        debugPrint(
            '⚠️ TaskRepositoryImpl: No internet connection, cannot create task: ${task.title}');
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      debugPrint(
          '❌ TaskRepositoryImpl: Error creating task "${task.title}": $e');
      return Left(ServerFailure(message: 'Failed to create task: $e'));
    }
  }

  @override
  Future<Either<Failure, domain_entity.Task>> updateTask(
      domain_entity.Task task) async {
    try {
      if (await _networkInfo.isConnected) {
        await _firestore
            .collection(FirebaseCollections.projects)
            .doc(task.projectId)
            .collection(FirebaseCollections.tasks)
            .doc(task.id)
            .update({
          'title': task.title,
          'description': task.description,
          'assigneeId': task.assigneeId,
          'storyPoints': task.storyPoints,
          'priority': task.priority.name,
          'status': task.status.name,
          'sprintId': task.sprintId,
          'dueDate': task.dueDate?.toIso8601String(),
          'completedAt': task.completedAt?.toIso8601String(),
          'tags': task.tags,
          'technicalDebtNote': task.technicalDebtNote,
        });

        return Right(task);
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to update task: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) async {
    debugPrint('🗑️ TaskRepositoryImpl: Deleting task: $taskId');
    try {
      if (await _networkInfo.isConnected) {
        // Note: This needs projectId to delete from correct collection
        // For now, we'll search across all projects (not ideal but works)
        final projectsSnapshot =
            await _firestore.collection(FirebaseCollections.projects).get();

        for (final projectDoc in projectsSnapshot.docs) {
          final taskDoc = await _firestore
              .collection(FirebaseCollections.projects)
              .doc(projectDoc.id)
              .collection(FirebaseCollections.tasks)
              .doc(taskId)
              .get();

          if (taskDoc.exists) {
            await taskDoc.reference.delete();
            debugPrint(
                '✅ TaskRepositoryImpl: Task $taskId deleted from project ${projectDoc.id}');
            return Right(null);
          }
        }

        return Left(NotFoundFailure(message: 'Task not found'));
      } else {
        return Left(NetworkFailure(message: 'No internet connection'));
      }
    } catch (e) {
      debugPrint('❌ TaskRepositoryImpl: Error deleting task $taskId: $e');
      return Left(ServerFailure(message: 'Failed to delete task: $e'));
    }
  }

  @override
  Stream<Either<Failure, List<domain_entity.Task>>> watchTasks(
      String projectId) {
    debugPrint(
        '👂 TaskRepositoryImpl: Setting up watch stream for project: $projectId');
    return _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .snapshots()
        .map((snapshot) {
      debugPrint(
          '📡 TaskRepositoryImpl: Received snapshot with ${snapshot.docs.length} documents for project: $projectId');
      try {
        final tasks = snapshot.docs.map((doc) {
          final data = doc.data();
          debugPrint(
              '📄 TaskRepositoryImpl: Processing task ${doc.id}: ${data['title']}');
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

        debugPrint(
            '✅ TaskRepositoryImpl: Successfully parsed ${tasks.length} tasks');
        return Right(tasks);
      } catch (e) {
        debugPrint('❌ TaskRepositoryImpl: Error parsing tasks: $e');
        return Left(DatabaseFailure(message: 'Failed to parse tasks: $e'));
      }
    });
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
