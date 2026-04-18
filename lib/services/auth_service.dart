import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthResult {
  AuthResult.success(this.user) : isSuccess = true, message = null;

  AuthResult.failure(this.message) : isSuccess = false, user = null;

  final bool isSuccess;
  final UserCredential? user;
  final String? message;
}

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth,
      _googleSignIn = googleSignIn;

  final FirebaseAuth? _firebaseAuth;
  final GoogleSignIn? _googleSignIn;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;
  GoogleSignIn get _google => _googleSignIn ?? GoogleSignIn();

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _friendlyMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'operation-not-allowed':
      case 'PASSWORD_LOGIN_DISABLED':
        return 'Email/password login is disabled in Firebase. Enable it in Firebase Console > Authentication > Sign-in method.';
      case 'unauthorized-domain':
        return 'This domain is not authorized for Google sign-in. Add localhost in Firebase Console > Authentication > Settings > Authorized domains.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in instead.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a moment and try again.';
      case 'popup-blocked':
        return 'Google sign-in popup was blocked by the browser. Allow popups for localhost and try again.';
      case 'popup-closed-by-user':
        return 'Google sign-in popup was closed before completing login.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return error.message ?? 'Authentication failed.';
    }
  }

  Future<AuthResult> register({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedEmail.isEmpty) {
      return AuthResult.failure('Please enter an email address.');
    }

    try {
      final methods = await _auth.fetchSignInMethodsForEmail(normalizedEmail);
      if (methods.isNotEmpty) {
        if (methods.contains('password')) {
          return AuthResult.failure(
            'This email is already registered. Try logging in instead.',
          );
        }
        return AuthResult.failure(
          'This email is already registered with ${methods.join(', ')}. Use that sign-in method.',
        );
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      return AuthResult.success(credential);
    } on FirebaseAuthException catch (error) {
      return AuthResult.failure(_friendlyMessage(error));
    } catch (_) {
      return AuthResult.failure('Registration failed.');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedEmail.isEmpty) {
      return AuthResult.failure('Please enter an email address.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      return AuthResult.success(credential);
    } on FirebaseAuthException catch (error) {
      return AuthResult.failure(_friendlyMessage(error));
    } catch (_) {
      return AuthResult.failure('Login failed.');
    }
  }

  Future<AuthResult> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});
        final userCredential = await _auth.signInWithPopup(provider);
        return AuthResult.success(userCredential);
      }

      final googleUser = await _google.signIn();
      if (googleUser == null) {
        return AuthResult.failure('Google sign-in cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return AuthResult.success(userCredential);
    } on FirebaseAuthException catch (error) {
      return AuthResult.failure(_friendlyMessage(error));
    } catch (error) {
      return AuthResult.failure('Google sign-in failed: $error');
    }
  }

  Future<void> logout() async {
    await Future.wait([_auth.signOut(), _google.signOut()]);
  }

  Future<AuthResult> sendPasswordReset({required String email}) async {
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedEmail.isEmpty) {
      return AuthResult.failure('Please enter an email address.');
    }

    try {
      await _auth.sendPasswordResetEmail(email: normalizedEmail);
      return AuthResult.success(null);
    } on FirebaseAuthException catch (error) {
      return AuthResult.failure(_friendlyMessage(error));
    } catch (_) {
      return AuthResult.failure('Could not send reset email.');
    }
  }
}
