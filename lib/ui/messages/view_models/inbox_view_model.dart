import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/message_repository.dart';
import 'package:yarn/data/repositories/user_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/conversation.dart';

/// The current user's conversations.
class InboxViewModel extends ChangeNotifier {
  InboxViewModel({required this._messages, required this._users});

  final MessageRepository _messages;
  final UserRepository _users;

  List<Conversation>? _conversations;
  String? _nextCursor;
  String? _error;
  bool _loadingMore = false;
  bool _disposed = false;

  /// Most recently active first. Null until they load.
  List<Conversation>? get conversations => _conversations;

  /// Why they didn't load, if they didn't.
  String? get error => _error;

  bool isMine(Conversation conversation) =>
      conversation.lastMessage.senderId == _users.currentUser.id;

  /// Gets the latest conversations, keeping older ones already loaded.
  Future<void> refresh() async {
    try {
      final page = await _messages.fetchConversations();
      final ids = {for (final item in page.items) item.user.id};
      final older = [
        for (final item in _conversations ?? const <Conversation>[])
          if (!ids.contains(item.user.id)) item,
      ];
      _conversations = [...page.items, ...older];
      if (older.isEmpty) _nextCursor = page.nextCursor;
      _error = null;
    } on AppException catch (error) {
      // What's already there is better than an error.
      if (_conversations == null) _error = error.message;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> retry() {
    _error = null;
    notifyListeners();
    return refresh();
  }

  /// Loads the next page, if there is one. Scrolling again retries a failure.
  Future<void> loadMore() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await _messages.fetchConversations(cursor: cursor);
      final ids = {for (final item in _conversations!) item.user.id};
      _conversations = [
        ..._conversations!,
        for (final item in page.items)
          if (!ids.contains(item.user.id)) item,
      ];
      _nextCursor = page.nextCursor;
    } on AppException {
      // The next scroll tries again.
    }
    _loadingMore = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
