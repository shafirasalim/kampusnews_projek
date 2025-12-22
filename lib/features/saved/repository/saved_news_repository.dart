import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SavedNewsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('saved_news');

  Future<void> saveNews({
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
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeNews(String newsId) async {
    await _collection.doc(newsId).delete();
  }

  Future<bool> isSaved(String newsId) async {
    final doc = await _collection.doc(newsId).get();
    return doc.exists;
  }
  
  Stream<bool> isSavedStream(String newsId) {
  return _collection.doc(newsId).snapshots().map(
    (doc) => doc.exists,
  );
}

  

  Stream<QuerySnapshot<Map<String, dynamic>>> getSavedNews() {
    return _collection
        .orderBy('savedAt', descending: true)
        .snapshots();
  }
}
