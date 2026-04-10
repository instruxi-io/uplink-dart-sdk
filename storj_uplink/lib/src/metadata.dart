/// System metadata for a stored object.
class SystemMetadata {
  const SystemMetadata({
    required this.created,
    this.expires,
    required this.contentLength,
  });

  /// When the object was created.
  final DateTime created;

  /// When the object expires, or null if it does not expire.
  final DateTime? expires;

  /// Size of the object in bytes.
  final int contentLength;

  @override
  String toString() =>
      'SystemMetadata(created: $created, expires: $expires, '
      'contentLength: $contentLength)';
}

/// Custom key-value metadata attached to an object.
typedef CustomMetadata = Map<String, String>;
