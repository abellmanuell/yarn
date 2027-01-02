import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/domain/app_exception.dart';

/// Talks to the Yarn server. Gets a new access token when the old one expires,
/// and throws an [AppException] when a request fails.
class ApiClient {
  ApiClient({required this._baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  /// Such as `https://yarn.example.com`.
  final String _baseUrl;
  final http.Client _client;

  static const _timeout = Duration(seconds: 20);
  static const _uploadTimeout = Duration(minutes: 10);

  /// Null when signed out.
  Tokens? tokens;

  /// Called when this client replaces [tokens], or clears them because the
  /// session has ended. Not called when they are set from outside.
  VoidCallback? onTokensChanged;

  Future<void>? _refreshing;

  /// [path] is below `/api/v1`. Returns an empty map if there is no content.
  Future<Json> send(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    bool authenticated = true,
  }) {
    http.BaseRequest build() {
      final request = http.Request(method, _url(path, query));
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      return request;
    }

    return authenticated
        ? _sendAuthenticated(build, _timeout)
        : _sendOnce(build(), _timeout);
  }

  /// Sends a file as the request body. [open] is called again if the upload
  /// has to be repeated.
  Future<Json> upload(
    String path, {
    String method = 'POST',
    required String contentType,
    required int length,
    required Stream<List<int>> Function() open,
  }) => _sendAuthenticated(
    () => _FileRequest(method, _url(path), open)
      ..contentLength = length
      ..headers['Content-Type'] = contentType,
    _uploadTimeout,
  );

  Uri _url(String path, [Map<String, String>? query]) =>
      Uri.parse('$_baseUrl/api/v1$path').replace(queryParameters: query);

  Future<Json> _sendAuthenticated(
    http.BaseRequest Function() build,
    Duration timeout,
  ) async {
    final used = tokens;
    if (used == null) throw const _Unauthorized('Sign in to continue');
    Future<Json> attempt(Tokens tokens) => _sendOnce(
      build()..headers['Authorization'] = 'Bearer ${tokens.access}',
      timeout,
    );
    try {
      return await attempt(used);
    } on _Unauthorized {
      // Another request may have got new tokens in the meantime.
      if (tokens == used) {
        // Shared, because each refresh token only works once.
        await (_refreshing ??= _refresh(used)
            .whenComplete(() => _refreshing = null));
      }
      final fresh = tokens;
      if (fresh == null) rethrow;
      return attempt(fresh);
    }
  }

  Future<void> _refresh(Tokens used) async {
    Tokens? next;
    try {
      next = tokensFromJson(
        await send(
          'POST',
          '/auth/refresh',
          body: {'refreshToken': used.refresh},
          authenticated: false,
        ),
      );
    } on _Unauthorized {
      // The session is over.
      next = null;
    }
    // The user may have signed out while waiting.
    if (tokens != used) return;
    tokens = next;
    onTokensChanged?.call();
  }

  Future<Json> _sendOnce(http.BaseRequest request, Duration timeout) async {
    final http.Response response;
    try {
      response = await Future(
        () async => http.Response.fromStream(await _client.send(request)),
      ).timeout(timeout);
    } on Exception catch (error) {
      debugPrint('${request.method} ${request.url.path} failed: $error');
      throw const AppException.offline();
    }

    final json = _decode(response);
    if (response.statusCode < 300 && json != null) return json;
    throw _errorFrom(response.statusCode, json);
  }

  /// Null if the body isn't a JSON object, such as a proxy's error page.
  static Json? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return const {};
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      return json is Json ? json : null;
    } on FormatException {
      return null;
    }
  }

  static AppException _errorFrom(int status, Json? json) {
    final error = json?['error'];
    if (error is! Json || status >= 500 && status != 507) {
      return const AppException.unexpected();
    }
    final code = error['code'] as String?;
    final details = error['details'];
    final message = details is List && details.isNotEmpty
        ? (details.first as Json)['message'] as String
        : error['message'] as String;
    return status == 401
        ? _Unauthorized(message, code: code)
        : AppException(message, code: code);
  }
}

class _Unauthorized extends AppException {
  const _Unauthorized(super.message, {super.code});
}

class _FileRequest extends http.BaseRequest {
  _FileRequest(super.method, super.url, this._open);

  final Stream<List<int>> Function() _open;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(_open());
  }
}
