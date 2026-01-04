import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/project.dart';
import 'package:devstack_tasks/domain/repositories/project_repository.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final FirebaseFirestore _firestore;

  ProjectRepositoryImpl(this._firestore);

  @override
  Future<Either<Failure, List<Project>>> getProjects(String userId) async {
    try {
      final projectsQuery = await _firestore
          .collection('projects')
          .where('members', arrayContains: userId)
          .get();

      final projects = projectsQuery.docs.map((doc) {
        return _projectFromFirestore(doc.data(), doc.id);
      }).toList();

      return Right(projects);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Project>> createProject(Project project) async {
    try {
      final projectRef = _firestore.collection('projects').doc();
      final projectWithId = project.copyWith(
        id: projectRef.id,
        members: [project.ownerId], // Add owner as first member
      );

      await projectRef.set(_projectToFirestoreMap(projectWithId));

      return Right(projectWithId);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Project>> updateProject(Project project) async {
    try {
      await _firestore
          .collection('projects')
          .doc(project.id)
          .update(_projectToFirestoreMap(project));

      return Right(project);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProject(String projectId) async {
    try {
      await _firestore.collection('projects').doc(projectId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Project>> addMember(
      String projectId, String userId) async {
    try {
      final projectDoc =
          await _firestore.collection('projects').doc(projectId).get();

      if (!projectDoc.exists) {
        return const Left(NotFoundFailure(message: 'Project not found'));
      }

      final currentData = projectDoc.data()!;
      final currentMembers =
          List<String>.from((currentData['members'] as List<dynamic>?) ?? []);

      if (!currentMembers.contains(userId)) {
        currentMembers.add(userId);
        await _firestore.collection('projects').doc(projectId).update({
          'members': currentMembers,
          'updatedAt': Timestamp.now(),
        });
      }

      final updatedProject = _projectFromFirestore(currentData, projectId);
      return Right(updatedProject);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Project>> removeMember(
      String projectId, String userId) async {
    try {
      final projectDoc =
          await _firestore.collection('projects').doc(projectId).get();

      if (!projectDoc.exists) {
        return const Left(NotFoundFailure(message: 'Project not found'));
      }

      final currentData = projectDoc.data()!;
      final currentMembers =
          List<String>.from((currentData['members'] as List<dynamic>?) ?? []);

      currentMembers.remove(userId);
      await _firestore.collection('projects').doc(projectId).update({
        'members': currentMembers,
        'updatedAt': Timestamp.now(),
      });

      final updatedProject = _projectFromFirestore(currentData, projectId);
      return Right(updatedProject);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<Project>>> watchProjects(String userId) {
    return _firestore
        .collection('projects')
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      try {
        final projects = snapshot.docs.map((doc) {
          return _projectFromFirestore(doc.data(), doc.id);
        }).toList();
        return Right<Failure, List<Project>>(projects);
      } catch (e) {
        return Left<Failure, List<Project>>(
            ServerFailure(message: e.toString()));
      }
    });
  }

  Project _projectFromFirestore(Map<String, dynamic> data, String id) {
    return Project(
      id: id,
      name: data['name'] as String,
      description: data['description'] as String? ?? '',
      ownerId: data['ownerId'] as String? ?? 'unknown',
      members: List<String>.from((data['members'] as List<dynamic>?) ?? []),
      sprintDurationDays: (data['sprintDurationDays'] as num?)?.toInt() ?? 14,
      velocityHistory:
          List<int>.from((data['velocityHistory'] as List<dynamic>?) ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> _projectToFirestoreMap(Project project) {
    return {
      'id': project.id,
      'name': project.name,
      'description': project.description,
      'members': project.members,
      'sprintDurationDays': project.sprintDurationDays,
      'velocityHistory': project.velocityHistory,
      'createdAt': Timestamp.fromDate(project.createdAt),
      'updatedAt': Timestamp.fromDate(project.updatedAt),
    };
  }
}
