import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance;
      }
    } catch (_) {}
    return null;
  }

  // Stream to listen to auth changes
  Stream<User?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return const Stream.empty();
    return auth.authStateChanges();
  }

  // Get current user
  User? get currentUser {
    final auth = _auth;
    if (auth == null) return null;
    return auth.currentUser;
  }

  // Sign up
  Future<UserCredential> signUp(String email, String password) async {
    final auth = _auth;
    if (auth == null) throw 'Firebase authentication not initialized.';
    try {
      return await auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Startup issue: Sign up failed.';
    }
  }

  // Login
  Future<UserCredential> login(String email, String password) async {
    final auth = _auth;
    if (auth == null) throw 'Firebase authentication not initialized.';
    try {
      return await auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Startup issue: Login failed.';
    }
  }

  // Logout
  Future<void> logout() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found': return 'No user found for that email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'Email already in use.';
      default: return e.message ?? 'Authentication error.';
    }
  }
}
