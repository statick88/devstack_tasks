import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:devstack_tasks/core/constants/firebase_constants.dart';

class FirebaseTaskDataSource {
  final FirebaseFirestore _firestore;

  FirebaseTaskDataSource(this._firestore);

  Future<DocumentSnapshot> getTask(String projectId, String taskId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .doc(taskId)
        .get();
  }

  Future<QuerySnapshot> getTasks(String projectId) async {
    return await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .get();
  }

  Stream<QuerySnapshot> watchTasks(String projectId) {
    return _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .snapshots();
  }

  Future<void> createTask(
      String projectId, Map<String, dynamic> taskData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .doc(taskData[FirebaseFields.id] as String?)
        .set(taskData);
  }

  Future<void> updateTask(
      String projectId, String taskId, Map<String, dynamic> taskData) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .doc(taskId)
        .update(taskData);
  }

  Future<void> deleteTask(String projectId, String taskId) async {
    await _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks)
        .doc(taskId)
        .delete();
  }

  Future<void> batchCreateTasks(
      String projectId, List<Map<String, dynamic>> tasks) async {
    final batch = _firestore.batch();
    final collection = _firestore
        .collection(FirebaseCollections.projects)
        .doc(projectId)
        .collection(FirebaseCollections.tasks);

    for (final task in tasks) {
      batch.set(collection.doc(task[FirebaseFields.id] as String?), task);
    }

    await batch.commit();
  }
}
