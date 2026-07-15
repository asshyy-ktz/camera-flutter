import 'dart:async';

import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../data/services/camera_service.dart';
import '../../data/services/filter_service.dart';
import '../../data/services/storage_service.dart';
import '../../domain/entities/camera_settings.dart';
import '../../domain/entities/captured_media.dart';
import '../../domain/entities/color_filter_entity.dart';

part 'camera_event.dart';
part 'camera_state.dart';

/// Orchestrates the camera hardware via [CameraService] and exposes a simple
/// state machine to the UI.
class CameraBloc extends Bloc<CameraEvent, CameraState> {
  CameraBloc({
    required CameraService cameraService,
    required StorageService storageService,
    required FilterService filterService,
  })  : _camera = cameraService,
        _storage = storageService,
        _filter = filterService,
        super(const CameraInitial()) {
    on<InitializeCamera>(_onInitialize);
    on<DisposeCamera>(_onDispose);
    on<SwitchCamera>(_onSwitch);
    on<SetCaptureMode>(_onSetMode);
    on<CapturePhoto>(_onCapture);
    on<StartRecording>(_onStartRecording);
    on<StopRecording>(_onStopRecording);
    on<_RecordingTick>(_onRecordingTick);
    on<CycleFlashMode>(_onCycleFlash);
    on<SetZoom>(_onSetZoom);
    on<SetExposure>(_onSetExposure);
    on<SetFocusPoint>(_onSetFocus);
    on<ToggleGrid>(_onToggleGrid);
    on<SetFilter>(_onSetFilter);
    on<CycleTimer>(_onCycleTimer);
  }

  final CameraService _camera;
  final StorageService _storage;
  final FilterService _filter;

  Timer? _recordingTimer;
  DateTime? _recordingStart;

  /// Hardware-reported bounds, surfaced for the sliders.
  double get zoomMin => _camera.minZoom;
  double get zoomMax => _camera.maxZoom;
  double get exposureMin => _camera.minExposure;
  double get exposureMax => _camera.maxExposure;

  /// The settings carried by the current state, or defaults if not ready.
  CameraSettings get _settings => switch (state) {
        CameraReady(:final CameraSettings settings) => settings,
        CameraRecording(:final CameraSettings settings) => settings,
        CameraCaptureSuccess(:final CameraSettings settings) => settings,
        _ => const CameraSettings(),
      };

  Future<void> _onInitialize(
    InitializeCamera event,
    Emitter<CameraState> emit,
  ) async {
    emit(const CameraInitializing());
    try {
      final CameraSettings settings = _settings;
      final CameraController controller = await _camera.initialize(
        direction: settings.lensDirection,
        enableAudio: true,
      );
      await controller.setFlashMode(settings.flashMode);
      emit(CameraReady(controller: controller, settings: settings));
    } on CameraInitException catch (e) {
      emit(CameraError(CameraFailure(e.message)));
    }
  }

  Future<void> _onDispose(
    DisposeCamera event,
    Emitter<CameraState> emit,
  ) async {
    _recordingTimer?.cancel();
    await _camera.dispose();
    emit(const CameraInitial());
  }

  Future<void> _onSwitch(
    SwitchCamera event,
    Emitter<CameraState> emit,
  ) async {
    final CameraSettings settings = _settings;
    final CameraLensDirection next =
        settings.lensDirection == CameraLensDirection.back
            ? CameraLensDirection.front
            : CameraLensDirection.back;
    emit(const CameraInitializing());
    try {
      final CameraController controller =
          await _camera.initialize(direction: next, enableAudio: true);
      final CameraSettings updated = settings.copyWith(
        lensDirection: next,
        zoom: 1.0,
      );
      await controller.setFlashMode(updated.flashMode);
      emit(CameraReady(controller: controller, settings: updated));
    } on CameraInitException catch (e) {
      emit(CameraError(CameraFailure(e.message)));
    }
  }

  void _onSetMode(SetCaptureMode event, Emitter<CameraState> emit) {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    emit(ready.copyWith(settings: ready.settings.copyWith(mode: event.mode)));
  }

  Future<void> _onCapture(
    CapturePhoto event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;
    CameraReady ready = state as CameraReady;

    // Run the self-timer countdown, if enabled.
    final int seconds = ready.settings.timerSeconds;
    for (int remaining = seconds; remaining > 0; remaining--) {
      emit(ready.copyWith(countdown: remaining));
      await Future<void>.delayed(const Duration(seconds: 1));
      if (state is! CameraReady) return; // aborted (e.g. disposed)
      ready = state as CameraReady;
    }
    emit(ready.copyWith(countdown: 0, isCapturing: true));

    try {
      final XFile shot = await _camera.takePicture();
      final String filtered =
          await _filter.applyToFile(shot.path, ready.settings.filter);
      final CapturedMedia media = CapturedMedia(
        path: filtered,
        type: MediaType.photo,
      );
      emit(CameraCaptureSuccess(
        media: media,
        controller: ready.controller,
        settings: ready.settings,
      ));
      // Return to the live state so the preview keeps rendering behind nav.
      emit(ready.copyWith(isCapturing: false));
    } on CaptureException catch (e) {
      emit(CameraError(CaptureFailure(e.message)));
    }
  }

  Future<void> _onStartRecording(
    StartRecording event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    try {
      await _camera.startVideoRecording();
      _recordingStart = DateTime.now();
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        final DateTime? start = _recordingStart;
        if (start == null) return;
        final Duration elapsed = DateTime.now().difference(start);
        add(_RecordingTick(elapsed));
      });
      emit(CameraRecording(
        controller: ready.controller,
        settings: ready.settings,
        elapsed: Duration.zero,
      ));
    } on RecordingException catch (e) {
      emit(CameraError(RecordingFailure(e.message)));
    }
  }

  Future<void> _onRecordingTick(
    _RecordingTick event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraRecording) return;
    final CameraRecording rec = state as CameraRecording;
    if (event.elapsed >= AppConstants.maxVideoDuration) {
      add(const StopRecording());
      return;
    }
    emit(CameraRecording(
      controller: rec.controller,
      settings: rec.settings,
      elapsed: event.elapsed,
    ));
  }

  Future<void> _onStopRecording(
    StopRecording event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraRecording) return;
    final CameraRecording rec = state as CameraRecording;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    final Duration elapsed = _recordingStart == null
        ? rec.elapsed
        : DateTime.now().difference(_recordingStart!);
    _recordingStart = null;
    try {
      final XFile file = await _camera.stopVideoRecording();
      final CapturedMedia media = CapturedMedia(
        path: file.path,
        type: MediaType.video,
        duration: elapsed,
      );
      emit(CameraCaptureSuccess(
        media: media,
        controller: rec.controller,
        settings: rec.settings,
      ));
      emit(CameraReady(controller: rec.controller, settings: rec.settings));
    } on RecordingException catch (e) {
      emit(CameraError(RecordingFailure(e.message)));
    }
  }

  Future<void> _onCycleFlash(
    CycleFlashMode event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    final FlashMode next = ready.settings.nextFlashMode;
    try {
      await _camera.setFlashMode(next);
      emit(ready.copyWith(settings: ready.settings.copyWith(flashMode: next)));
    } on CameraInitException catch (e) {
      emit(CameraError(CameraFailure(e.message)));
    }
  }

  Future<void> _onSetZoom(SetZoom event, Emitter<CameraState> emit) async {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    await _camera.setZoomLevel(event.zoom);
    emit(ready.copyWith(settings: ready.settings.copyWith(zoom: event.zoom)));
  }

  Future<void> _onSetExposure(
    SetExposure event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    await _camera.setExposureOffset(event.offset);
    emit(ready.copyWith(
      settings: ready.settings.copyWith(exposureOffset: event.offset),
    ));
  }

  Future<void> _onSetFocus(
    SetFocusPoint event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    await _camera.setFocusAndExposurePoint(event.point);
    emit(ready.copyWith(focusPoint: event.point));
  }

  void _onToggleGrid(ToggleGrid event, Emitter<CameraState> emit) {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    emit(ready.copyWith(
      settings: ready.settings.copyWith(gridEnabled: !ready.settings.gridEnabled),
    ));
  }

  void _onSetFilter(SetFilter event, Emitter<CameraState> emit) {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    emit(ready.copyWith(settings: ready.settings.copyWith(filter: event.filter)));
  }

  void _onCycleTimer(CycleTimer event, Emitter<CameraState> emit) {
    if (state is! CameraReady) return;
    final CameraReady ready = state as CameraReady;
    final List<int> options = AppConstants.timerOptions;
    final int currentIndex = options.indexOf(ready.settings.timerSeconds);
    final int next = options[(currentIndex + 1) % options.length];
    emit(ready.copyWith(settings: ready.settings.copyWith(timerSeconds: next)));
  }

  @override
  Future<void> close() {
    _recordingTimer?.cancel();
    _camera.dispose();
    return super.close();
  }
}
