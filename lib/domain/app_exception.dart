/// A failure that can be explained to the user.
class AppException implements Exception {
  const AppException(this.message, {this.code});

  /// Used when the server can't be reached.
  const AppException.offline()
    : this("Can't reach Yarn. Check your connection and try again.");

  const AppException.unexpected()
    : this('Something went wrong. Please try again.');

  final String message;

  /// The server's identifier for the problem, if it gave one.
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}
