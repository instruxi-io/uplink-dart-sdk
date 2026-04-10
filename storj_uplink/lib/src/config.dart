/// Configuration for connecting to the Storj network.
class UplinkConfig {
  const UplinkConfig({
    this.userAgent,
    this.dialTimeoutMilliseconds = 0,
    this.tempDirectory,
  });

  /// Application name sent to the satellite for analytics.
  final String? userAgent;

  /// Timeout for dialing a connection in milliseconds. 0 means default.
  final int dialTimeoutMilliseconds;

  /// Directory for temporary files during downloads to reduce memory usage.
  final String? tempDirectory;
}
