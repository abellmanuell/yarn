import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';

typedef Handler = Future<http.Response> Function(http.Request request);

http.Response jsonResponse(Json body, {int status = 200}) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response errorResponse(int status, String code) => jsonResponse({
  'error': {'code': code, 'message': 'Message for $code'},
}, status: status);

/// A client that is signed in and answered by [handler].
ApiClient apiClient(Handler handler) =>
    ApiClient(baseUrl: 'http://api.test', client: MockClient(handler))
      ..tokens = (access: 'old', refresh: 'refresh-1');

const userJson = {
  'id': 'u1',
  'name': 'Ama Mensah',
  'handle': 'ama',
  'avatarUrl': null,
};

Json postJson(String id, {String? myReaction, int reactionCount = 5}) => {
  'id': id,
  'author': userJson,
  'community': 'streetlab',
  'text': 'Hello',
  'media': [
    {
      'id': 'm1',
      'type': 'video',
      'url': 'http://api.test/media/m1.mp4',
      'width': 1600,
      'height': 900,
      'coverUrl': 'http://api.test/media/m1-cover.webp',
      'durationMs': 12553,
    },
  ],
  'createdAt': '2027-01-01T23:00:55.254Z',
  'reactionCount': reactionCount,
  'commentCount': 2,
  'myReaction': myReaction,
  'saved': false,
};
