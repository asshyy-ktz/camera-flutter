part of 'camera_bloc.dart';

/// States emitted by [CameraBloc].
sealed class CameraState extends Equatable {
  const CameraState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Nothing has happened yet.
class CameraInitial extends CameraState {
  const CameraInitial();
}

/// The controller is being (re)initialized; show a spinner.
class CameraInitializing extends CameraState {
  const CameraInitializing();
}

/// The camera is live and ready to capture.
///
/// Carries the [controller] (for the preview widget), the current [settings],
/// and any transient countdown value.
class CameraReady extends CameraState {
  const CameraReady({
    required this.controller,
    required this.settings,
    this.countdown = 0,
    this.isCapturing = false,
    this.focusPoint,
  });

  final CameraController controller;
  final CameraSettings settings;

  /// Non-zero while the self-timer countdown overlay is visible.
  final int countdown;

  /// True during the brief window of `takePicture()` (drives shutter flash).
  final bool isCapturing;

  /// Last tap-to-focus point (normalized), used to draw the focus ring.
  final Offset? focusPoint;

  CameraReady copyWith({
    CameraController? controller,
    CameraSettings? settings,
    int? countdown,
    bool? isCapturing,
    Offset? focusPoint,
    bool clearFocusPoint = false,
  }) {
    return CameraReady(
      controller: controller ?? this.controller,
      settings: settings ?? this.settings,
      countdown: countdown ?? this.countdown,
      isCapturing: isCapturing ?? this.isCapturing,
      focusPoint: clearFocusPoint ? null : (focusPoint ?? this.focusPoint),
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[controller, settings, countdown, isCapturing, focusPoint];
}

/// A video recording is in progress.
class CameraRecording extends CameraState {
  const CameraRecording({
    required this.controller,
    required this.settings,
    required this.elapsed,
  });

  final CameraController controller;
  final CameraSettings settings;
  final Duration elapsed;

  String get formattedDuration {
    final int minutes = elapsed.inMinutes;
    final int seconds = elapsed.inSeconds % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  List<Object?> get props => <Object?>[controller, settings, elapsed];
}

/// A capture just finished and produced [media]; the page should navigate to
/// the appropriate preview screen.
class CameraCaptureSuccess extends CameraState {
  const CameraCaptureSuccess({
    required this.media,
    required this.controller,
    required this.settings,
  });

  final CapturedMedia media;
  final CameraController controller;
  final CameraSettings settings;

  @override
  List<Object?> get props => <Object?>[media, controller, settings];
}

/// Something failed. [failure] carries a user-facing message.
class CameraError extends CameraState {
  const CameraError(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => <Object?>[failure];
}
