import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/user.dart';

/// Everything between the current user and someone else.
class Conversation {
  const Conversation({
    required this.user,
    required this.lastMessage,
    this.unreadCount = 0,
  });

  /// The other person.
  final User user;
  final Message lastMessage;

  /// How many of their messages the current user hasn't read.
  final int unreadCount;
}
