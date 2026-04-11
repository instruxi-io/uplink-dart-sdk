import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:storj_uplink/storj_uplink.dart';

/// Computed statistics for a bucket.
class BucketStats {
  const BucketStats({
    required this.objectCount,
    required this.totalBytes,
    required this.created,
  });

  final int objectCount;
  final int totalBytes;
  final DateTime created;

  String get formattedSize {
    if (totalBytes < 1024) return '$totalBytes B';
    if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(2)} KB';
    }
    if (totalBytes < 1024 * 1024 * 1024) {
      return '${(totalBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(totalBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

/// Manages Storj connection state and operations, notifying listeners on change.
class StorjService extends ChangeNotifier {
  Access? _access;
  Project? _project;
  bool _isConnected = false;
  bool _isLoading = false;

  List<Bucket> buckets = [];
  String? currentBucket;
  String currentPrefix = '';
  List<StorjObject> currentItems = [];
  StorjObject? selectedObject;

  final logs = <String>[];

  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;
  Access? get access => _access;

  List<String> get pathSegments {
    if (currentPrefix.isEmpty) return [];
    final trimmed = currentPrefix.endsWith('/')
        ? currentPrefix.substring(0, currentPrefix.length - 1)
        : currentPrefix;
    return trimmed.split('/');
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void log(String message) {
    logs.add(
        '[${DateTime.now().toIso8601String().substring(11, 19)}] $message');
    notifyListeners();
  }

  // -- Connection -----------------------------------------------------------

  void connect(String accessGrant) {
    if (accessGrant.isEmpty) {
      log('ERROR: Please enter an access grant');
      return;
    }
    _setLoading(true);
    try {
      _access = Uplink.parseAccess(accessGrant);
      log('Access parsed  Satellite: ${_access!.satelliteAddress}');
      _project = _access!.openProject();
      log('Project opened');
      _isConnected = true;
      notifyListeners();
      refreshBuckets();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
      _setLoading(false);
    } catch (e) {
      log('ERROR: $e');
      _setLoading(false);
    }
  }

  void disconnect() {
    _project?.close();
    _access?.dispose();
    _project = null;
    _access = null;
    _isConnected = false;
    buckets = [];
    currentBucket = null;
    currentPrefix = '';
    currentItems = [];
    selectedObject = null;
    log('Disconnected');
    notifyListeners();
  }

  // -- Buckets --------------------------------------------------------------

  void refreshBuckets() {
    if (_project == null) return;
    _setLoading(true);
    try {
      buckets = _project!.listBuckets();
      log('Found ${buckets.length} bucket(s)');
    } on StorjException catch (e) {
      log('ERROR listing buckets: ${e.message}');
    }
    _setLoading(false);
  }

  void selectBucket(String name) {
    currentBucket = name;
    currentPrefix = '';
    selectedObject = null;
    notifyListeners();
    refreshObjects();
  }

  void createBucket(String name) {
    if (name.isEmpty) return;
    try {
      _project!.ensureBucket(name);
      log('Bucket "$name" created');
      refreshBuckets();
      selectBucket(name);
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  void deleteBucket(String name) {
    try {
      _project!.deleteBucketWithObjects(name);
      log('Bucket "$name" deleted');
      if (currentBucket == name) {
        currentBucket = null;
        currentPrefix = '';
        currentItems = [];
        selectedObject = null;
      }
      refreshBuckets();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  /// Computes stats for a bucket by listing all objects recursively.
  BucketStats? getBucketStats(String name) {
    if (_project == null) return null;
    try {
      final bucket = _project!.statBucket(name);
      final objects = _project!.listObjects(
        name,
        options: const ListObjectsOptions(
          recursive: true,
          includeSystemMetadata: true,
        ),
      );
      var totalBytes = 0;
      for (final obj in objects) {
        totalBytes += obj.system.contentLength;
      }
      return BucketStats(
        objectCount: objects.length,
        totalBytes: totalBytes,
        created: bucket.created,
      );
    } on StorjException catch (e) {
      log('ERROR getting bucket stats: ${e.message}');
      return null;
    }
  }

  // -- Objects / Navigation -------------------------------------------------

  void refreshObjects() {
    if (_project == null || currentBucket == null) return;
    _setLoading(true);
    try {
      currentItems = _project!.listObjects(
        currentBucket!,
        options: ListObjectsOptions(
          prefix: currentPrefix.isEmpty ? null : currentPrefix,
          recursive: false,
          includeSystemMetadata: true,
          includeCustomMetadata: true,
        ),
      );
      log('$currentBucket/$currentPrefix : ${currentItems.length} items');
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
    selectedObject = null;
    _setLoading(false);
  }

  void navigateInto(String prefix) {
    currentPrefix = prefix;
    selectedObject = null;
    notifyListeners();
    refreshObjects();
  }

  void navigateUp() {
    if (currentPrefix.isEmpty) {
      currentBucket = null;
      currentItems = [];
      selectedObject = null;
      notifyListeners();
      return;
    }
    final trimmed = currentPrefix.endsWith('/')
        ? currentPrefix.substring(0, currentPrefix.length - 1)
        : currentPrefix;
    final lastSlash = trimmed.lastIndexOf('/');
    currentPrefix = lastSlash < 0 ? '' : trimmed.substring(0, lastSlash + 1);
    selectedObject = null;
    notifyListeners();
    refreshObjects();
  }

  void navigateToBreadcrumb(int index) {
    if (index < 0) {
      currentPrefix = '';
      selectedObject = null;
      notifyListeners();
      refreshObjects();
      return;
    }
    final segments = pathSegments;
    currentPrefix = '${segments.sublist(0, index + 1).join('/')}/';
    selectedObject = null;
    notifyListeners();
    refreshObjects();
  }

  void selectObject(StorjObject obj) {
    selectedObject = obj;
    notifyListeners();
  }

  // -- File operations ------------------------------------------------------

  void uploadFile(String name, String content) {
    if (currentBucket == null || name.isEmpty) return;
    final key = '$currentPrefix$name';
    final data = utf8.encode(content);
    try {
      final upload = _project!.uploadObject(currentBucket!, key);
      try {
        upload.writeAll(Uint8List.fromList(data));
        upload.commit();
      } catch (_) {
        try { upload.abort(); } catch (_) {}
        rethrow;
      }
      log('Uploaded "$key" (${data.length} bytes)');
      refreshObjects();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  void createFolder(String name) {
    if (currentBucket == null || name.isEmpty) return;
    final key = '$currentPrefix$name/.storj_placeholder';
    try {
      final upload = _project!.uploadObject(currentBucket!, key);
      try {
        upload.writeAll(Uint8List(0));
        upload.commit();
      } catch (_) {
        try { upload.abort(); } catch (_) {}
        rethrow;
      }
      log('Folder "$name/" created');
      refreshObjects();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  Uint8List? downloadFile(StorjObject obj) {
    if (currentBucket == null || obj.isPrefix) return null;
    try {
      final download = _project!.downloadObject(currentBucket!, obj.key);
      try {
        final data = download.readAll();
        log('Downloaded "${obj.key}" (${data.length} bytes)');
        return data;
      } finally {
        download.close();
      }
    } on StorjException catch (e) {
      log('ERROR downloading: ${e.message}');
      return null;
    }
  }

  void deleteFile(StorjObject obj) {
    if (currentBucket == null) return;
    try {
      if (obj.isPrefix) {
        final children = _project!.listObjects(
          currentBucket!,
          options: ListObjectsOptions(
            prefix: obj.key,
            recursive: true,
            includeSystemMetadata: false,
          ),
        );
        for (final child in children) {
          _project!.deleteObject(currentBucket!, child.key);
        }
        log('Deleted folder "${obj.key}" (${children.length} objects)');
      } else {
        _project!.deleteObject(currentBucket!, obj.key);
        log('Deleted "${obj.key}"');
      }
      refreshObjects();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  void copyFile(StorjObject obj, String newKey) {
    if (currentBucket == null || obj.isPrefix || newKey.isEmpty) return;
    final destKey = newKey.contains('/') ? newKey : '$currentPrefix$newKey';
    try {
      _project!.copyObject(currentBucket!, obj.key, currentBucket!, destKey);
      log('Copied "${obj.key}" -> "$destKey"');
      refreshObjects();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  void moveFile(StorjObject obj, String newKey) {
    if (currentBucket == null || obj.isPrefix || newKey.isEmpty) return;
    final destKey = newKey.contains('/') ? newKey : '$currentPrefix$newKey';
    try {
      _project!.moveObject(currentBucket!, obj.key, currentBucket!, destKey);
      log('Moved "${obj.key}" -> "$destKey"');
      refreshObjects();
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
    }
  }

  StorjObject? statObject(StorjObject obj) {
    if (currentBucket == null || obj.isPrefix) return obj;
    try {
      return _project!.statObject(currentBucket!, obj.key);
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
      return null;
    }
  }

  String? shareObject(StorjObject obj) {
    if (_access == null || currentBucket == null) return null;
    try {
      final shared = _access!.share(
        const Permission.readOnly(),
        [SharePrefix(bucket: currentBucket!, prefix: obj.key)],
      );
      final serialized = shared.serialize();
      shared.dispose();
      log('Shared access for "${obj.key}"');
      return serialized;
    } on StorjException catch (e) {
      log('ERROR: ${e.message}');
      return null;
    }
  }

  @override
  void dispose() {
    _project?.close();
    _access?.dispose();
    super.dispose();
  }
}
