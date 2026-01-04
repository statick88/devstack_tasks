import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> clearCache() async {
  try {
    await FirebaseFirestore.instance.clearPersistence();
    print('Cache cleared successfully');
  } catch (e) {
    print('Error clearing cache: $e');
  }
}
