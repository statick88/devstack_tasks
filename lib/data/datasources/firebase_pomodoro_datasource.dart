import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:devstack_tasks/core/constants/firebase_constants.dart';

class FirebasePomodoroDataSource {
  final FirebaseFirestore _firestore;

  FirebasePomodoroDataSource(this._firestore);

  Future<DocumentSnapshot> getSession(String userId, String sessionId) async {
    return await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .doc(sessionId)
        .get();
  }

  Future<QuerySnapshot> getUserSessions(String userId) async {
    return await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .orderBy('startedAt', descending: true)
        .get();
  }

  Future<DocumentSnapshot> getActiveSession(String userId) async {
    final query = await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .where('status', isEqualTo: 'running')
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .collection(FirebaseCollections.pomodoroSessions)
          .doc('nonexistent')
          .get();
    }

    return await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .doc(query.docs.first.id)
        .get();
  }

  Stream<QuerySnapshot> watchActiveSession(String userId) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .where('status', isEqualTo: 'running')
        .limit(1)
        .snapshots();
  }

  Future<void> createSession(
      String userId, Map<String, dynamic> sessionData) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .doc(sessionData['id'] as String)
        .set(sessionData);
  }

  Future<void> updateSession(
      String userId, String sessionId, Map<String, dynamic> sessionData) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .doc(sessionId)
        .update(sessionData);
  }

  Future<void> completeSession(String userId, String sessionId) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection(FirebaseCollections.pomodoroSessions)
        .doc(sessionId)
        .update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });
  }
}
