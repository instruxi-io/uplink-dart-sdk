import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/types.dart' as ffi;
import 'metadata.dart';

/// Represents a stored object on the Storj network.
class StorjObject {
  const StorjObject({
    required this.key,
    required this.isPrefix,
    required this.system,
    this.custom = const {},
  });

  /// The key (path) of the object within the bucket.
  final String key;

  /// Whether this entry represents a prefix (directory-like) in a non-recursive
  /// listing.
  final bool isPrefix;

  /// System metadata (size, timestamps).
  final SystemMetadata system;

  /// User-defined custom metadata.
  final CustomMetadata custom;

  @override
  String toString() => 'StorjObject(key: $key, isPrefix: $isPrefix, '
      'system: $system, custom: $custom)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorjObject && key == other.key && isPrefix == other.isPrefix;

  @override
  int get hashCode => Object.hash(key, isPrefix);
}

/// Options for listing objects.
class ListObjectsOptions {
  const ListObjectsOptions({
    this.prefix,
    this.cursor,
    this.recursive = false,
    this.includeSystemMetadata = true,
    this.includeCustomMetadata = false,
  });

  /// Only list objects whose keys begin with this prefix.
  final String? prefix;

  /// Start listing after this key.
  final String? cursor;

  /// If true, list all objects recursively (ignore path delimiters).
  final bool recursive;

  /// Include system metadata in the results.
  final bool includeSystemMetadata;

  /// Include custom metadata in the results.
  final bool includeCustomMetadata;
}

/// Converts a native UplinkObject pointer to a Dart [StorjObject].
StorjObject objectFromNative(Pointer<ffi.UplinkObject> ptr) {
  final nativeObj = ptr.ref;
  final key = nativeObj.key.toDartString();
  final isPrefix = nativeObj.is_prefix;

  final sys = nativeObj.system;
  final system = SystemMetadata(
    created: DateTime.fromMillisecondsSinceEpoch(sys.created * 1000),
    expires: sys.expires > 0
        ? DateTime.fromMillisecondsSinceEpoch(sys.expires * 1000)
        : null,
    contentLength: sys.content_length,
  );

  final custom = <String, String>{};
  for (var i = 0; i < nativeObj.custom.count; i++) {
    final entry = nativeObj.custom.entries[i];
    final entryKey = entry.key.toDartString(length: entry.key_length);
    final entryValue = entry.value.toDartString(length: entry.value_length);
    custom[entryKey] = entryValue;
  }

  return StorjObject(
    key: key,
    isPrefix: isPrefix,
    system: system,
    custom: custom,
  );
}
