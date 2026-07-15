import 'package:camera/camera.dart';
import 'package:camera_flutter/features/camera/domain/entities/camera_settings.dart';
import 'package:camera_flutter/features/camera/presentation/bloc/camera_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCameraController extends Mock implements CameraController {}

void main() {
  final MockCameraController controller = MockCameraController();

  CameraRecording recording(Duration d) => CameraRecording(
        controller: controller,
        settings: const CameraSettings(),
        elapsed: d,
      );

  group('CameraRecording.formattedDuration', () {
    test('zero renders 00:00', () {
      expect(recording(Duration.zero).formattedDuration, '00:00');
    });

    test('pads seconds under 10', () {
      expect(recording(const Duration(seconds: 5)).formattedDuration, '00:05');
    });

    test('rolls over into minutes', () {
      expect(
        recording(const Duration(minutes: 1, seconds: 9)).formattedDuration,
        '01:09',
      );
    });

    test('handles minutes past ten', () {
      expect(
        recording(const Duration(minutes: 12, seconds: 34)).formattedDuration,
        '12:34',
      );
    });
  });
}
