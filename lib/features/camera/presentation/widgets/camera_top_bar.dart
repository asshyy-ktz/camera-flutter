import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/camera_settings.dart';

/// Top overlay bar: close, flash, timer and grid toggles.
class CameraTopBar extends StatelessWidget {
  const CameraTopBar({
    super.key,
    required this.settings,
    required this.onClose,
    required this.onFlash,
    required this.onTimer,
    required this.onGrid,
  });

  final CameraSettings settings;
  final VoidCallback onClose;
  final VoidCallback onFlash;
  final VoidCallback onTimer;
  final VoidCallback onGrid;

  IconData get _flashIcon {
    switch (settings.flashMode) {
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.torch:
        return Icons.highlight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: onClose,
            ),
            Row(
              children: <Widget>[
                IconButton(
                  icon: Icon(_flashIcon, color: Colors.white),
                  onPressed: onFlash,
                ),
                _TimerButton(seconds: settings.timerSeconds, onTap: onTimer),
                IconButton(
                  icon: Icon(
                    settings.gridEnabled ? Icons.grid_on : Icons.grid_off,
                    color: settings.gridEnabled ? AppColors.accent : Colors.white,
                  ),
                  onPressed: onGrid,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerButton extends StatelessWidget {
  const _TimerButton({required this.seconds, required this.onTap});

  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (seconds == 0) {
      return IconButton(
        icon: const Icon(Icons.timer_off, color: Colors.white),
        onPressed: onTap,
      );
    }
    return TextButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.timer, color: AppColors.accent, size: 20),
      label: Text(
        '${seconds}s',
        style: const TextStyle(color: AppColors.accent),
      ),
    );
  }
}
