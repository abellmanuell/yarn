import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/data/services/session_store.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/user.dart';

/// Signs in to the Yarn server and remembers the session on this device.
class AuthRepositoryRemote extends AuthRepository {
  AuthRepositoryRemote({required this._api, required this._store}) {
    _api.onTokensChanged = _tokensChanged;
  }

  final ApiClient _api;
  final SessionStore _store;
  User? _user;

  @override
  User? get currentUser => _user;

  /// Picks up the session from last time, without needing a connection. Call
  /// once, before the app is shown.
  Future<void> restore() async {
    try {
      final saved = await _store.read();
      if (saved == null) return;
      final json = jsonDecode(saved) as Json;
      _api.tokens = (
        access: json['accessToken'] as String,
        refresh: json['refreshToken'] as String,
      );
      _user = userFromJson(json['user'] as Json);
    } on Object catch (error) {
      // Unreadable, so the user signs in again.
      debugPrint('Could not restore the session: $error');
      _api.tokens = null;
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _start('/auth/login', {'email': email, 'password': password});

  @override
  Future<void> signUp({
    required String name,
    required String handle,
    required String email,
    required String password,
  }) => _start('/auth/register', {
    'name': name,
    'handle': handle,
    'email': email,
    'password': password,
  });

  Future<void> _start(String path, Json body) async {
    final json = await _api.send(
      'POST',
      path,
      body: body,
      authenticated: false,
    );
    _user = userFromJson(json['user'] as Json);
    _api.tokens = tokensFromJson(json);
    await _save();
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    final refreshToken = _api.tokens?.refresh;
    _api.tokens = null;
    await _end();
    if (refreshToken == null) return;
    try {
      await _api.send(
        'POST',
        '/auth/logout',
        body: {'refreshToken': refreshToken},
        authenticated: false,
      );
    } on AppException catch (error) {
      // This device has already forgotten the session.
      debugPrint('Could not end the session on the server: $error');
    }
  }

  /// Keeps the saved session up to date after [user] edits their profile.
  void rememberUser(User user) {
    if (user.id != _user?.id) return;
    _user = user;
    unawaited(_save());
  }

  void _tokensChanged() => unawaited(_api.tokens == null ? _end() : _save());

  Future<void> _end() async {
    _user = null;
    notifyListeners();
    await _write(null);
  }

  Future<void> _save() async {
    final tokens = _api.tokens;
    final user = _user;
    if (tokens == null || user == null) return;
    await _write(
      jsonEncode({
        'accessToken': tokens.access,
        'refreshToken': tokens.refresh,
        'user': userToJson(user),
      }),
    );
  }

  /// Failing only means signing in again next time.
  Future<void> _write(String? session) async {
    try {
      await _store.write(session);
    } on Exception catch (error) {
      debugPrint('Could not save the session: $error');
    }
  }
}
