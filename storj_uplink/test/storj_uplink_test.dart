import 'package:flutter_test/flutter_test.dart';
import 'package:storj_uplink/storj_uplink.dart';

void main() {
  group('StorjException', () {
    test('creates typed exceptions from error codes', () {
      expect(
        createStorjException(0x02, 'internal'),
        isA<InternalException>(),
      );
      expect(
        createStorjException(0x03, 'canceled'),
        isA<CanceledException>(),
      );
      expect(
        createStorjException(0x04, 'invalid handle'),
        isA<InvalidHandleException>(),
      );
      expect(
        createStorjException(0x05, 'rate limit'),
        isA<TooManyRequestsException>(),
      );
      expect(
        createStorjException(0x06, 'bandwidth'),
        isA<BandwidthLimitExceededException>(),
      );
      expect(
        createStorjException(0x07, 'storage'),
        isA<StorageLimitExceededException>(),
      );
      expect(
        createStorjException(0x08, 'segments'),
        isA<SegmentsLimitExceededException>(),
      );
      expect(
        createStorjException(0x09, 'denied'),
        isA<PermissionDeniedException>(),
      );
      expect(
        createStorjException(0x10, 'invalid name'),
        isA<BucketNameInvalidException>(),
      );
      expect(
        createStorjException(0x11, 'exists'),
        isA<BucketAlreadyExistsException>(),
      );
      expect(
        createStorjException(0x12, 'not empty'),
        isA<BucketNotEmptyException>(),
      );
      expect(
        createStorjException(0x13, 'not found'),
        isA<BucketNotFoundException>(),
      );
      expect(
        createStorjException(0x20, 'invalid key'),
        isA<ObjectKeyInvalidException>(),
      );
      expect(
        createStorjException(0x21, 'not found'),
        isA<ObjectNotFoundException>(),
      );
      expect(
        createStorjException(0x22, 'done'),
        isA<UploadDoneException>(),
      );
      expect(
        createStorjException(0x30, 'dial'),
        isA<EdgeAuthDialFailedException>(),
      );
      expect(
        createStorjException(0x31, 'register'),
        isA<EdgeRegisterAccessFailedException>(),
      );
    });

    test('unknown code returns base StorjException', () {
      final e = createStorjException(0xFF, 'unknown');
      expect(e, isA<StorjException>());
      expect(e.code, 0xFF);
      expect(e.message, 'unknown');
    });

    test('toString includes code and message', () {
      final e = StorjException(42, 'test message');
      expect(e.toString(), 'StorjException(42): test message');
    });
  });

  group('Permission', () {
    test('full constructor sets all flags', () {
      const p = Permission.full();
      expect(p.allowDownload, true);
      expect(p.allowUpload, true);
      expect(p.allowList, true);
      expect(p.allowDelete, true);
    });

    test('readOnly only allows download and list', () {
      const p = Permission.readOnly();
      expect(p.allowDownload, true);
      expect(p.allowUpload, false);
      expect(p.allowList, true);
      expect(p.allowDelete, false);
    });

    test('writeOnly only allows upload', () {
      const p = Permission.writeOnly();
      expect(p.allowDownload, false);
      expect(p.allowUpload, true);
      expect(p.allowList, false);
      expect(p.allowDelete, false);
    });
  });

  group('Bucket', () {
    test('equality based on name and created', () {
      final t = DateTime(2026, 1, 1);
      final a = Bucket(name: 'test', created: t);
      final b = Bucket(name: 'test', created: t);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('toString includes name', () {
      final b = Bucket(name: 'my-bucket', created: DateTime(2026));
      expect(b.toString(), contains('my-bucket'));
    });
  });

  group('StorjObject', () {
    test('equality based on key and isPrefix', () {
      final sys = SystemMetadata(
        created: DateTime(2026),
        contentLength: 0,
      );
      final a = StorjObject(key: 'a.txt', isPrefix: false, system: sys);
      final b = StorjObject(key: 'a.txt', isPrefix: false, system: sys);
      expect(a, equals(b));
    });
  });

  group('SharePrefix', () {
    test('default prefix is empty', () {
      const sp = SharePrefix(bucket: 'my-bucket');
      expect(sp.prefix, '');
      expect(sp.bucket, 'my-bucket');
    });
  });

  group('ListObjectsOptions', () {
    test('defaults are sensible', () {
      const opts = ListObjectsOptions();
      expect(opts.prefix, isNull);
      expect(opts.cursor, isNull);
      expect(opts.recursive, false);
      expect(opts.includeSystemMetadata, true);
      expect(opts.includeCustomMetadata, false);
    });
  });

  group('DownloadOptions', () {
    test('defaults read from start to end', () {
      const opts = DownloadOptions();
      expect(opts.offset, 0);
      expect(opts.length, -1);
    });
  });

  group('UplinkConfig', () {
    test('defaults', () {
      const config = UplinkConfig();
      expect(config.userAgent, isNull);
      expect(config.dialTimeoutMilliseconds, 0);
      expect(config.tempDirectory, isNull);
    });
  });

  group('EdgeConfig', () {
    test('creates with required fields', () {
      const config = EdgeConfig(
        authServiceAddress: 'auth.us1.storjshare.io:7777',
      );
      expect(config.authServiceAddress, 'auth.us1.storjshare.io:7777');
      expect(config.certificatePem, isNull);
      expect(config.insecureUnencryptedConnection, false);
    });
  });

  // Integration tests that require the native library and a real access grant
  // are left as a separate test suite. See example/integration_test/ for
  // end-to-end tests.
}
