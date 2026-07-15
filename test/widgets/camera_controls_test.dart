import 'package:camera/camera.dart';
import 'package:camera_flutter/features/camera/domain/entities/camera_settings.dart';
import 'package:camera_flutter/features/camera/presentation/widgets/camera_top_bar.dart';
import 'package:camera_flutter/features/camera/presentation/widgets/recording_indicator.dart';
import 'package:camera_flutter/features/camera/presentation/widgets/shutter_button.dart';
import 'package:camera_flutter/features/camera/presentation/widgets/timer_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('CameraTopBar', () {
    testWidgets('shows the flash-auto icon by default and fires callbacks',
        (WidgetTester tester) async {
      int flashTaps = 0;
      await tester.pumpWidget(wrap(
        CameraTopBar(
          settings: const CameraSettings(),
          onClose: () {},
          onFlash: () => flashTaps++,
          onTimer: () {},
          onGrid: () {},
        ),
      ));

      expect(find.byIcon(Icons.flash_auto), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flash_auto));
      expect(flashTaps, 1);
    });

    testWidgets('shows torch icon when flash mode is torch',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(
        CameraTopBar(
          settings: const CameraSettings(flashMode: FlashMode.torch),
          onClose: () {},
          onFlash: () {},
          onTimer: () {},
          onGrid: () {},
        ),
      ));
      expect(find.byIcon(Icons.highlight), findsOneWidget);
    });
  });

  group('ShutterButton', () {
    testWidgets('invokes onTap when pressed', (WidgetTester tester) async {
      int taps = 0;
      await tester.pumpWidget(wrap(
        ShutterButton(
          mode: CaptureMode.photo,
          isRecording: false,
          onTap: () => taps++,
        ),
      ));
      await tester.tap(find.byType(ShutterButton));
      expect(taps, 1);
    });
  });

  group('TimerOverlay', () {
    testWidgets('hidden when value <= 0', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const TimerOverlay(value: 0)));
      expect(find.text('0'), findsNothing);
    });

    testWidgets('renders the countdown number', (WidgetTester tester) async {
      await tester.pumpWidget(wrap(
        const Stack(children: <Widget>[TimerOverlay(value: 3)]),
      ));
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('RecordingIndicator', () {
    testWidgets('displays the formatted duration',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const RecordingIndicator(duration: '00:12')));
      expect(find.text('00:12'), findsOneWidget);
    });
  });
}
