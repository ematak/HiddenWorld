/// Errors raised while loading level content.
sealed class LevelLoadException implements Exception {
  const LevelLoadException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The requested level or world id is not in the catalog.
final class LevelNotFoundException extends LevelLoadException {
  const LevelNotFoundException(String id)
    : super('"$id" is not in the catalog');
}

/// A content file exists but is malformed or fails validation.
final class LevelFormatException extends LevelLoadException {
  LevelFormatException(this.source, this.issues)
    : super('$source is invalid: ${issues.join('; ')}');

  final String source;
  final List<String> issues;
}
