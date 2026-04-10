# storj_uplink

Flutter FFI bindings for the [Storj uplink-c](https://github.com/storj/uplink-c) library. Provides idiomatic Dart access to Storj's decentralized cloud storage network with end-to-end encryption.

## Features

- Full Dart FFI bindings for the Storj uplink-c library
- High-level, idiomatic Dart API (`Uplink`, `Access`, `Project`, `Upload`, `Download`)
- Bucket CRUD operations (create, ensure, stat, delete, list)
- Object CRUD operations (upload, download, stat, delete, list)
- Streaming upload and download with `Uint8List` chunks
- Object copy and move operations
- Multipart upload support for large files
- Access grant sharing with fine-grained permissions
- Custom metadata on objects
- Edge service integration for S3-compatible gateway credentials
- Strong error mapping from C error codes to typed Dart exceptions
- Platform support: Android, iOS, macOS, Linux, Windows

## Prerequisites

This package requires the pre-built `uplink-c` native library for your target platform(s). Build it from the [uplink-c repository](https://github.com/storj/uplink-c):

```bash
# Clone the repository
git clone https://github.com/storj/uplink-c.git
cd uplink-c

# Build (requires Go 1.18+)
make build

# The library will be in .build/
# - Linux: .build/uplink/libuplink.so
# - macOS: .build/uplink/libuplink.dylib
# - Windows: .build/uplink/uplink.dll
```

### Platform setup

**Android:** Place `.so` files in `android/src/main/jniLibs/<abi>/libuplink.so` for each ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`, `x86`).

**iOS/macOS:** Build an `uplink.xcframework` and place it in `ios/Frameworks/` or `macos/Frameworks/`.

**Linux:** Place `libuplink.so` in `linux/lib/` or install system-wide.

**Windows:** Place `uplink.dll` in `windows/lib/`.

## Installation

```yaml
dependencies:
  storj_uplink:
    git:
      url: https://github.com/storj/uplink-flutter.git
      path: storj_uplink
```

## Quick start

```dart
import 'dart:convert';
import 'package:storj_uplink/storj_uplink.dart';

void main() {
  // Parse an access grant (get one from the Storj satellite console)
  final access = Uplink.parseAccess('your-serialized-access-grant');

  // Or request one programmatically
  // final access = Uplink.requestAccess(
  //   satelliteAddress: 'us1.storj.io:7777',
  //   apiKey: 'your-api-key',
  //   passphrase: 'your-encryption-passphrase',
  // );

  // Open a project
  final project = access.openProject();

  try {
    // Create a bucket
    project.ensureBucket('my-bucket');

    // Upload data
    final data = utf8.encode('Hello, Storj!');
    final upload = project.uploadObject('my-bucket', 'greeting.txt');
    upload.writeAll(Uint8List.fromList(data));
    upload.commit();

    // Download data
    final download = project.downloadObject('my-bucket', 'greeting.txt');
    final bytes = download.readAll();
    download.close();
    print(utf8.decode(bytes)); // Hello, Storj!

    // List objects
    final objects = project.listObjects('my-bucket',
      options: ListObjectsOptions(recursive: true),
    );
    for (final obj in objects) {
      print('${obj.key} (${obj.system.contentLength} bytes)');
    }

    // List buckets
    final buckets = project.listBuckets();
    for (final bucket in buckets) {
      print(bucket.name);
    }
  } finally {
    project.close();
    access.dispose();
  }
}
```

## API Reference

### Uplink (entry point)

| Method | Description |
|--------|-------------|
| `Uplink.parseAccess(String)` | Parse a serialized access grant |
| `Uplink.requestAccess(...)` | Request a new access grant from a satellite |
| `Uplink.openProject(access)` | Open a project |
| `Uplink.deriveEncryptionKey(passphrase, salt)` | Derive an encryption key |

### Access

| Method | Description |
|--------|-------------|
| `access.openProject()` | Open a project with this access grant |
| `access.serialize()` | Serialize the access grant to a string |
| `access.satelliteAddress` | Get the satellite address |
| `access.share(permission, prefixes)` | Create a restricted access grant |
| `access.overrideEncryptionKey(...)` | Override encryption key for a path |
| `access.dispose()` | Release native resources |

### Project

| Method | Description |
|--------|-------------|
| `project.createBucket(name)` | Create a new bucket |
| `project.ensureBucket(name)` | Create a bucket if it doesn't exist |
| `project.statBucket(name)` | Get bucket info |
| `project.deleteBucket(name)` | Delete an empty bucket |
| `project.deleteBucketWithObjects(name)` | Delete a bucket and all its objects |
| `project.listBuckets()` | List all buckets |
| `project.uploadObject(bucket, key)` | Start an upload |
| `project.downloadObject(bucket, key)` | Start a download |
| `project.uploadBytes(bucket, key, data)` | Upload bytes in one call |
| `project.downloadBytes(bucket, key)` | Download all bytes in one call |
| `project.statObject(bucket, key)` | Get object info |
| `project.deleteObject(bucket, key)` | Delete an object |
| `project.listObjects(bucket)` | List objects in a bucket |
| `project.copyObject(...)` | Copy an object |
| `project.moveObject(...)` | Move/rename an object |
| `project.beginUpload(...)` | Start a multipart upload |
| `project.uploadPart(...)` | Upload a part |
| `project.commitUpload(...)` | Commit a multipart upload |
| `project.abortUpload(...)` | Abort a multipart upload |
| `project.revokeAccess(access)` | Revoke an access grant |
| `project.close()` | Close the project |

### Upload

| Method | Description |
|--------|-------------|
| `upload.write(data)` | Write a chunk of bytes |
| `upload.writeAll(data)` | Write all bytes |
| `upload.setCustomMetadata(map)` | Set custom metadata |
| `upload.info` | Get upload info |
| `upload.commit()` | Finalize the upload |
| `upload.abort()` | Cancel the upload |

### Download

| Method | Description |
|--------|-------------|
| `download.read(length)` | Read up to N bytes |
| `download.readAll()` | Read all remaining bytes |
| `download.asStream()` | Get a Stream of byte chunks |
| `download.info` | Get object info |
| `download.close()` | Close the download |

## Error handling

All Storj errors are mapped to typed Dart exceptions extending `StorjException`:

```dart
try {
  project.statBucket('nonexistent');
} on BucketNotFoundException catch (e) {
  print('Bucket not found: ${e.message}');
} on StorjException catch (e) {
  print('Storj error ${e.code}: ${e.message}');
}
```

Exception hierarchy:
- `StorjException` (base)
  - `InternalException`
  - `CanceledException`
  - `InvalidHandleException`
  - `TooManyRequestsException`
  - `BandwidthLimitExceededException`
  - `StorageLimitExceededException`
  - `SegmentsLimitExceededException`
  - `PermissionDeniedException`
  - `BucketNameInvalidException`
  - `BucketAlreadyExistsException`
  - `BucketNotEmptyException`
  - `BucketNotFoundException`
  - `ObjectKeyInvalidException`
  - `ObjectNotFoundException`
  - `UploadDoneException`
  - `EdgeAuthDialFailedException`
  - `EdgeRegisterAccessFailedException`

## Access sharing

```dart
// Create a read-only access grant restricted to a specific bucket and prefix
final sharedAccess = access.share(
  Permission.readOnly(),
  [SharePrefix(bucket: 'photos', prefix: '2024/')],
);

// Serialize and share with another user
final token = sharedAccess.serialize();
sharedAccess.dispose();
```

## Edge services (S3 gateway)

```dart
final credentials = Edge.registerAccess(
  EdgeConfig(authServiceAddress: 'auth.us1.storjshare.io:7777'),
  access,
  isPublic: true,
);

print('Access Key: ${credentials.accessKeyId}');
print('Secret Key: ${credentials.secretKey}');
print('Endpoint: ${credentials.endpoint}');
```

## License

MIT License - see [LICENSE](LICENSE) for details.
