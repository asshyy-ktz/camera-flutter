part of 'camera_bloc.dart';

/// Events accepted by [CameraBloc].
sealed class CameraEvent extends Equatable {
  const CameraEvent();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initialize (or re-initialize) the camera, e.g. on first load or on resume.
class InitializeCamera extends CameraEvent {
  const InitializeCamera();
}

/// Release the controller, e.g. when the app is backgrounded.
class DisposeCamera extends CameraEvent {
  const DisposeCamera();
}

/// Toggle between the front and back lens.
class SwitchCamera extends CameraEvent {
  const SwitchCamera();
}

/// Switch between photo and video capture modes.
class SetCaptureMode extends CameraEvent {
  const SetCaptureMode(this.mode);
  final CaptureMode mode;

  @override
  List<Object?> get props => <Object?>[mode];
}

/// Take a photo now (after the self-timer, if any, has elapsed).
class CapturePhoto extends CameraEvent {
  const CapturePhoto();
}

class StartRecording extends CameraEvent {
  const StartRecording();
}

class StopRecording extends CameraEvent {
  const StopRecording();
}

/// Internal: emitted once per second while recording to advance the timer.
class _RecordingTick extends CameraEvent {
  const _RecordingTick(this.elapsed);
  final Duration elapsed;

  @override
  List<Object?> get props => <Object?>[elapsed];
}

/// Advance flash mode to the next value in the cycle.
class CycleFlashMode extends CameraEvent {
  const CycleFlashMode();
}

class SetZoom extends CameraEvent {
  const SetZoom(this.zoom);
  final double zoom;

  @override
  List<Object?> get props => <Object?>[zoom];
}

class SetExposure extends CameraEvent {
  const SetExposure(this.offset);
  final double offset;

  @override
  List<Object?> get props => <Object?>[offset];
}

/// [point] is normalized 0..1 in preview space.
class SetFocusPoint extends CameraEvent {
  const SetFocusPoint(this.point);
  final Offset point;

  @override
  List<Object?> get props => <Object?>[point];
}

class ToggleGrid extends CameraEvent {
  const ToggleGrid();
}

class SetFilter extends CameraEvent {
  const SetFilter(this.filter);
  final ColorFilterEntity filter;

  @override
  List<Object?> get props => <Object?>[filter];
}

/// Advance the self-timer to the next option (off → 3 → 5 → 10 → off).
class CycleTimer extends CameraEvent {
  const CycleTimer();
}
