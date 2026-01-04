import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:devstack_tasks/core/constants/firebase_constants.dart';

class FirebaseSprintDataSource {
  final FirebaseFirestore _firestore;

  FirebaseSprintDataSource(this._firestore);

  Future<DocumentSnapshot> getSprint(String projectId, String sprintId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .doc(sprintId)
        .get();
  }

  Future<QuerySnapshot> getSprints(String projectId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .get();
  }

  Future<void> createSprint(String projectId, String sprintId,
      Map<String, dynamic> sprintData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .doc(sprintId)
        .set(sprintData);
  }

  Future<void> updateSprint(String projectId, String sprintId,
      Map<String, dynamic> sprintData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .doc(sprintId)
        .update(sprintData);
  }

  Future<void> completeSprint(String projectId, String sprintId,
      Map<String, dynamic> completionData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .doc(sprintId)
        .update(completionData);
  }

  Future<void> deleteSprint(String projectId, String sprintId) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.sprints)
        .doc(sprintId)
        .delete();
  }
}
