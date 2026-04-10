/// Defines access permissions for shared access grants.
class Permission {
  const Permission({
    this.allowDownload = false,
    this.allowUpload = false,
    this.allowList = false,
    this.allowDelete = false,
    this.notBefore,
    this.notAfter,
  });

  /// Full permission.
  const Permission.full()
      : allowDownload = true,
        allowUpload = true,
        allowList = true,
        allowDelete = true,
        notBefore = null,
        notAfter = null;

  /// Read-only permission.
  const Permission.readOnly()
      : allowDownload = true,
        allowUpload = false,
        allowList = true,
        allowDelete = false,
        notBefore = null,
        notAfter = null;

  /// Write-only permission.
  const Permission.writeOnly()
      : allowDownload = false,
        allowUpload = true,
        allowList = false,
        allowDelete = false,
        notBefore = null,
        notAfter = null;

  /// Allow downloading objects.
  final bool allowDownload;

  /// Allow uploading objects.
  final bool allowUpload;

  /// Allow listing buckets/objects.
  final bool allowList;

  /// Allow deleting buckets/objects.
  final bool allowDelete;

  /// Permission is not valid before this time.
  final DateTime? notBefore;

  /// Permission is not valid after this time.
  final DateTime? notAfter;
}

/// A prefix restriction for shared access grants.
class SharePrefix {
  const SharePrefix({
    required this.bucket,
    this.prefix = '',
  });

  /// The bucket to restrict access to.
  final String bucket;

  /// The key prefix to restrict access to within the bucket.
  final String prefix;
}
