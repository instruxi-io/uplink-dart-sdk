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

## Getting Started

### 1. Get a Storj Account

Sign up at [storj.io](https://www.storj.io/) and create an access grant from the satellite console. You'll need either:
- A **serialized access grant** string, or
- A **satellite address**, **API key**, and **encryption passphrase**

### 2. Build the Native Library

This package requires the pre-built `uplink-c` native library for your target platform. You must have **Go 1.18+** installed.

```bash
git clone https://github.com/storj/uplink-c.git
cd uplink-c
make build
```

The compiled library will be in `.build/uplink/`:
- **Linux:** `libuplink.so`
- **macOS:** `libuplink.dylib`
- **Windows:** `uplink.dll`

### 3. Install the Native Library

Place the compiled library where the plugin can find it:

| Platform | Location | Notes |
|----------|----------|-------|
| **Linux** | `linux/lib/libuplink.so` or install to `/usr/lib/` | Ensure `LD_LIBRARY_PATH` includes the directory |
| **macOS** | `macos/Frameworks/` | Build as `uplink.xcframework` for best results |
| **Windows** | `windows/lib/uplink.dll` | Must be in the DLL search path |
| **Android** | `android/src/main/jniLibs/<abi>/libuplink.so` | Build for each ABI: `arm64-v8a`, `armeabi-v7a`, `x86_64`, `x86` |
| **iOS** | `ios/Frameworks/` | Build as `uplink.xcframework` |

### 4. Add the Dependency

Add `storj_uplink` to your `pubspec.yaml`:

```yaml
dependencies:
  storj_uplink:
    git:
      url: https://github.com/instruxi-io/uplink-dart-sdk.git
      path: storj_uplink
```

Then run:

```bash
flutter pub get
```

### 5. Import and Use

```dart
import 'package:storj_uplink/storj_uplink.dart';
```

## Usage

### Parse an Access Grant and Open a Project

```dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:storj_uplink/storj_uplink.dart';

void main() {
  final access = Uplink.parseAccess('your-serialized-access-grant');
  final project = access.openProject();

  try {
    // ... use the project
  } finally {
    project.close();
    access.dispose();
  }
}
```

Or request access programmatically:

```dart
final access = Uplink.requestAccess(
  satelliteAddress: 'us1.storj.io:7777',
  apiKey: 'your-api-key',
  passphrase: 'your-encryption-passphrase',
);
```

### Create a Bucket

```dart
project.ensureBucket('my-bucket');
```

### Upload a File

```dart
// Simple one-shot upload
final data = utf8.encode('Hello, Storj!');
project.uploadBytes('my-bucket', 'greeting.txt', Uint8List.fromList(data));

// Streaming upload with chunked writes
final upload = project.uploadObject('my-bucket', 'large-file.bin');
upload.write(chunk1);
upload.write(chunk2);
upload.setCustomMetadata({'content-type': 'application/octet-stream'});
upload.commit();
```

### Download a File

```dart
// Simple one-shot download
final bytes = project.downloadBytes('my-bucket', 'greeting.txt');
print(utf8.decode(bytes));

// Streaming download
final download = project.downloadObject('my-bucket', 'large-file.bin');
final stream = download.asStream();
await for (final chunk in stream) {
  // process chunk
}
download.close();
```

### List Buckets and Objects

```dart
// List all buckets
final buckets = project.listBuckets();
for (final bucket in buckets) {
  print(bucket.name);
}

// List objects in a bucket
final objects = project.listObjects('my-bucket',
  options: ListObjectsOptions(recursive: true),
);
for (final obj in objects) {
  print('${obj.key} (${obj.system.contentLength} bytes)');
}
```

### Copy and Move Objects

```dart
project.copyObject('src-bucket', 'file.txt', 'dst-bucket', 'file-copy.txt');
project.moveObject('src-bucket', 'old-name.txt', 'src-bucket', 'new-name.txt');
```

### Delete Buckets and Objects

```dart
project.deleteObject('my-bucket', 'greeting.txt');
project.deleteBucket('my-bucket');           // bucket must be empty
project.deleteBucketWithObjects('my-bucket'); // deletes everything inside
```

### Multipart Upload (Large Files)

```dart
final info = project.beginUpload('my-bucket', 'large-file.zip');

final part1 = project.uploadPart('my-bucket', 'large-file.zip', info.uploadId, 1);
part1.write(chunk1);
part1.commit();

final part2 = project.uploadPart('my-bucket', 'large-file.zip', info.uploadId, 2);
part2.write(chunk2);
part2.commit();

project.commitUpload('my-bucket', 'large-file.zip', info.uploadId);
```

### Access Sharing

Create restricted access grants with fine-grained permissions:

```dart
// Read-only access to a specific prefix
final sharedAccess = access.share(
  Permission.readOnly(),
  [SharePrefix(bucket: 'photos', prefix: '2024/')],
);

// Serialize and share with another user
final token = sharedAccess.serialize();
print(token);
sharedAccess.dispose();
```

### Edge Services (S3 Gateway)

Generate S3-compatible credentials:

```dart
final credentials = Edge.registerAccess(
  EdgeConfig(authServiceAddress: 'auth.us1.storjshare.io:7777'),
  access,
  isPublic: true,
);

print('Access Key: ${credentials.accessKeyId}');
print('Secret Key: ${credentials.secretKey}');
print('Endpoint:   ${credentials.endpoint}');
```

### Resource Helpers

Use `withProject` / `withAccess` for automatic cleanup:

```dart
final result = withAccess('your-access-grant', (access) {
  return withProject(access, (project) {
    return project.listBuckets().map((b) => b.name).toList();
  });
});
```

Async variants are also available:

```dart
final result = await withAccessAsync('your-access-grant', (access) async {
  return await withProjectAsync(access, (project) async {
    // async operations
  });
});
```

## Error Handling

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

## Running the Example App

```bash
cd storj_uplink/example
flutter pub get
flutter run -d linux   # or macos, windows, etc.
```

The example app provides a file browser UI where you can enter your access grant, browse buckets, upload/download files, and view object details.

## Project Structure

```
storj_uplink/
  lib/
    storj_uplink.dart          # Public API exports
    src/
      uplink.dart              # Uplink entry point
      access.dart              # Access grant management
      project.dart             # Project handle
      project_buckets.dart     # Bucket operations
      project_objects.dart     # Object operations
      project_transfer.dart    # Upload/download helpers
      project_multipart.dart   # Multipart upload
      upload.dart              # Upload handle
      download.dart            # Download handle
      bucket.dart              # Bucket model
      object.dart              # Object model + list options
      permission.dart          # Permissions and share prefixes
      encryption.dart          # Encryption key derivation
      edge.dart                # Edge/S3 gateway credentials
      config.dart              # Uplink configuration
      metadata.dart            # System and custom metadata
      exceptions.dart          # Typed exception hierarchy
      resource_helpers.dart    # withAccess / withProject helpers
      ffi/                     # Low-level FFI bindings and types
  example/                     # Flutter example app
  android/                     # Android platform plugin
  ios/                         # iOS platform plugin
  macos/                       # macOS platform plugin
  linux/                       # Linux platform plugin
  windows/                     # Windows platform plugin
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Make your changes
4. Run the analyzer: `dart analyze`
5. Run tests: `flutter test`
6. Commit and push
7. Open a pull request

## License

MIT License - see [LICENSE](LICENSE) for details.
