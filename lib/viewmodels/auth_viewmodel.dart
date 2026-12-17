import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _authService.currentUser;

  Stream<User?> get authStateChanges =>
      _authService.authStateChanges;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Google Sign-In
  Future<bool> signInWithGoogle() async {
    if (_isLoading) return false;

    _errorMessage = null;
    _setLoading(true);

    try {
      final result =
          await _authService.signInWithGoogle();

      return result.user != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage =
          e.message ?? 'Google Sign-In failed.';
      return false;
    } catch (e) {
      _errorMessage =
          'Unable to sign in. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> signOut() async {
    if (_isLoading) return;

    _errorMessage = null;
    _setLoading(true);

    try {
      await _authService.signOut();
    } catch (e) {
      _errorMessage = 'Unable to sign out.';
    } finally {
      _setLoading(false);
    }
  }
}