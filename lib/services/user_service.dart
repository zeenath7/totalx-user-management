import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>>
      get _usersCollection {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      throw StateError('User is not logged in');
    }

    return _firestore
        .collection('accounts')
        .doc(uid)
        .collection('users');
  }

  // Add user
  Future<void> addUser(UserModel user) async {
    await _usersCollection.add(user.toMap());
  }

  // Get users with pagination
  Future<QuerySnapshot<Map<String, dynamic>>> getUsers({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
    int limit = 10,
  }) async {
    Query<Map<String, dynamic>> query = _usersCollection
        .orderBy(FieldPath.documentId)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get();
  }

  // Get all users for search
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _usersCollection.get();

    return snapshot.docs.map((doc) {
      return UserModel.fromMap(
        doc.data(),
        doc.id,
      );
    }).toList();
  }
}