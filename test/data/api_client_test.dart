import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:yarn/domain/app_exception.dart';

import '../support/fake_server.dart';

Matcher failsWith(String? code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

void main() {
  /// Accepts only the token `new`, which `refresh-1` can be swapped for once.
  Handler expiringSession(List<String> log) {
    var refreshed = false;
    return (request) async {
      log.add('${request.method} ${request.url.path}');
      if (request.url.path.endsWith('/auth/refresh')) {
        final body = jsonDecode(request.body) as Map;
        if (refreshed || body['refreshToken'] != 'refresh-1') {
          return errorResponse(401, 'INVALID_REFRESH_TOKEN');
        }
        refreshed = true;
        return jsonResponse({
          'accessToken': 'new',
          'refreshToken': 'refresh-2',
        });
      }
      return request.headers['Authorization'] == 'Bearer new'
          ? jsonResponse({'body': request.body})
          : errorResponse(401, 'TOKEN_EXPIRED');
    };
  }

  test('simultaneous requests share one refresh', () async {
    final log = <String>[];
    final api = apiClient(expiringSession(log));
    var changes = 0;
    api.onTokensChanged = () => changes++;

    await Future.wait([for (var i = 0; i < 3; i++) api.send('GET', '/a$i')]);
    expect(log.where((line) => line.endsWith('refresh')), hasLength(1));
    expect(api.tokens, (access: 'new', refresh: 'refresh-2'));
    expect(changes, 1);
  });

  test('an upload is sent again in full after a refresh', () async {
    final api = apiClient(expiringSession([]));
    final json = await api.upload(
      '/media',
      contentType: 'image/jpeg',
      length: 5,
      open: () => Stream.value(utf8.encode('photo')),
    );
    expect(json['body'], 'photo');
  });

  test('an ended session signs out', () async {
    final api = apiClient((_) async => errorResponse(401, 'NOPE'));
    var changes = 0;
    api.onTokensChanged = () => changes++;
    await expectLater(api.send('GET', '/a'), failsWith('NOPE'));
    expect(api.tokens, isNull);
    expect(changes, 1);
  });

  test('losing the connection while refreshing keeps the session', () async {
    final api = apiClient((request) async {
      if (request.url.path.endsWith('refresh')) {
        throw http.ClientException('offline');
      }
      return errorResponse(401, 'TOKEN_EXPIRED');
    });
    await expectLater(api.send('GET', '/a'), failsWith(null));
    expect(api.tokens, isNotNull);
  });

  test('signing out during a refresh stays signed out', () async {
    final reply = Completer<http.Response>();
    final api = apiClient(
      (request) => request.url.path.endsWith('refresh')
          ? reply.future
          : Future.value(errorResponse(401, 'TOKEN_EXPIRED')),
    );
    final request = expectLater(
      api.send('GET', '/a'),
      failsWith('TOKEN_EXPIRED'),
    );
    await pumpEventQueue();
    api.tokens = null;
    reply.complete(
      jsonResponse({'accessToken': 'new', 'refreshToken': 'refresh-2'}),
    );
    await request;
    expect(api.tokens, isNull);
  });

  test('problems are explained', () async {
    Future<String> messageFor(http.Response response) async {
      try {
        await apiClient((_) async => response).send('GET', '/a');
      } on AppException catch (error) {
        return error.message;
      }
      return 'no error';
    }

    expect(
      await messageFor(errorResponse(409, 'HANDLE_TAKEN')),
      'Message for HANDLE_TAKEN',
    );
    const unexpected = 'Something went wrong. Please try again.';
    expect(await messageFor(errorResponse(500, 'X')), unexpected);
    expect(await messageFor(http.Response('<html>', 502)), unexpected);
    expect(await messageFor(http.Response('<html>', 200)), unexpected);
    expect(await messageFor(http.Response('', 204)), 'no error');
  });
}
