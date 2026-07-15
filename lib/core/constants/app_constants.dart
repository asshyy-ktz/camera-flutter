import 'package:flutter/material.dart';

/// Global, compile-time application constants.
class AppConstants {
  const AppConstants._();

  /// Maximum video recording duration before auto-stop.
  static const Duration maxVideoDuration = Duration(seconds: 60);

  /// Available self-timer durations, in seconds. `0` means "off".
  static const List<int> timerOptions = <int>[0, 3, 5, 10];

  /// Default zoom bounds fallback (real bounds come from the controller).
  static const double defaultMinZoom = 1.0;
  static const double defaultMaxZoom = 8.0;

  /// Exposure fallback bounds.
  static const double defaultMinExposure = -2.0;
  static const double defaultMaxExposure = 2.0;

  /// Focus ring animation lifetime.
  static const Duration focusRingDuration = Duration(milliseconds: 900);

  /// Capture flash overlay animation duration.
  static const Duration captureFlashDuration = Duration(milliseconds: 150);

  /// Duration of the camera-switch rotation animation.
  static const Duration switchAnimationDuration = Duration(milliseconds: 400);
}

/// Route path names used with go_router.
class AppRoutes {
  const AppRoutes._();

  static const String camera = '/';
  static const String photoPreview = '/photo-preview';
  static const String videoPreview = '/video-preview';
  static const String editor = '/editor';
  static const String gallery = '/gallery';
  static const String permission = '/permission';
}

/// Colors used throughout the dark camera UI.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF1C1C1E);
  static const Color accent = Color(0xFFFFCC00);
  static const Color recording = Color(0xFFFF3B30);
  static const Color overlay = Color(0x66000000);
  static const Color gridLine = Color(0x99FFFFFF);
}
