import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/camera_settings.dart';
import 'shutter_button.dart';

/// Bottom overlay bar: gallery thumbnail (left), shutter (center),
/// camera switch (right), plus the photo/video mode toggle.
class CameraBottomBar extends StatelessWidget {
  const CameraBottomBar({
    super.key,
    required this.mode,
    required this.isRecording,
    required this.onShutter,
    required this.onSwitchCamera,
    required this.onOpenGallery,
    required this.onModeChanged,
    required this.switchAnimation,
  });

  final CaptureMode mode;
  final bool isRecording;
  final VoidCallback onShutter;
  final VoidCallback onSwitchCamera;
  final VoidCallback onOpenGallery;
  final ValueChanged<CaptureMode> onModeChanged;

  /// 0..1 rotation progress used to animate the switch icon.
  final Animation<double> switchAnimation;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isRecording) _ModeToggle(mode: mode, onModeChanged: onModeChanged),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _RoundIconButton(
                  icon: Icons.photo_library,
                  onTap: isRecording ? null : onOpenGallery,
                ),
                ShutterButton(
                  mode: mode,
                  isRecording: isRecording,
                  onTap: onShutter,
                ),
                RotationTransition(
                  turns: switchAnimation,
                  child: _RoundIconButton(
                    icon: Icons.cameraswitch,
                    onTap: isRecording ? null : onSwitchCamera,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onModeChanged});

  final CaptureMode mode;
  final ValueChanged<CaptureMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        _ModeLabel(
          label: 'PHOTO',
          active: mode == CaptureMode.photo,
          onTap: () => onModeChanged(CaptureMode.photo),
        ),
        const SizedBox(width: 24),
        _ModeLabel(
          label: 'VIDEO',
          active: mode == CaptureMode.video,
          onTap: () => onModeChanged(CaptureMode.video),
        ),
      ],
    );
  }
}

class _ModeLabel extends StatelessWidget {
  const _ModeLabel({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: active ? AppColors.accent : Colors.white60,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          color: Colors.white24,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}
