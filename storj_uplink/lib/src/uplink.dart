import 'dart:typed_data';

import 'access.dart';
import 'config.dart';
import 'encryption.dart';
import 'project.dart';

/// Top-level entry point for the Storj uplink SDK.
///
/// Provides static convenience methods for common operations.
///
/// ```dart
/// // Parse an existing access grant
/// final access = Uplink.parseAccess('your-serialized-access-grant');
///
/// // Or request one from the satellite
/// final access = Uplink.requestAccess(
///   satelliteAddress: 'us1.storj.io:7777',
///   apiKey: 'your-api-key',
///   passphrase: 'your-encryption-passphrase',
/// );
///
/// // Open a project
/// final project = access.openProject();
/// try {
///   // Work with buckets and objects
///   project.ensureBucket('my-bucket');
///   project.uploadBytes('my-bucket', 'hello.txt', utf8.encode('Hello!'));
///   final data = project.downloadBytes('my-bucket', 'hello.txt');
/// } finally {
///   project.close();
/// }
/// access.dispose();
/// ```
class Uplink {
  Uplink._();

  /// Parses a serialized access grant string.
  static Access parseAccess(String accessString) {
    return Access.parse(accessString);
  }

  /// Requests a new access grant from a satellite.
  static Access requestAccess({
    required String satelliteAddress,
    required String apiKey,
    required String passphrase,
    UplinkConfig? config,
  }) {
    if (config != null) {
      return Access.configRequestAccessWithPassphrase(
        config,
        satelliteAddress,
        apiKey,
        passphrase,
      );
    }
    return Access.requestAccessWithPassphrase(
      satelliteAddress,
      apiKey,
      passphrase,
    );
  }

  /// Opens a project using an access grant and optional config.
  static Project openProject(Access access, {UplinkConfig? config}) {
    if (config != null) {
      return access.configOpenProject(config);
    }
    return access.openProject();
  }

  /// Derives an encryption key from a passphrase and salt.
  static EncryptionKey deriveEncryptionKey(
    String passphrase,
    Uint8List salt,
  ) {
    return EncryptionKey.derive(passphrase, salt);
  }
}
