import 'package:equatable/equatable.dart';

/// Base type for all recoverable, user-facing errors.
///
/// Failures are what the presentation layer consumes; raw exceptions never
/// cross the bloc boundary.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// Camera could not be initialized or a controller operation failed.
class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

/// Capturing a photo failed.
class CaptureFailure extends Failure {
  const CaptureFailure(super.message);
}

/// A video recording operation failed.
class RecordingFailure extends Failure {
  const RecordingFailure(super.message);
}

/// Saving media to disk or gallery failed.
class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// A required permission was denied.
class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {this.permanentlyDenied = false});

  final bool permanentlyDenied;

  @override
  List<Object?> get props => <Object?>[message, permanentlyDenied];
}

/// Fallback for anything unexpected.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
