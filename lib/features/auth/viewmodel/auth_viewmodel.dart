import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repository/user_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserRepository _userRepository = UserRepository();

  bool isLoading = false;
  bool obscurePassword = true;
  bool rememberMe = true;

  String? fullName;
  String? nim;

  // =========================
  // UI STATE
  // =========================
  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void toggleRemember(bool value) {
    rememberMe = value;
    notifyListeners();
  }

  // =========================
  // AUTH
  // =========================
  Future<String?> login() async {
    isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      await loadUserProfile();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> registerWithProfile({
    required String email,
    required String password,
    required String fullName,
    required String nim,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = result.user;
      if (user == null) return 'User gagal dibuat';

      await _userRepository.saveUser(
        uid: user.uid,
        email: email,
        fullName: fullName,
        nim: nim,
      );

      this.fullName = fullName;
      this.nim = nim;

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final data = await _userRepository.getUser(user.uid);
    if (data == null) return;

    fullName = data['fullName'];
    nim = data['nim'];
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.signOut();
    fullName = null;
    nim = null;
    notifyListeners();
  }

  Future<void> initAuth() async {
  final user = _auth.currentUser;
  if (user != null) {
    await loadUserProfile();
    }
  } 

  Future<String?> sendResetPasswordEmail(String email) async {
  isLoading = true;
  notifyListeners();

  try {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
    return null;
  } on FirebaseAuthException catch (e) {
    return e.message;
  } finally {
    isLoading = false;
    notifyListeners();
  }
}

  // =========================
  // GETTER
  // =========================
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
