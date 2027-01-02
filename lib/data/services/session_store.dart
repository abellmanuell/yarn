import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the session in the device's keychain.
class SessionStore {
  const SessionStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'session';

  Future<String?> read() => _storage.read(key: _key);

  /// Null forgets the session.
  Future<void> write(String? session) =>
      _storage.write(key: _key, value: session);
}
