import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<void> _saveUserToDatabase(
    firebase_auth.User firebaseUser, {
    String? role,
    bool isNewUser = false,
  }) async {
    final userDoc = _firestore.collection('users').doc(firebaseUser.uid);

    if (isNewUser) {
      // Only set role when creating a new account
      await userDoc.set({
        'uid': firebaseUser.uid,
        'email': firebaseUser.email,
        'displayName': firebaseUser.displayName ?? 'User',
        'photoURL': firebaseUser.photoURL ?? '',
        'role': role ?? 'viewer',
        'createdAt': DateTime.now().toIso8601String(),
        'lastLoginAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } else {
      // On login, update only metadata (do not overwrite role)
      await userDoc.set({
        'email': firebaseUser.email,
        'lastLoginAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      // Force account selection by signing out first
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      if (!googleUser.email.endsWith('@addu.edu.ph')) {
        await _googleSignIn.signOut();
        throw Exception('Only ADDU email (@addu.edu.ph) is allowed');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebase_auth.User firebaseUser = userCredential.user!;

      // Save user to database (login mode, no role overwrite)
      await _saveUserToDatabase(firebaseUser, isNewUser: false);

      // Read role from Firestore instead of hardcoding
      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      final data = doc.data();
      final role = data?['role'] ?? 'viewer';

      _currentUser = User(email: firebaseUser.email!, role: role);
      return _currentUser;
    } catch (e) {
      throw Exception('Google Sign-In failed: ${e.toString()}');
    }
  }

  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final firebase_auth.UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      final firebase_auth.User firebaseUser = userCredential.user!;

      // Save user to database (login mode, no role overwrite)
      await _saveUserToDatabase(firebaseUser, isNewUser: false);

      // Read role from Firestore
      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      final data = doc.data();
      final role = data?['role'] ?? 'viewer';

      _currentUser = User(email: email, role: role);
      return _currentUser;
    } catch (e) {
      throw Exception('Email sign in failed: $e');
    }
  }

  Future<User?> registerWithEmailAndPassword(
    String email,
    String password,
    String role,
  ) async {
    try {
      final firebase_auth.UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      final firebase_auth.User firebaseUser = userCredential.user!;

      // Save user to database (new user mode, set role)
      await _saveUserToDatabase(firebaseUser, role: role, isNewUser: true);

      _currentUser = User(email: email, role: role);
      return _currentUser;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<User?> signInAsGuest() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();

      _currentUser = User(email: 'guest@local', role: 'viewer');
      return _currentUser;
    } catch (e) {
      throw Exception('Guest sign in failed: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
      _currentUser = null;
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  Future<bool> isUserRegistered(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
