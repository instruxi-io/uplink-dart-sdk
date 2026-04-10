import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'ffi/types.dart' as ffi;
import 'access.dart';
import 'exceptions.dart';
import 'native_helper.dart';

/// Configuration for connecting to Storj edge services (S3 gateway).
class EdgeConfig {
  const EdgeConfig({
    required this.authServiceAddress,
    this.certificatePem,
    this.insecureUnencryptedConnection = false,
  });

  /// DRPC server address, e.g. `auth.us1.storjshare.io:7777`.
  final String authServiceAddress;

  /// Optional root certificate(s) in PEM format for the auth service.
  final String? certificatePem;

  /// Whether to use an unencrypted connection (for testing only).
  final bool insecureUnencryptedConnection;
}

/// S3-compatible gateway credentials.
class EdgeCredentials {
  const EdgeCredentials({
    required this.accessKeyId,
    required this.secretKey,
    required this.endpoint,
  });

  /// The S3-compatible access key ID.
  final String accessKeyId;

  /// The S3-compatible secret key.
  final String secretKey;

  /// Base URL of the S3 gateway endpoint.
  final String endpoint;

  @override
  String toString() => 'EdgeCredentials(accessKeyId: $accessKeyId, '
      'secretKey: *****, endpoint: $endpoint)';
}

/// Provides access to Storj edge services.
class Edge {
  Edge._();

  /// Registers an access grant with the auth service and returns S3 gateway
  /// credentials.
  static EdgeCredentials registerAccess(
    EdgeConfig config,
    Access access, {
    bool isPublic = false,
  }) {
    final nativeConfig = calloc<ffi.EdgeConfig>();
    final authAddr = toNativeUtf8(config.authServiceAddress);
    nativeConfig.ref.auth_service_address = authAddr;

    Pointer<Utf8>? certPem;
    if (config.certificatePem != null) {
      certPem = toNativeUtf8(config.certificatePem!);
      nativeConfig.ref.certificate_pem = certPem;
    } else {
      nativeConfig.ref.certificate_pem = nullptr;
    }
    nativeConfig.ref.insecure_unencrypted_connection =
        config.insecureUnencryptedConnection;

    final nativeOptions = calloc<ffi.EdgeRegisterAccessOptions>();
    nativeOptions.ref.is_public = isPublic;

    try {
      final result = nativeBindings.edge_register_access(
        nativeConfig.ref,
        access.nativePtr,
        nativeOptions,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.edge_free_credentials_result(result);
        throw createStorjException(code, message);
      }
      final creds = result.credentials.ref;
      final credentials = EdgeCredentials(
        accessKeyId: creds.access_key_id.toDartString(),
        secretKey: creds.secret_key.toDartString(),
        endpoint: creds.endpoint.toDartString(),
      );
      nativeBindings.edge_free_credentials_result(result);
      return credentials;
    } finally {
      malloc.free(authAddr);
      if (certPem != null) malloc.free(certPem);
      calloc.free(nativeOptions);
      calloc.free(nativeConfig);
    }
  }

  /// Constructs a share URL from a base URL, access key, bucket, and key.
  static String joinShareUrl(
    String baseUrl,
    String accessKeyId,
    String bucket,
    String key, {
    bool raw = false,
  }) {
    final nativeBase = toNativeUtf8(baseUrl);
    final nativeAccess = toNativeUtf8(accessKeyId);
    final nativeBucket = toNativeUtf8(bucket);
    final nativeKey = toNativeUtf8(key);
    final nativeOptions = calloc<ffi.EdgeShareURLOptions>();
    nativeOptions.ref.raw = raw;

    try {
      final result = nativeBindings.edge_join_share_url(
        nativeBase,
        nativeAccess,
        nativeBucket,
        nativeKey,
        nativeOptions,
      );
      if (result.error != nullptr) {
        final code = result.error.ref.code;
        final message = result.error.ref.message.toDartString();
        nativeBindings.uplink_free_string_result(result);
        throw createStorjException(code, message);
      }
      final url = result.string.toDartString();
      nativeBindings.uplink_free_string_result(result);
      return url;
    } finally {
      malloc.free(nativeBase);
      malloc.free(nativeAccess);
      malloc.free(nativeBucket);
      malloc.free(nativeKey);
      calloc.free(nativeOptions);
    }
  }
}
