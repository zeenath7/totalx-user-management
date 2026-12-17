import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

enum AgeFilter {
  all,
  younger,
  older,
}

class UserViewModel extends ChangeNotifier {
  final UserService _userService = UserService();

  static const int ageLimit = 25;

  final List<UserModel> _users = [];
  List<UserModel> _searchResults = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isSearching = false;
  bool _hasMore = true;
  bool _disposed = false;

  String? _errorMessage;
  String _searchQuery = '';

  AgeFilter _ageFilter = AgeFilter.all;

  Timer? _debounce;
  int _searchRequest = 0;

  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;

  // Getters
  bool get hasActiveFilter =>
      _searchQuery.isNotEmpty ||
      _ageFilter != AgeFilter.all;

  List<UserModel> get users => List.unmodifiable(
        hasActiveFilter ? _searchResults : _users,
      );

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isSearching => _isSearching;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  AgeFilter get ageFilter => _ageFilter;

  void _updateUI() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Fetch users with pagination
  Future<void> fetchUsers({bool refresh = false}) async {
    if (_isLoading || _disposed) return;

    if (refresh) {
      _users.clear();
      _lastDocument = null;
      _hasMore = true;
    }

    if (!_hasMore) return;

    _isLoading = true;
    _errorMessage = null;
    _updateUI();

    try {
      final snapshot = await _userService.getUsers(
        lastDocument: _lastDocument,
        limit: 10,
      );

      if (_disposed) return;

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
      _updateUI();
    }
  }

  // Search by name or phone number
  void searchUsers(String query) {
    if (_disposed) return;

    _searchQuery = query.trim().toLowerCase();

    _applyFilters(debounce: true);
  }

  // Change age category
  void setAgeFilter(AgeFilter filter) {
    if (_disposed) return;

    _ageFilter = filter;

    _applyFilters();
  }

  // Apply search and age filters
  void _applyFilters({bool debounce = false}) {
    _debounce?.cancel();

    final request = ++_searchRequest;

    _errorMessage = null;
    _searchResults = [];

    if (!hasActiveFilter) {
      _isSearching = false;
      _updateUI();
      return;
    }

    _isSearching = true;
    _updateUI();

    final query = _searchQuery;
    final filter = _ageFilter;

    if (debounce) {
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => _performSearch(request, query, filter),
      );
    } else {
      _performSearch(request, query, filter);
    }
  }

  // Perform search and age filtering
  Future<void> _performSearch(
    int request,
    String query,
    AgeFilter filter,
  ) async {
    if (_disposed || request != _searchRequest) return;

    try {
      final allUsers = await _userService.getAllUsers();

      if (_disposed || request != _searchRequest) return;

      _searchResults = allUsers.where((user) {
        final matchesSearch =
            user.name.toLowerCase().contains(query) ||
            user.phone.contains(query);

        bool matchesAge = true;

        if (filter == AgeFilter.younger) {
          matchesAge = user.age < ageLimit;
        } else if (filter == AgeFilter.older) {
          matchesAge = user.age > ageLimit;
        }

        return matchesSearch && matchesAge;
      }).toList();
    } catch (e) {
      if (_disposed || request != _searchRequest) return;

      _errorMessage = 'Failed to filter users: $e';
    } finally {
      if (!_disposed && request == _searchRequest) {
        _isSearching = false;
        _updateUI();
      }
    }
  }

  // Add new user
  Future<bool> addUser(UserModel user) async {
    if (_isSaving || _disposed) return false;

    _isSaving = true;
    _errorMessage = null;
    _updateUI();

    try {
      await _userService.addUser(user);

      if (_disposed) return true;

      await fetchUsers(refresh: true);

      if (hasActiveFilter) {
        _applyFilters();
      }

      return true;
    } catch (e) {
      _errorMessage = 'Failed to add user: $e';
      return false;
    } finally {
      _isSaving = false;
      _updateUI();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}