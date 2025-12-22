import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReadingHistoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('reading_history');

  Future<void> addOrUpdateHistory({
    required String newsId,
    required String title,
    required String category,
    required String thumbnail,
    required String content,
  }) async {
    await _collection.doc(newsId).set({
      'newsId': newsId,
      'title': title,
      'category': category,
      'thumbnail': thumbnail,
      'content': content,
      'readAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteHistory(String newsId) async {
  await _collection.doc(newsId).delete();
}

Future<void> deleteAllHistory() async {
  final snapshot = await _collection.get();

  for (final doc in snapshot.docs) {
    await doc.reference.delete();
  }
}


  Stream<QuerySnapshot<Map<String, dynamic>>> getHistory() {
    return _collection
        .orderBy('readAt', descending: true)
        .snapshots();
  }
}


