import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:storj_uplink/storj_uplink.dart';

/// Integration tests that require:
/// 1. The uplink-c native library to be built and available
/// 2. A valid STORJ_ACCESS_GRANT environment variable
///
/// Run with:
///   export LD_LIBRARY_PATH=linux/lib:$LD_LIBRARY_PATH
///   flutter test test/integration_test.dart
void main() {
  final accessGrant = Platform.environment['STORJ_ACCESS_GRANT'];

  if (accessGrant == null || accessGrant.isEmpty) {
    test('STORJ_ACCESS_GRANT not set — skipping integration tests', () {
      // ignore: avoid_print
      print('Set STORJ_ACCESS_GRANT to run integration tests.');
    });
    return;
  }

  const testBucket = 'dart-sdk-integration-test';
  const testKey = 'test-object.txt';
  const testContent = 'Hello from Dart SDK integration test!';

  late Access access;
  late Project project;

  setUpAll(() {
    access = Uplink.parseAccess(accessGrant);
    project = access.openProject();
  });

  tearDownAll(() {
    project.close();
    access.dispose();
  });

  test('parse access grant and get satellite address', () {
    final addr = access.satelliteAddress;
    expect(addr, isNotEmpty);
    // ignore: avoid_print
    print('Satellite: $addr');
  });

  test('serialize and re-parse access grant', () {
    final serialized = access.serialize();
    expect(serialized, isNotEmpty);

    final reparsed = Uplink.parseAccess(serialized);
    expect(reparsed.satelliteAddress, equals(access.satelliteAddress));
    reparsed.dispose();
  });

  test('create bucket', () {
    final bucket = project.ensureBucket(testBucket);
    expect(bucket.name, equals(testBucket));
  });

  test('list buckets includes test bucket', () {
    final buckets = project.listBuckets();
    final names = buckets.map((b) => b.name).toList();
    expect(names, contains(testBucket));
  });

  test('stat bucket', () {
    final bucket = project.statBucket(testBucket);
    expect(bucket.name, equals(testBucket));
  });

  test('upload object', () {
    final data = Uint8List.fromList(utf8.encode(testContent));
    project.uploadBytes(testBucket, testKey, data);
  });

  test('stat object', () {
    final obj = project.statObject(testBucket, testKey);
    expect(obj.key, equals(testKey));
    expect(obj.system.contentLength, equals(utf8.encode(testContent).length));
  });

  test('download object', () {
    final bytes = project.downloadBytes(testBucket, testKey);
    final content = utf8.decode(bytes);
    expect(content, equals(testContent));
  });

  test('list objects includes test object', () {
    final objects = project.listObjects(testBucket,
        options: ListObjectsOptions(recursive: true));
    final keys = objects.map((o) => o.key).toList();
    expect(keys, contains(testKey));
  });

  test('copy object', () {
    project.copyObject(testBucket, testKey, testBucket, 'test-copy.txt');
    final obj = project.statObject(testBucket, 'test-copy.txt');
    expect(obj.key, equals('test-copy.txt'));
  });

  test('move object', () {
    project.moveObject(testBucket, 'test-copy.txt', testBucket, 'test-moved.txt');
    final obj = project.statObject(testBucket, 'test-moved.txt');
    expect(obj.key, equals('test-moved.txt'));
  });

  test('streaming upload and download', () {
    final upload = project.uploadObject(testBucket, 'stream-test.bin');
    final chunk1 = Uint8List.fromList(List.filled(1024, 0xAA));
    final chunk2 = Uint8List.fromList(List.filled(1024, 0xBB));
    upload.write(chunk1);
    upload.write(chunk2);
    upload.commit();

    final download = project.downloadObject(testBucket, 'stream-test.bin');
    final all = download.readAll();
    download.close();
    expect(all.length, equals(2048));
    expect(all[0], equals(0xAA));
    expect(all[1024], equals(0xBB));
  });

  test('custom metadata', () {
    final upload = project.uploadObject(testBucket, 'meta-test.txt');
    upload.writeAll(Uint8List.fromList(utf8.encode('metadata test')));
    upload.setCustomMetadata({
      'content-type': 'text/plain',
      'x-custom': 'test-value',
    });
    upload.commit();

    final obj = project.statObject(testBucket, 'meta-test.txt');
    expect(obj.custom['content-type'], equals('text/plain'));
    expect(obj.custom['x-custom'], equals('test-value'));
  });

  test('access sharing with read-only permission', () {
    final shared = access.share(
      Permission.readOnly(),
      [SharePrefix(bucket: testBucket, prefix: '')],
    );
    final serialized = shared.serialize();
    expect(serialized, isNotEmpty);

    // Verify the shared access can read
    final sharedAccess = Uplink.parseAccess(serialized);
    final sharedProject = sharedAccess.openProject();
    final bytes = sharedProject.downloadBytes(testBucket, testKey);
    expect(utf8.decode(bytes), equals(testContent));
    sharedProject.close();
    sharedAccess.dispose();
    shared.dispose();
  });

  test('delete objects', () {
    project.deleteObject(testBucket, testKey);
    project.deleteObject(testBucket, 'test-moved.txt');
    project.deleteObject(testBucket, 'stream-test.bin');
    project.deleteObject(testBucket, 'meta-test.txt');

    expect(
      () => project.statObject(testBucket, testKey),
      throwsA(isA<ObjectNotFoundException>()),
    );
  });

  test('delete bucket', () {
    project.deleteBucket(testBucket);

    expect(
      () => project.statBucket(testBucket),
      throwsA(isA<BucketNotFoundException>()),
    );
  });
}
