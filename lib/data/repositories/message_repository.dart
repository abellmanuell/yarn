import 'package:flutter/foundation.dart';
import 'package:yarn/domain/models/conversation.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/user.dart';

/// The current user's messages. Notifies listeners when [unreadCount] changes.
abstract class MessageRepository extends ChangeNotifier {
  /// Unread messages in every conversation, as of the last time anything was
  /// fetched.
  int get unreadCount;

  Future<void> refreshUnreadCount();

  /// Most recently active first.
  Future<Page<Conversation>> fetchConversations({String? cursor});

  /// Those exchanged with [user], newest first.
  Future<Page<Message>> fetchMessages(User user, {String? cursor});

  Future<Message> send(User user, String text);

  /// Marks everything from [user] as read.
  Future<void> markRead(User user);
}
