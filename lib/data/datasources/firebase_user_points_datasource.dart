import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:devstack_tasks/core/constants/firebase_constants.dart';

class FirebaseUserPointsDataSource {
  final FirebaseFirestore _firestore;

  FirebaseUserPointsDataSource(this._firestore);

  Future<DocumentSnapshot> getUserPoints(String userId) async {
    return await _firestore
        .collection(FirebaseCollections.userPoints)
        .doc(userId)
        .get();
  }

  Future<void> addPoints(String userId, int points, String category) async {
    final docRef =
        _firestore.collection(FirebaseCollections.userPoints).doc(userId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      final currentTotalPoints =
          snapshot.exists ? snapshot.get(FirebaseFields.totalPoints) ?? 0 : 0;
      final currentTaskCount = snapshot.exists
          ? snapshot.get(FirebaseFields.completedTasksCount) ?? 0
          : 0;
      final currentVelocityHistory = snapshot.exists
          ? snapshot.get(FirebaseFields.velocityHistory) as List<dynamic>? ?? []
          : [];

      final newTotalPoints = currentTotalPoints + points;
      final newTaskCount = currentTaskCount + 1;
      final newVelocityHistory = [...currentVelocityHistory, points];

      transaction.set(docRef, {
        FirebaseFields.userId: userId,
        FirebaseFields.totalPoints: newTotalPoints,
        FirebaseFields.completedTasksCount: newTaskCount,
        FirebaseFields.velocityHistory: newVelocityHistory,
      });
    });
  }

  Future<void> resetDailyPoints(String userId) async {
    await _firestore
        .collection(FirebaseCollections.userPoints)
        .doc(userId)
        .update({
      'dailyPoints': 0,
    });
  }
}
