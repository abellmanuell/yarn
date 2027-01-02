class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.createdAt,
    required this.text,
  });

  final String id;
  final String senderId;
  final DateTime createdAt;
  final String text;
}
