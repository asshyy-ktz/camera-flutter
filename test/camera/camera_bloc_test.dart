import 'package:bloc_test/bloc_test.dart';
import 'package:camera/camera.dart';
import 'package:camera_flutter/core/constants/filter_constants.dart';
import 'package:camera_flutter/core/errors/exceptions.dart';
import 'package:camera_flutter/features/camera/data/services/camera_service.dart';
import 'package:camera_flutter/features/camera/data/services/filter_service.dart';
import 'package:camera_flutter/features/camera/data/services/storage_service.dart';
import 'package:camera_flutter/features/camera/domain/entities/camera_settings.dart';
import 'package:camera_flutter/features/camera/presentation/bloc/camera_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCameraService extends Mock implements CameraService {}

class MockStorageService extends Mock implements StorageService {}

class MockFilterService extends Mock implements FilterService {}

class MockCameraController extends Mock implements CameraController {}

void main() {
  late MockCameraService camera;
  late MockStorageService storage;
  late MockFilterService filter;
  late MockCameraController controller;

  setUpAll(() {
    registerFallbackValue(FlashMode.auto);
    registerFallbackValue(FilterCatalog.normal);
  });

  setUp(() {
    camera = MockCameraService();
    storage = MockStorageService();
    filter = MockFilterService();
    controller = MockCameraController();

    when(() => controller.setFlashMode(any())).thenAnswer((_) async {});
    when(() => camera.minZoom).thenReturn(1.0);
    when(() => camera.maxZoom).thenReturn(8.0);
    when(() => camera.minExposure).thenReturn(-2.0);
    when(() => camera.maxExposure).thenReturn(2.0);
  });

  CameraBloc build() => CameraBloc(
        cameraService: camera,
        storageService: storage,
        filterService: filter,
      );

  group('InitializeCamera', () {
    blocTest<CameraBloc, CameraState>(
      'emits [Initializing, Ready] on success',
      setUp: () {
        when(() => camera.initialize(
              direction: any(named: 'direction'),
              enableAudio: any(named: 'enableAudio'),
            )).thenAnswer((_) async => controller);
      },
      build: build,
      act: (CameraBloc bloc) => bloc.add(const InitializeCamera()),
      expect: () => <Matcher>[
        isA<CameraInitializing>(),
        isA<CameraReady>(),
      ],
    );

    blocTest<CameraBloc, CameraState>(
      'emits [Initializing, Error] when the service throws',
      setUp: () {
        when(() => camera.initialize(
              direction: any(named: 'direction'),
              enableAudio: any(named: 'enableAudio'),
            )).thenThrow(const CameraInitException('boom'));
      },
      build: build,
      act: (CameraBloc bloc) => bloc.add(const InitializeCamera()),
      expect: () => <Matcher>[
        isA<CameraInitializing>(),
        isA<CameraError>(),
      ],
    );
  });

  group('setting toggles from CameraReady', () {
    late CameraBloc bloc;

    setUp(() async {
      when(() => camera.initialize(
            direction: any(named: 'direction'),
            enableAudio: any(named: 'enableAudio'),
          )).thenAnswer((_) async => controller);
      when(() => camera.setFlashMode(any())).thenAnswer((_) async {});
      bloc = build();
      bloc.add(const InitializeCamera());
      await bloc.stream.firstWhere((CameraState s) => s is CameraReady);
    });

    tearDown(() => bloc.close());

    test('ToggleGrid flips the grid flag', () async {
      bloc.add(const ToggleGrid());
      final CameraState state = await bloc.stream.first;
      expect((state as CameraReady).settings.gridEnabled, isTrue);
    });

    test('SetFilter updates the active filter', () async {
      bloc.add(SetFilter(FilterCatalog.sepia));
      final CameraState state = await bloc.stream.first;
      expect((state as CameraReady).settings.filter, FilterCatalog.sepia);
    });

    test('CycleTimer advances 0 -> 3', () async {
      bloc.add(const CycleTimer());
      final CameraState state = await bloc.stream.first;
      expect((state as CameraReady).settings.timerSeconds, 3);
    });

    test('CycleFlashMode advances auto -> always and calls the service',
        () async {
      bloc.add(const CycleFlashMode());
      final CameraState state = await bloc.stream.first;
      expect((state as CameraReady).settings.flashMode, FlashMode.always);
      verify(() => camera.setFlashMode(FlashMode.always)).called(1);
    });

    test('SetCaptureMode switches to video mode', () async {
      bloc.add(const SetCaptureMode(CaptureMode.video));
      final CameraState state = await bloc.stream.first;
      expect((state as CameraReady).settings.mode, CaptureMode.video);
    });
  });
}
