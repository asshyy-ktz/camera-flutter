import 'package:camera/camera.dart';
import 'package:camera_flutter/core/constants/app_constants.dart';
import 'package:camera_flutter/core/constants/filter_constants.dart';
import 'package:camera_flutter/features/camera/domain/entities/camera_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CameraSettings.nextFlashMode', () {
    test('cycles auto -> always -> off -> torch -> auto', () {
      const CameraSettings s = CameraSettings();
      expect(s.flashMode, FlashMode.auto);

      final FlashMode a = s.nextFlashMode;
      expect(a, FlashMode.always);

      final FlashMode b = s.copyWith(flashMode: a).nextFlashMode;
      expect(b, FlashMode.off);

      final FlashMode c = s.copyWith(flashMode: b).nextFlashMode;
      expect(c, FlashMode.torch);

      final FlashMode d = s.copyWith(flashMode: c).nextFlashMode;
      expect(d, FlashMode.auto);
    });
  });

  group('timer options', () {
    test('cycle wraps back to off after the last option', () {
      final List<int> options = AppConstants.timerOptions;
      expect(options.first, 0);

      int index = options.indexOf(10); // last non-zero
      final int next = options[(index + 1) % options.length];
      expect(next, 0);
    });
  });

  group('copyWith', () {
    test('changes only the requested field', () {
      const CameraSettings s = CameraSettings();
      final CameraSettings updated =
          s.copyWith(zoom: 3.0, filter: FilterCatalog.sepia);

      expect(updated.zoom, 3.0);
      expect(updated.filter, FilterCatalog.sepia);
      // Unchanged fields preserved.
      expect(updated.mode, s.mode);
      expect(updated.flashMode, s.flashMode);
      expect(updated.gridEnabled, s.gridEnabled);
    });

    test('equatable equality holds for identical settings', () {
      const CameraSettings a = CameraSettings(zoom: 2.0);
      const CameraSettings b = CameraSettings(zoom: 2.0);
      expect(a, b);
    });
  });
}
