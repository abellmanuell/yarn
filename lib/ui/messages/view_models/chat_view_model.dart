import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yarn/data/repositories/message_repository.dart';
import 'package:yarn/domain/app_exception.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/user.dart';

/// A message on its way to the server.
class OutgoingMessage {
  OutgoingMessage(this.text);

  final String text;
  bool _failed = false;

  bool get failed => _failed;
}

/// The messages between the current user and [user].
class ChatViewModel extends ChangeNotifier {
  ChatViewModel({required this._messageRepository, required this.user});

  final MessageRepository _messageRepository;
  final User user;

  List<Message> _messages = const [];
  final _outgoing = <OutgoingMessage>[];
  String? _nextCursor;
  String? _lastRead;
  String? _error;
  bool _loaded = false;
  bool _loadingOlder = false;
  bool _disposed = false;

  /// Changes as each send starts and ends. Messages fetched meanwhile are
  /// ignored: they could hide the sent message, or show it twice.
  int _version = 0;
  bool _delivering = false;

  /// Sends one at a time, to keep them in order.
  Future<void> _sending = Future.value();

  /// Newest first.
  List<Message> get messages => _messages;

  /// Not yet received by the server, oldest first.
  List<OutgoingMessage> get outgoing => _outgoing;

  bool get loaded => _loaded;
  bool get hasOlder => _nextCursor != null;

  /// Why the messages didn't load, if they didn't.
  String? get error => _error;

  bool isMine(Message message) => message.senderId != user.id;

  /// Gets the latest messages and marks them as read.
  Future<void> refresh() async {
    if (_delivering) return;
    final version = _version;
    try {
      final page = await _messageRepository.fetchMessages(user);
      if (_disposed || version != _version) return;
      final ids = {for (final message in page.items) message.id};
      final older = [
        for (final message in _messages)
          if (!ids.contains(message.id)) message,
      ];
      // With nothing in common there may be a gap, so the list starts again.
      final joined = older.length < _messages.length;
      _messages = [...page.items, if (joined) ...older];
      if (!joined || older.isEmpty) _nextCursor = page.nextCursor;
      _loaded = true;
      _error = null;
    } on AppException catch (error) {
      if (!_loaded) _error = error.message;
    }
    if (_disposed) return;
    notifyListeners();
    await _markRead();
  }

  Future<void> retry() {
    _error = null;
    notifyListeners();
    return refresh();
  }

  Future<void> _markRead() async {
    final newest = _messages.where((message) => !isMine(message)).firstOrNull;
    if (newest == null || newest.id == _lastRead) return;
    try {
      await _messageRepository.markRead(user);
      _lastRead = newest.id;
    } on AppException {
      // The next refresh tries again.
    }
  }

  Future<void> loadOlder() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingOlder) return;
    _loadingOlder = true;
    try {
      final page = await _messageRepository.fetchMessages(user, cursor: cursor);
      // A refresh may have started the list again in the meantime.
      if (cursor == _nextCursor) {
        _messages = [..._messages, ...page.items];
        _nextCursor = page.nextCursor;
      }
    } on AppException {
      // The next scroll tries again.
    }
    _loadingOlder = false;
    if (!_disposed) notifyListeners();
  }

  /// Shows at once. Blank messages are ignored.
  void send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final message = OutgoingMessage(trimmed);
    _outgoing.add(message);
    notifyListeners();
    _deliver(message);
  }

  /// Sends a message that failed.
  void resend(OutgoingMessage message) {
    if (!message.failed) return;
    message._failed = false;
    notifyListeners();
    _deliver(message);
  }

  void _deliver(OutgoingMessage message) {
    _sending = _sending.then((_) async {
      _delivering = true;
      _version++;
      try {
        final sent = await _messageRepository.send(user, message.text);
        _messages = [
          sent,
          for (final other in _messages)
            if (other.id != sent.id) other,
        ];
        _outgoing.remove(message);
      } on AppException {
        message._failed = true;
      }
      _delivering = false;
      _version++;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
