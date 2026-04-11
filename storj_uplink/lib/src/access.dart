import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/types.dart' as ffi;
import 'encryption.dart';
import 'exceptions.dart';
import 'native_helper.dart';
import 'permission.dart';
import 'project.dart';
import 'config.dart';

/// An access grant encapsulates a satellite address, API key, and encryption
/// key. It is the credential used to open a [Project].
class Access {
  Access._(this._ptr);

  /// Parses an access grant string (previously serialized with [serialize]).
  factory Access.parse(String accessString) {
    final nativeStr = toNativeUtf8(accessString);
    try {
      final result = nativeBindings.uplink_parse_access(nativeStr);
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_access_result(result);
        throw createStorjException(code, message);
      }
      return Access._(result.access);
    } finally {
      malloc.free(nativeStr);
    }
  }

  final Pointer<ffi.UplinkAccess> _ptr;
  bool _disposed = false;

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('Access has been disposed');
    }
  }

  /// Requests a new access grant from a satellite using the given credentials.
  static Access requestAccessWithPassphrase(
    String satelliteAddress,
    String apiKey,
    String passphrase,
  ) {
    final nativeSatellite = toNativeUtf8(satelliteAddress);
    final nativeApiKey = toNativeUtf8(apiKey);
    final nativePassphrase = toNativeUtf8(passphrase);
    try {
      final result = nativeBindings.uplink_request_access_with_passphrase(
        nativeSatellite,
        nativeApiKey,
        nativePassphrase,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_access_result(result);
        throw createStorjException(code, message);
      }
      return Access._(result.access);
    } finally {
      malloc.free(nativeSatellite);
      malloc.free(nativeApiKey);
      malloc.free(nativePassphrase);
    }
  }

  /// Requests a new access grant using an [UplinkConfig].
  static Access configRequestAccessWithPassphrase(
    UplinkConfig config,
    String satelliteAddress,
    String apiKey,
    String passphrase,
  ) {
    final nativeConfig = _buildNativeConfig(config);
    final nativeSatellite = toNativeUtf8(satelliteAddress);
    final nativeApiKey = toNativeUtf8(apiKey);
    final nativePassphrase = toNativeUtf8(passphrase);
    try {
      final result =
          nativeBindings.uplink_config_request_access_with_passphrase(
            nativeConfig.ref,
            nativeSatellite,
            nativeApiKey,
            nativePassphrase,
          );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_access_result(result);
        throw createStorjException(code, message);
      }
      return Access._(result.access);
    } finally {
      _freeNativeConfig(nativeConfig);
      malloc.free(nativeSatellite);
      malloc.free(nativeApiKey);
      malloc.free(nativePassphrase);
    }
  }

  /// Returns the satellite address encoded in this access grant.
  String get satelliteAddress {
    _ensureNotDisposed();
    final result = nativeBindings.uplink_access_satellite_address(_ptr);
    if (result.error != nullptr) {
      final code = result.error.ref.code;
      final message = result.error.ref.message.toDartString();
      nativeBindings.uplink_free_string_result(result);
      throw createStorjException(code, message);
    }
    final address = result.string.toDartString();
    nativeBindings.uplink_free_string_result(result);
    return address;
  }

  /// Serializes this access grant to a string that can be stored and later
  /// restored with [Access.parse].
  String serialize() {
    _ensureNotDisposed();
    final result = nativeBindings.uplink_access_serialize(_ptr);
    if (result.error != nullptr) {
      final code = result.error.ref.code;
      final message = result.error.ref.message.toDartString();
      nativeBindings.uplink_free_string_result(result);
      throw createStorjException(code, message);
    }
    final serialized = result.string.toDartString();
    nativeBindings.uplink_free_string_result(result);
    return serialized;
  }

  /// Creates a new access grant with restricted permissions.
  Access share(Permission permission, [List<SharePrefix> prefixes = const []]) {
    _ensureNotDisposed();

    final nativePerm = calloc<ffi.UplinkPermission>();
    nativePerm.ref.allow_download = permission.allowDownload;
    nativePerm.ref.allow_upload = permission.allowUpload;
    nativePerm.ref.allow_list = permission.allowList;
    nativePerm.ref.allow_delete = permission.allowDelete;
    nativePerm.ref.not_before =
        permission.notBefore != null
            ? permission.notBefore!.millisecondsSinceEpoch ~/ 1000
            : 0;
    nativePerm.ref.not_after =
        permission.notAfter != null
            ? permission.notAfter!.millisecondsSinceEpoch ~/ 1000
            : 0;

    final nativePrefixes = calloc<ffi.UplinkSharePrefix>(prefixes.length);
    final allocatedStrings = <Pointer<Utf8>>[];

    for (var i = 0; i < prefixes.length; i++) {
      final bucketStr = toNativeUtf8(prefixes[i].bucket);
      final prefixStr = toNativeUtf8(prefixes[i].prefix);
      allocatedStrings.addAll([bucketStr, prefixStr]);
      nativePrefixes[i].bucket = bucketStr;
      nativePrefixes[i].prefix = prefixStr;
    }

    try {
      final result = nativeBindings.uplink_access_share(
        _ptr,
        nativePerm.ref,
        prefixes.isEmpty ? nullptr : nativePrefixes,
        prefixes.length,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_access_result(result);
        throw createStorjException(code, message);
      }
      return Access._(result.access);
    } finally {
      for (final ptr in allocatedStrings) {
        malloc.free(ptr);
      }
      calloc.free(nativePrefixes);
      calloc.free(nativePerm);
    }
  }

  /// Overrides the encryption key for objects accessed under the given
  /// bucket and prefix.
  void overrideEncryptionKey(
    String bucket,
    String prefix,
    EncryptionKey encryptionKey,
  ) {
    _ensureNotDisposed();
    final nativeBucket = toNativeUtf8(bucket);
    final nativePrefix = toNativeUtf8(prefix);
    try {
      final err = nativeBindings.uplink_access_override_encryption_key(
        _ptr,
        nativeBucket,
        nativePrefix,
        encryptionKey.nativePtr,
      );
      checkError(err);
    } finally {
      malloc.free(nativeBucket);
      malloc.free(nativePrefix);
    }
  }

  /// Opens a project using this access grant.
  Project openProject() {
    _ensureNotDisposed();
    final result = nativeBindings.uplink_open_project(_ptr);
    if (result.error != nullptr) {
      final code = result.error.ref.code;
      final message = result.error.ref.message.toDartString();
      nativeBindings.uplink_free_project_result(result);
      throw createStorjException(code, message);
    }
    return Project(result.project);
  }

  /// Opens a project using this access grant and an [UplinkConfig].
  Project configOpenProject(UplinkConfig config) {
    _ensureNotDisposed();
    final nativeConfig = _buildNativeConfig(config);
    try {
      final result = nativeBindings.uplink_config_open_project(
        nativeConfig.ref,
        _ptr,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_project_result(result);
        throw createStorjException(code, message);
      }
      return Project(result.project);
    } finally {
      _freeNativeConfig(nativeConfig);
    }
  }

  /// The raw native pointer. Used internally.
  Pointer<ffi.UplinkAccess> get nativePtr {
    _ensureNotDisposed();
    return _ptr;
  }

  /// Releases the native resources held by this access grant.
  ///
  /// The underlying C handle is freed via a synthetic result struct.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    // Free the access handle by constructing a minimal result.
    final result = calloc<ffi.UplinkAccessResult>();
    result.ref.access = _ptr;
    result.ref.error = nullptr;
    nativeBindings.uplink_free_access_result(result.ref);
    calloc.free(result);
  }
}

// ---------------------------------------------------------------------------
// Internal helpers
// ---------------------------------------------------------------------------

Pointer<ffi.UplinkConfig> _buildNativeConfig(UplinkConfig config) {
  final nativeConfig = calloc<ffi.UplinkConfig>();
  nativeConfig.ref.user_agent =
      config.userAgent != null ? toNativeUtf8(config.userAgent!) : nullptr;
  nativeConfig.ref.dial_timeout_milliseconds =
      config.dialTimeoutMilliseconds;
  nativeConfig.ref.temp_directory =
      config.tempDirectory != null
          ? toNativeUtf8(config.tempDirectory!)
          : nullptr;
  return nativeConfig;
}

void _freeNativeConfig(Pointer<ffi.UplinkConfig> nativeConfig) {
  if (nativeConfig.ref.user_agent != nullptr) {
    malloc.free(nativeConfig.ref.user_agent);
  }
  if (nativeConfig.ref.temp_directory != nullptr) {
    malloc.free(nativeConfig.ref.temp_directory);
  }
  calloc.free(nativeConfig);
}
