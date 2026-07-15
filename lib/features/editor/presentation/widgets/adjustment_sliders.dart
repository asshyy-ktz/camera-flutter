import 'package:flutter/material.dart';

/// Brightness / contrast / saturation sliders for the editor.
class AdjustmentSliders extends StatelessWidget {
  const AdjustmentSliders({
    super.key,
    required this.brightness,
    required this.contrast,
    required this.saturation,
    required this.onChanged,
    required this.onCommit,
  });

  final double brightness;
  final double contrast;
  final double saturation;

  /// Called live as any slider moves: (brightness, contrast, saturation).
  final void Function(double brightness, double contrast, double saturation)
      onChanged;

  /// Called when the user releases a slider (bake into the file).
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _LabeledSlider(
          label: 'Brightness',
          value: brightness,
          min: -100,
          max: 100,
          onChanged: (double v) => onChanged(v, contrast, saturation),
          onCommit: onCommit,
        ),
        _LabeledSlider(
          label: 'Contrast',
          value: contrast,
          min: 0,
          max: 200,
          onChanged: (double v) => onChanged(brightness, v, saturation),
          onCommit: onCommit,
        ),
        _LabeledSlider(
          label: 'Saturation',
          value: saturation,
          min: 0,
          max: 200,
          onChanged: (double v) => onChanged(brightness, contrast, v),
          onCommit: onCommit,
        ),
      ],
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onCommit,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 92,
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
            onChangeEnd: (_) => onCommit(),
          ),
        ),
      ],
    );
  }
}
