import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/domain/app_exception.dart';

/// Signing in, or creating an account.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this._auth});

  final AuthRepository _auth;

  bool _isSignUp = false;
  bool _busy = false;
  String? _error;
  bool _disposed = false;

  bool get isSignUp => _isSignUp;
  bool get busy => _busy;

  /// Why the last attempt failed, if it did.
  String? get error => _error;

  void switchMode() {
    _isSignUp = !_isSignUp;
    _error = null;
    notifyListeners();
  }

  /// The app moves on by itself when this works. [name] and [handle] are only
  /// used to sign up.
  Future<void> submit({
    required String name,
    required String handle,
    required String email,
    required String password,
  }) async {
    if (_busy) return;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await (_isSignUp
          ? _auth.signUp(
              name: name.trim(),
              handle: handle.trim(),
              email: email.trim(),
              password: password,
            )
          : _auth.signIn(email: email.trim(), password: password));
    } on AppException catch (error) {
      _error = error.message;
    }
    _busy = false;
    if (!_disposed) notifyListeners();
  }

  // These match the server's rules. Each returns what's wrong, if anything.

  static String? checkName(String? name) =>
      (name ?? '').trim().isEmpty ? 'Enter your name' : null;

  static String? checkHandle(String? handle) =>
      RegExp(r'^@?\w{3,30}$').hasMatch((handle ?? '').trim())
      ? null
      : 'Use 3 to 30 letters, numbers or underscores';

  static String? checkEmail(String? email) =>
      RegExp(r'^\S+@\S+\.\S+$').hasMatch((email ?? '').trim())
      ? null
      : 'Enter your email address';

  static String? checkPassword(String? password) =>
      (password ?? '').isEmpty ? 'Enter your password' : null;

  static String? checkNewPassword(String? password) =>
      (password ?? '').length < 8 ? 'Use at least 8 characters' : null;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
