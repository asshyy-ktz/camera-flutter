import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/camera_settings.dart';

/// The central capture button. Renders differently for photo vs. video mode,
/// and morphs into a "stop" square while recording.
class ShutterButton extends StatelessWidget {
  const ShutterButton({
    super.key,
    required this.mode,
    required this.isRecording,
    required this.onTap,
  });

  final CaptureMode mode;
  final bool isRecording;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isVideo = mode == CaptureMode.video;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isRecording ? 28 : 60,
            height: isRecording ? 28 : 60,
            decoration: BoxDecoration(
              color: isVideo || isRecording ? AppColors.recording : Colors.white,
              borderRadius: BorderRadius.circular(isRecording ? 6 : 40),
            ),
          ),
        ),
      ),
    );
  }
}
