import 'package:cloud_firestore/cloud_firestore.dart';

class TokenRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveToken({
    required String installationId,
    required String token,
  }) async {
    await _firestore.collection('device_tokens').doc(installationId).set({
      'token': token,
      'installationId': installationId,
      'platform': 'flutter',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}