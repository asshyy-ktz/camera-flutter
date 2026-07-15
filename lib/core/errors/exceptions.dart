/// Low-level exceptions thrown by the data layer.
///
/// These are caught at the bloc/service boundary and mapped to [Failure]s
/// (see `failures.dart`) so the presentation layer never depends on plugin
/// specific exception types.
library;

/// Thrown when the camera hardware or plugin fails.
class CameraInitException implements Exception {
  const CameraInitException(this.message);
  final String message;

  @override
  String toString() => 'CameraInitException: $message';
}

/// Thrown when capturing a photo fails.
class CaptureException implements Exception {
  const CaptureException(this.message);
  final String message;

  @override
  String toString() => 'CaptureException: $message';
}

/// Thrown when a video recording operation fails.
class RecordingException implements Exception {
  const RecordingException(this.message);
  final String message;

  @override
  String toString() => 'RecordingException: $message';
}

/// Thrown when persisting media to the device gallery fails.
class StorageException implements Exception {
  const StorageException(this.message);
  final String message;

  @override
  String toString() => 'StorageException: $message';
}

/// Thrown when a required permission was not granted.
class PermissionDeniedException implements Exception {
  const PermissionDeniedException(this.message, {this.permanentlyDenied = false});
  final String message;
  final bool permanentlyDenied;

  @override
  String toString() => 'PermissionDeniedException: $message';
}
