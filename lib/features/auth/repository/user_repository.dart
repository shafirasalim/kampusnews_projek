import 'package:cloud_firestore/cloud_firestore.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> saveUser({
    required String uid,
    required String email,
    required String fullName,
    required String nim,
  }) async {
    await _users.doc(uid).set(
      {
        'uid': uid,
        'email': email,
        'username': fullName,
        'fullName': fullName,
        'nim': nim,
        'phone': '',
        'bio': '',
        'website': '',
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }
}
