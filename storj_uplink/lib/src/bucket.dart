/// Represents a storage bucket on the Storj network.
class Bucket {
  const Bucket({
    required this.name,
    required this.created,
  });

  /// The name of the bucket.
  final String name;

  /// When the bucket was created (Unix timestamp in seconds).
  final DateTime created;

  @override
  String toString() => 'Bucket(name: $name, created: $created)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Bucket && name == other.name && created == other.created;

  @override
  int get hashCode => Object.hash(name, created);
}
