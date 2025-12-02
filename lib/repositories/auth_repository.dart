import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  // Ініціалізуємо GoogleSignIn
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // --- ЛОГІКА ДЛЯ WEB ---
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        await _firebaseAuth.signInWithPopup(googleProvider);
      } else {
        // --- ЛОГІКА ДЛЯ ANDROID / IOS ---

        // 1. Починаємо інтерактивний вхід
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          // Користувач закрив вікно входу
          return;
        }

        // 2. Отримуємо токени доступу
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // 3. Створюємо облікові дані для Firebase
        // Важливо: перевіряємо, чи є токени
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // 4. Входимо у Firebase
        await _firebaseAuth.signInWithCredential(credential);
      }
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      // Логуємо помилку для відлагодження
      print("Error signing in with Google: $e");
      rethrow;
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        print("Error signing out of Google: $e");
      }
    }
    await _firebaseAuth.signOut();
  }
}