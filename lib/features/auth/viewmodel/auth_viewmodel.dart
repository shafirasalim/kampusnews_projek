import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repository/user_repository.dart';

class AuthViewModel extends ChangeNotifier {
  // =====================
  // CONTROLLERS
  // =====================
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // =====================
  // SERVICES
  // =====================
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserRepository _userRepository = UserRepository();

  // =====================
  // STATE
  // =====================
  bool isLoading = false;
  bool obscurePassword = true;
  bool rememberMe = true;

  // Info user
  String? fullName;
  String? nim;

  // Redirect tab setelah login
  int? redirectTabIndex;

  // =====================
  // GETTERS
  // =====================
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  // =====================
  // UI STATE
  // =====================
  void togglePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void toggleRemember(bool value) {
    rememberMe = value;
    notifyListeners();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _clearUserState() {
    fullName = null;
    nim = null;
  }

  // =====================
  // REDIRECT HANDLER
  // =====================
  void setRedirectTab(int index) {
    redirectTabIndex = index;
  }

  void clearRedirect() {
    redirectTabIndex = null;
  }

  // =====================
  // AUTH: LOGIN
  // =====================
  Future<String?> login() async {
    _setLoading(true);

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
      _setLoading(false);
    }
  }

  // =====================
  // AUTH: REGISTER
  // =====================
  Future<String?> registerWithProfile({
    required String email,
    required String password,
    required String fullName,
    required String nim,
  }) async {
    _setLoading(true);

    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = result.user;
      if (user == null) {
        return 'User gagal dibuat';
      }

      await _userRepository.saveUser(
        uid: user.uid,
        email: email.trim(),
        fullName: fullName.trim(),
        nim: nim.trim(),
      );

      this.fullName = fullName;
      this.nim = nim;

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      _setLoading(false);
    }
  }

  // =====================
  // LOAD USER PROFILE
  // =====================
  Future<void> loadUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final data = await _userRepository.getUser(user.uid);
      if (data == null) return;

      fullName = data['fullName'];
      nim = data['nim'];
      notifyListeners();
    } catch (_) {}
  }

  // =====================
  // LOGOUT
  // =====================
  Future<void> logout() async {
    await _auth.signOut();
    _clearUserState();
    notifyListeners();
  }

  // =====================
  // INIT AUTH
  // =====================
  Future<void> initAuth() async {
    final user = _auth.currentUser;
    if (user != null) {
      await loadUserProfile();
    }
  }

  // =====================
  // RESET PASSWORD
  // =====================
  Future<String?> sendResetPasswordEmail(String email) async {
    _setLoading(true);

    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      _setLoading(false);
    }
  }

  // =====================
  // DISPOSE
  // =====================
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
