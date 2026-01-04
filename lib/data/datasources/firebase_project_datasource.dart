import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:devstack_tasks/core/constants/firebase_constants.dart';

class FirebaseProjectDataSource {
  final FirebaseFirestore _firestore;

  FirebaseProjectDataSource(this._firestore);

  Future<DocumentSnapshot> getProject(String projectId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .get();
  }

  Future<QuerySnapshot> getProjects(String userId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .where(FirebaseFields.members, arrayContains: userId)
        .get();
  }

  Future<void> createProject(
      String projectId, Map<String, dynamic> projectData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .set(projectData);
  }

  Future<void> updateProject(
      String projectId, Map<String, dynamic> projectData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .update(projectData);
  }

  Future<void> deleteProject(String projectId) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .delete();
  }

  Future<void> addMember(String projectId, String userId) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .update({
      FirebaseFields.members: FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> removeMember(String projectId, String userId) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .update({
      FirebaseFields.members: FieldValue.arrayRemove([userId]),
    });
  }
}
