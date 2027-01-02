// These match the server's rules. Each returns what's wrong, if anything.

String? checkName(String? name) =>
    (name ?? '').trim().isEmpty ? 'Enter your name' : null;

/// The `@` is optional.
String? checkHandle(String? handle) =>
    RegExp(r'^@?\w{3,30}$').hasMatch((handle ?? '').trim())
    ? null
    : 'Use 3 to 30 letters, numbers or underscores';
