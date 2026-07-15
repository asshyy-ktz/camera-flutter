import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// Vertical slider for manual exposure compensation.
class ExposureSlider extends StatelessWidget {
  const ExposureSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    // Guard against degenerate bounds reported by some emulators.
    final double lo = min < max ? min : AppConstants.defaultMinExposure;
    final double hi = min < max ? max : AppConstants.defaultMaxExposure;

    return SizedBox(
      height: 200,
      child: Column(
        children: <Widget>[
          const Icon(Icons.wb_sunny, color: Colors.white, size: 20),
          Expanded(
            child: RotatedBox(
              quarterTurns: 3,
              child: Slider(
                value: value.clamp(lo, hi),
                min: lo,
                max: hi,
                onChanged: onChanged,
              ),
            ),
          ),
          Text(
            value.toStringAsFixed(1),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
