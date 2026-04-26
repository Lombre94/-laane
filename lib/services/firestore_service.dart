import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);

  Future<DocumentSnapshot<Map<String, dynamic>>> getDoc(
    String collection,
    String docId,
  ) =>
      _db.collection(collection).doc(docId).get();

  Future<void> setDoc(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = true,
  }) =>
      _db.collection(collection).doc(docId).set(data, SetOptions(merge: merge));

  Future<DocumentReference<Map<String, dynamic>>> addDoc(
    String collection,
    Map<String, dynamic> data,
  ) =>
      _db.collection(collection).add(data);

  Future<void> updateDoc(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) =>
      _db.collection(collection).doc(docId).update(data);

  Future<void> deleteDoc(String collection, String docId) =>
      _db.collection(collection).doc(docId).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCollection(
    String collection,
  ) =>
      _db.collection(collection).snapshots();
}
