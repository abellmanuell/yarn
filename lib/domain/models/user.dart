class User {
  const User({required this.name, required this.handle, required this.avatar});

  final String name;
  final String handle;

  /// Asset path.
  final String avatar;

  String get firstName => name.split(' ').first;
}
