/// Base exception for all Storj uplink errors.
class StorjException implements Exception {
  StorjException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'StorjException($code): $message';
}

// Error codes matching uplink_definitions.h
const int _errorInternal = 0x02;
const int _errorCanceled = 0x03;
const int _errorInvalidHandle = 0x04;
const int _errorTooManyRequests = 0x05;
const int _errorBandwidthLimitExceeded = 0x06;
const int _errorStorageLimitExceeded = 0x07;
const int _errorSegmentsLimitExceeded = 0x08;
const int _errorPermissionDenied = 0x09;
const int _errorBucketNameInvalid = 0x10;
const int _errorBucketAlreadyExists = 0x11;
const int _errorBucketNotEmpty = 0x12;
const int _errorBucketNotFound = 0x13;
const int _errorObjectKeyInvalid = 0x20;
const int _errorObjectNotFound = 0x21;
const int _errorUploadDone = 0x22;
const int _edgeErrorAuthDialFailed = 0x30;
const int _edgeErrorRegisterAccessFailed = 0x31;

class InternalException extends StorjException {
  InternalException(super.code, super.message);
}

class CanceledException extends StorjException {
  CanceledException(super.code, super.message);
}

class InvalidHandleException extends StorjException {
  InvalidHandleException(super.code, super.message);
}

class TooManyRequestsException extends StorjException {
  TooManyRequestsException(super.code, super.message);
}

class BandwidthLimitExceededException extends StorjException {
  BandwidthLimitExceededException(super.code, super.message);
}

class StorageLimitExceededException extends StorjException {
  StorageLimitExceededException(super.code, super.message);
}

class SegmentsLimitExceededException extends StorjException {
  SegmentsLimitExceededException(super.code, super.message);
}

class PermissionDeniedException extends StorjException {
  PermissionDeniedException(super.code, super.message);
}

class BucketNameInvalidException extends StorjException {
  BucketNameInvalidException(super.code, super.message);
}

class BucketAlreadyExistsException extends StorjException {
  BucketAlreadyExistsException(super.code, super.message);
}

class BucketNotEmptyException extends StorjException {
  BucketNotEmptyException(super.code, super.message);
}

class BucketNotFoundException extends StorjException {
  BucketNotFoundException(super.code, super.message);
}

class ObjectKeyInvalidException extends StorjException {
  ObjectKeyInvalidException(super.code, super.message);
}

class ObjectNotFoundException extends StorjException {
  ObjectNotFoundException(super.code, super.message);
}

class UploadDoneException extends StorjException {
  UploadDoneException(super.code, super.message);
}

class EdgeAuthDialFailedException extends StorjException {
  EdgeAuthDialFailedException(super.code, super.message);
}

class EdgeRegisterAccessFailedException extends StorjException {
  EdgeRegisterAccessFailedException(super.code, super.message);
}

/// Creates a typed exception from an uplink error code and message.
StorjException createStorjException(int code, String message) {
  switch (code) {
    case _errorInternal:
      return InternalException(code, message);
    case _errorCanceled:
      return CanceledException(code, message);
    case _errorInvalidHandle:
      return InvalidHandleException(code, message);
    case _errorTooManyRequests:
      return TooManyRequestsException(code, message);
    case _errorBandwidthLimitExceeded:
      return BandwidthLimitExceededException(code, message);
    case _errorStorageLimitExceeded:
      return StorageLimitExceededException(code, message);
    case _errorSegmentsLimitExceeded:
      return SegmentsLimitExceededException(code, message);
    case _errorPermissionDenied:
      return PermissionDeniedException(code, message);
    case _errorBucketNameInvalid:
      return BucketNameInvalidException(code, message);
    case _errorBucketAlreadyExists:
      return BucketAlreadyExistsException(code, message);
    case _errorBucketNotEmpty:
      return BucketNotEmptyException(code, message);
    case _errorBucketNotFound:
      return BucketNotFoundException(code, message);
    case _errorObjectKeyInvalid:
      return ObjectKeyInvalidException(code, message);
    case _errorObjectNotFound:
      return ObjectNotFoundException(code, message);
    case _errorUploadDone:
      return UploadDoneException(code, message);
    case _edgeErrorAuthDialFailed:
      return EdgeAuthDialFailedException(code, message);
    case _edgeErrorRegisterAccessFailed:
      return EdgeRegisterAccessFailedException(code, message);
    default:
      return StorjException(code, message);
  }
}
