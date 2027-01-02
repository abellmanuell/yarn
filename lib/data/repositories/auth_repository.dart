import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/user.dart';

/// Who is signed in. Notifies listeners when that changes, including when the
/// server ends the session.
///
/// Like every repository, methods throw an `AppException` when they fail.
abstract class AuthRepository extends ChangeNotifier {
  /// Null when signed out.
  User? get currentUser;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String name,
    required String handle,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
