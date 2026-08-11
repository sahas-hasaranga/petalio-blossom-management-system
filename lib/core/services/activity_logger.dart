import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityLogger {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> logAction({
    required String uid,
    required String email,
    required String role,
    required String actionType,
    required String description,
  }) async {
    try {
      await _firestore.collection('activity_logs').add({
        'uid': uid,
        'email': email,
        'role': role,
        'actionType': actionType,
        'description': description,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Intentionally swallow error so logging failure doesn't crash the main app flow
      print('Activity Logging Failed: $e');
    }
  }
}
