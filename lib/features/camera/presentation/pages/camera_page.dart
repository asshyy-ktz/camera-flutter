import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/camera_settings.dart';
import '../../domain/entities/captured_media.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../bloc/camera_bloc.dart';
import '../widgets/camera_bottom_bar.dart';
import '../widgets/camera_top_bar.dart';
import '../widgets/exposure_slider.dart';
import '../widgets/filter_strip.dart';
import '../widgets/focus_ring.dart';
import '../widgets/grid_overlay.dart';
import '../widgets/recording_indicator.dart';
import '../widgets/timer_overlay.dart';

/// The full-screen live camera page.
class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final AnimationController _switchController = AnimationController(
    vsync: this,
    duration: AppConstants.switchAnimationDuration,
  );

  double _baseZoom = 1.0;
  bool _showFlash = false;

  CameraBloc get _bloc => context.read<CameraBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bloc.add(const InitializeCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _switchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Release the camera when backgrounded, re-acquire on resume.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _bloc.add(const DisposeCamera());
    } else if (state == AppLifecycleState.resumed) {
      _bloc.add(const InitializeCamera());
    }
  }

  void _onScaleStart(ScaleStartDetails details, CameraSettings settings) {
    _baseZoom = settings.zoom;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;
    _bloc.add(SetZoom(_baseZoom * details.scale));
  }

  void _onTapFocus(TapDownDetails details, Size size) {
    final Offset local = details.localPosition;
    final Offset normalized = Offset(
      (local.dx / size.width).clamp(0.0, 1.0),
      (local.dy / size.height).clamp(0.0, 1.0),
    );
    _bloc.add(SetFocusPoint(normalized));
  }

  Future<void> _onShutter(CameraState state) async {
    HapticFeedback.mediumImpact();
    if (state is CameraReady) {
      if (state.settings.mode == CaptureMode.video) {
        _bloc.add(const StartRecording());
      } else {
        _triggerFlashAnimation();
        _bloc.add(const CapturePhoto());
      }
    } else if (state is CameraRecording) {
      _bloc.add(const StopRecording());
    }
  }

  void _triggerFlashAnimation() {
    setState(() => _showFlash = true);
    Future<void>.delayed(AppConstants.captureFlashDuration, () {
      if (mounted) setState(() => _showFlash = false);
    });
  }

  void _onSwitchCamera() {
    _switchController.forward(from: 0);
    _bloc.add(const SwitchCamera());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<CameraBloc, CameraState>(
        listenWhen: (CameraState prev, CameraState curr) =>
            curr is CameraCaptureSuccess,
        listener: (BuildContext context, CameraState state) {
          if (state is CameraCaptureSuccess) {
            _navigateToPreview(context, state.media);
          }
        },
        builder: (BuildContext context, CameraState state) {
          return switch (state) {
            CameraInitial() ||
            CameraInitializing() =>
              const LoadingIndicator(message: 'Starting camera…'),
            CameraError(:final Failure failure) => ErrorView(
                message: failure.message,
                onRetry: () => _bloc.add(const InitializeCamera()),
              ),
            CameraReady() => _buildLive(
                context,
                state.controller,
                state.settings,
                countdown: state.countdown,
                focusPoint: state.focusPoint,
              ),
            CameraRecording() => _buildLive(
                context,
                state.controller,
                state.settings,
                recordingLabel: state.formattedDuration,
              ),
            CameraCaptureSuccess() => _buildLive(
                context,
                state.controller,
                state.settings,
              ),
          };
        },
      ),
    );
  }

  Future<void> _navigateToPreview(
    BuildContext context,
    CapturedMedia media,
  ) async {
    final String route = media.isVideo
        ? AppRoutes.videoPreview
        : AppRoutes.photoPreview;
    await context.push<void>(route, extra: media);
  }

  Widget _buildLive(
    BuildContext context,
    CameraController controller,
    CameraSettings settings, {
    int countdown = 0,
    String? recordingLabel,
    Offset? focusPoint,
  }) {
    final bool isRecording = recordingLabel != null;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Preview with live color filter, pinch-zoom and tap-focus.
            GestureDetector(
              onScaleStart: (ScaleStartDetails d) => _onScaleStart(d, settings),
              onScaleUpdate: _onScaleUpdate,
              onTapDown: (TapDownDetails d) => _onTapFocus(d, size),
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(settings.filter.matrix),
                child: _CameraPreview(controller: controller),
              ),
            ),

            if (settings.gridEnabled) const Positioned.fill(child: GridOverlay()),

            if (focusPoint != null)
              FocusRing(
                position: Offset(
                  focusPoint.dx * size.width,
                  focusPoint.dy * size.height,
                ),
              ),

            // Capture flash.
            if (_showFlash)
              const Positioned.fill(
                child: ColoredBox(color: Colors.white),
              ),

            // Exposure slider on the right edge.
            Positioned(
              right: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: ExposureSlider(
                  value: settings.exposureOffset,
                  min: _bloc.exposureMin,
                  max: _bloc.exposureMax,
                  onChanged: (double v) => _bloc.add(SetExposure(v)),
                ),
              ),
            ),

            // Top controls.
            Align(
              alignment: Alignment.topCenter,
              child: isRecording
                  ? Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: RecordingIndicator(duration: recordingLabel),
                    )
                  : CameraTopBar(
                      settings: settings,
                      onClose: () => Navigator.of(context).maybePop(),
                      onFlash: () => _bloc.add(const CycleFlashMode()),
                      onTimer: () => _bloc.add(const CycleTimer()),
                      onGrid: () => _bloc.add(const ToggleGrid()),
                    ),
            ),

            // Bottom controls + filter strip.
            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (!isRecording)
                    FilterStrip(
                      selected: settings.filter,
                      onSelected: (filter) => _bloc.add(SetFilter(filter)),
                    ),
                  CameraBottomBar(
                    mode: settings.mode,
                    isRecording: isRecording,
                    switchAnimation: _switchController,
                    onShutter: () => _onShutter(_bloc.state),
                    onSwitchCamera: _onSwitchCamera,
                    onOpenGallery: () => context.push(AppRoutes.gallery),
                    onModeChanged: (CaptureMode m) =>
                        _bloc.add(SetCaptureMode(m)),
                  ),
                ],
              ),
            ),

            TimerOverlay(value: countdown),
          ],
        );
      },
    );
  }
}

/// Aspect-ratio-correct camera preview that never stretches.
class _CameraPreview extends StatelessWidget {
  const _CameraPreview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const ColoredBox(color: AppColors.background);
    }
    return Center(
      child: AspectRatio(
        aspectRatio: 1 / controller.value.aspectRatio,
        child: CameraPreview(controller),
      ),
    );
  }
}
