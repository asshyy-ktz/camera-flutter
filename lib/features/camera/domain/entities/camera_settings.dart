import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/constants/filter_constants.dart';
import 'color_filter_entity.dart';

/// Whether the shutter takes a photo or records a video.
enum CaptureMode { photo, video }

/// Immutable snapshot of all user-adjustable camera settings.
///
/// Held inside [CameraReady] so the UI can render the current configuration
/// and the bloc can compute the next value when an event arrives.
class CameraSettings extends Equatable {
  const CameraSettings({
    this.mode = CaptureMode.photo,
    this.flashMode = FlashMode.auto,
    this.lensDirection = CameraLensDirection.back,
    this.zoom = 1.0,
    this.exposureOffset = 0.0,
    this.timerSeconds = 0,
    this.gridEnabled = false,
    this.filter = FilterCatalog.normal,
  });

  final CaptureMode mode;
  final FlashMode flashMode;
  final CameraLensDirection lensDirection;
  final double zoom;
  final double exposureOffset;
  final int timerSeconds;
  final bool gridEnabled;
  final ColorFilterEntity filter;

  CameraSettings copyWith({
    CaptureMode? mode,
    FlashMode? flashMode,
    CameraLensDirection? lensDirection,
    double? zoom,
    double? exposureOffset,
    int? timerSeconds,
    bool? gridEnabled,
    ColorFilterEntity? filter,
  }) {
    return CameraSettings(
      mode: mode ?? this.mode,
      flashMode: flashMode ?? this.flashMode,
      lensDirection: lensDirection ?? this.lensDirection,
      zoom: zoom ?? this.zoom,
      exposureOffset: exposureOffset ?? this.exposureOffset,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      gridEnabled: gridEnabled ?? this.gridEnabled,
      filter: filter ?? this.filter,
    );
  }

  /// Returns the next flash mode in the cycle auto → on → off → torch → auto.
  FlashMode get nextFlashMode {
    switch (flashMode) {
      case FlashMode.auto:
        return FlashMode.always;
      case FlashMode.always:
        return FlashMode.off;
      case FlashMode.off:
        return FlashMode.torch;
      case FlashMode.torch:
        return FlashMode.auto;
    }
  }

  @override
  List<Object?> get props => <Object?>[
        mode,
        flashMode,
        lensDirection,
        zoom,
        exposureOffset,
        timerSeconds,
        gridEnabled,
        filter,
      ];
}
