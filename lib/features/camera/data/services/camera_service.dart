import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/errors/exceptions.dart';

/// Owns the [CameraController] lifecycle and exposes narrow, intention-revealing
/// operations to the bloc. All plugin exceptions are translated into the app's
/// own [Exception] hierarchy so higher layers never import `camera` errors.
class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = <CameraDescription>[];

  CameraController? get controller => _controller;
  bool get isInitialized => _controller?.value.isInitialized ?? false;
  List<CameraDescription> get cameras => List.unmodifiable(_cameras);

  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  double _minExposure = 0.0;
  double _maxExposure = 0.0;

  double get minZoom => _minZoom;
  double get maxZoom => _maxZoom;
  double get minExposure => _minExposure;
  double get maxExposure => _maxExposure;

  /// Enumerates the device cameras once. Safe to call repeatedly.
  Future<List<CameraDescription>> loadCameras() async {
    if (_cameras.isNotEmpty) return _cameras;
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw const CameraInitException('No cameras available on this device.');
      }
      return _cameras;
    } on CameraException catch (e) {
      throw CameraInitException(e.description ?? e.code);
    }
  }

  /// Disposes any existing controller and initializes one for [direction],
  /// falling back to the first available camera when the direction is absent.
  Future<CameraController> initialize({
    required CameraLensDirection direction,
    bool enableAudio = true,
  }) async {
    await loadCameras();
    final CameraDescription description = _cameras.firstWhere(
      (CameraDescription c) => c.lensDirection == direction,
      orElse: () => _cameras.first,
    );

    await dispose();

    final CameraController controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: enableAudio,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      _controller = controller;
      await _cacheCapabilities(controller);
      return controller;
    } on CameraException catch (e) {
      throw CameraInitException(e.description ?? e.code);
    }
  }

  Future<void> _cacheCapabilities(CameraController controller) async {
    final List<double> zoom = await Future.wait(<Future<double>>[
      controller.getMinZoomLevel(),
      controller.getMaxZoomLevel(),
    ]);
    _minZoom = zoom[0];
    _maxZoom = zoom[1];

    final List<double> exposure = await Future.wait(<Future<double>>[
      controller.getMinExposureOffset(),
      controller.getMaxExposureOffset(),
    ]);
    _minExposure = exposure[0];
    _maxExposure = exposure[1];
  }

  Future<XFile> takePicture() async {
    _ensureReady();
    try {
      return await _controller!.takePicture();
    } on CameraException catch (e) {
      throw CaptureException(e.description ?? e.code);
    }
  }

  Future<void> startVideoRecording() async {
    _ensureReady();
    try {
      await _controller!.startVideoRecording();
    } on CameraException catch (e) {
      throw RecordingException(e.description ?? e.code);
    }
  }

  Future<XFile> stopVideoRecording() async {
    _ensureReady();
    try {
      return await _controller!.stopVideoRecording();
    } on CameraException catch (e) {
      throw RecordingException(e.description ?? e.code);
    }
  }

  Future<void> setFlashMode(FlashMode mode) async {
    _ensureReady();
    try {
      await _controller!.setFlashMode(mode);
    } on CameraException catch (e) {
      throw CameraInitException(e.description ?? e.code);
    }
  }

  Future<void> setZoomLevel(double zoom) async {
    _ensureReady();
    final double clamped = zoom.clamp(_minZoom, _maxZoom);
    await _controller!.setZoomLevel(clamped);
  }

  Future<void> setExposureOffset(double offset) async {
    _ensureReady();
    final double clamped = offset.clamp(_minExposure, _maxExposure);
    await _controller!.setExposureOffset(clamped);
  }

  /// [point] must be normalized to 0..1 in the preview's coordinate space.
  Future<void> setFocusAndExposurePoint(Offset point) async {
    _ensureReady();
    await _controller!.setFocusPoint(point);
    await _controller!.setExposurePoint(point);
  }

  Future<void> dispose() async {
    final CameraController? controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  void _ensureReady() {
    if (!isInitialized) {
      throw const CameraInitException('Camera is not initialized.');
    }
  }
}
