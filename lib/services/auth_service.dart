import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _initialized = false;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  Future<UserCredential> signInWithGoogle() async {
    // Google Sign-In for Web
    if (kIsWeb) {
      final provider = GoogleAuthProvider();

      return await _auth.signInWithPopup(provider);
    }

    // Google Sign-In for Android
    if (!_initialized) {
      await _googleSignIn.initialize();
      _initialized = true;
    }

    final GoogleSignInAccount googleUser =
        await _googleSignIn.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();

    if (!kIsWeb && _initialized) {
      await _googleSignIn.signOut();
    }
  }
}