import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserViewModel extends ChangeNotifier {
  final UserService _userService = UserService();

  final List<UserModel> _users = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasMore = true;

  String? _errorMessage;

  DocumentSnapshot<Map<String, dynamic>>?
      _lastDocument;

  List<UserModel> get users =>
      List.unmodifiable(_users);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  // Load users from Firestore
  Future<void> fetchUsers({
    bool refresh = false,
  }) async {
    if (_isLoading) return;

    if (refresh) {
      _users.clear();
      _lastDocument = null;
      _hasMore = true;
    }

    if (!_hasMore) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _userService.getUsers(
        lastDocument: _lastDocument,
        limit: 10,
      );

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;

        _users.addAll(
          snapshot.docs.map(
            (doc) => UserModel.fromMap(
              doc.data(),
              doc.id,
            ),
          ),
        );
      }

      _hasMore = snapshot.docs.length == 10;
    } catch (e) {
      _errorMessage = 'Failed to load users: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new user
  Future<bool> addUser(UserModel user) async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _userService.addUser(user);

      await fetchUsers(refresh: true);

      return true;
    } catch (e) {
      _errorMessage = 'Failed to add user: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}