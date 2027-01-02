import 'package:yarn/data/repositories/message_repository.dart';
import 'package:yarn/data/services/api_client.dart';
import 'package:yarn/data/services/api_json.dart';
import 'package:yarn/domain/models/conversation.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/user.dart';

class MessageRepositoryRemote extends MessageRepository {
  MessageRepositoryRemote({required this._api});

  final ApiClient _api;
  int _unreadCount = 0;
  bool _disposed = false;

  @override
  int get unreadCount => _unreadCount;

  @override
  Future<void> refreshUnreadCount() => _fetchInbox({'limit': '1'});

  @override
  Future<Page<Conversation>> fetchConversations({String? cursor}) async =>
      pageFromJson(
        await _fetchInbox({'cursor': ?cursor}),
        'conversations',
        conversationFromJson,
      );

  Future<Json> _fetchInbox(Map<String, String> query) async {
    final json = await _api.send('GET', '/messages', query: query);
    final count = json['unreadCount'] as int;
    if (count != _unreadCount && !_disposed) {
      _unreadCount = count;
      notifyListeners();
    }
    return json;
  }

  @override
  Future<Page<Message>> fetchMessages(User user, {String? cursor}) async {
    final json = await _api.send(
      'GET',
      '/messages/${user.id}',
      query: {'limit': '50', 'cursor': ?cursor},
    );
    return pageFromJson(json, 'messages', messageFromJson);
  }

  @override
  Future<Message> send(User user, String text) async {
    final json = await _api.send(
      'POST',
      '/messages/${user.id}',
      body: {'text': text},
    );
    return messageFromJson(json['message'] as Json);
  }

  @override
  Future<void> markRead(User user) =>
      _api.send('PUT', '/messages/${user.id}/read');

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
