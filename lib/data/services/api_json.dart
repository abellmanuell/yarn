import 'package:yarn/domain/models/comment.dart';
import 'package:yarn/domain/models/conversation.dart';
import 'package:yarn/domain/models/media.dart';
import 'package:yarn/domain/models/message.dart';
import 'package:yarn/domain/models/page.dart';
import 'package:yarn/domain/models/post.dart';
import 'package:yarn/domain/models/profile_stats.dart';
import 'package:yarn/domain/models/user.dart';

typedef Json = Map<String, dynamic>;

typedef Tokens = ({String access, String refresh});

/// The server leaves out the `@`.
String bareHandle(User user) => user.handle.substring(1);

Tokens tokensFromJson(Json json) => (
  access: json['accessToken'] as String,
  refresh: json['refreshToken'] as String,
);

User userFromJson(Json json) => User(
  id: json['id'] as String,
  name: json['name'] as String,
  handle: '@${json['handle']}',
  avatar: json['avatarUrl'] as String?,
);

Json userToJson(User user) => {
  'id': user.id,
  'name': user.name,
  'handle': bareHandle(user),
  'avatarUrl': user.avatar,
};

ProfileStats statsFromJson(Json json) => ProfileStats(
  posts: json['posts'] as int,
  followers: json['followers'] as int,
  following: json['following'] as int,
);

Post postFromJson(Json json) => Post(
  id: json['id'] as String,
  author: userFromJson(json['author'] as Json),
  createdAt: DateTime.parse(json['createdAt'] as String),
  text: json['text'] as String,
  media: [
    for (final item in json['media'] as List) _mediaFromJson(item as Json),
  ],
  reactionCount: json['reactionCount'] as int,
  commentCount: json['commentCount'] as int,
  myReaction: json['myReaction'] as String?,
  saved: json['saved'] as bool,
);

Comment commentFromJson(Json json) => Comment(
  id: json['id'] as String,
  author: userFromJson(json['author'] as Json),
  createdAt: DateTime.parse(json['createdAt'] as String),
  text: json['text'] as String,
);

Message messageFromJson(Json json) => Message(
  id: json['id'] as String,
  senderId: json['senderId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  text: json['text'] as String,
);

Conversation conversationFromJson(Json json) => Conversation(
  user: userFromJson(json['user'] as Json),
  lastMessage: messageFromJson(json['lastMessage'] as Json),
  unreadCount: json['unreadCount'] as int,
);

Page<T> pageFromJson<T>(Json json, String key, T Function(Json) item) => Page([
  for (final entry in json[key] as List) item(entry as Json),
], nextCursor: json['nextCursor'] as String?);

Media _mediaFromJson(Json json) {
  final url = json['url'] as String;
  if (json['type'] == 'photo') return Photo(url);
  return Video(
    source: url,
    cover: json['coverUrl'] as String,
    duration: Duration(milliseconds: json['durationMs'] as int),
    aspectRatio: (json['width'] as int) / (json['height'] as int),
  );
}
