import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../metadata.dart';
import '../native_helper.dart';
import 'types.dart' as ffi;

/// Encodes a Dart [CustomMetadata] map into native FFI structs.
///
/// Call [dispose] when done to free all allocated native memory.
class NativeMetadata {
  NativeMetadata(CustomMetadata metadata) {
    final entries = metadata.entries.toList();
    _nativeEntries = calloc<ffi.UplinkCustomMetadataEntry>(
      entries.isEmpty ? 1 : entries.length,
    );

    for (var i = 0; i < entries.length; i++) {
      final keyStr = toNativeUtf8(entries[i].key);
      final valueStr = toNativeUtf8(entries[i].value);
      _allocated.addAll([keyStr, valueStr]);
      _nativeEntries[i].key = keyStr;
      _nativeEntries[i].key_length = utf8.encode(entries[i].key).length;
      _nativeEntries[i].value = valueStr;
      _nativeEntries[i].value_length = utf8.encode(entries[i].value).length;
    }

    _nativeCustom = calloc<ffi.UplinkCustomMetadata>();
    _nativeCustom.ref.entries = _nativeEntries;
    _nativeCustom.ref.count = entries.length;
  }

  late final Pointer<ffi.UplinkCustomMetadataEntry> _nativeEntries;
  late final Pointer<ffi.UplinkCustomMetadata> _nativeCustom;
  final _allocated = <Pointer<Utf8>>[];

  /// The native struct reference, for passing to FFI functions.
  ffi.UplinkCustomMetadata get ref => _nativeCustom.ref;

  /// Frees all allocated native memory.
  void dispose() {
    for (final ptr in _allocated) {
      malloc.free(ptr);
    }
    calloc.free(_nativeEntries);
    calloc.free(_nativeCustom);
  }
}
