class User {
  const User({
    required this.id,
    required this.name,
    required this.handle,
    this.avatar,
  });

  final String id;
  final String name;

  /// Starts with `@`.
  final String handle;

  /// URL or asset path. Null if they haven't chosen a photo.
  final String? avatar;

  String get firstName => name.split(' ').first;
}
