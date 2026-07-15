import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

/// Animated focus ring that appears at the user's tap point and fades out.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.position});

  /// Position in local widget coordinates (pixels), not normalized.
  final Offset position;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.focusRingDuration,
  )..forward();

  late final Animation<double> _scale = Tween<double>(begin: 1.4, end: 1.0)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  late final Animation<double> _opacity = Tween<double>(begin: 1.0, end: 0.0)
      .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0)));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double size = 80;
    return Positioned(
      left: widget.position.dx - size / 2,
      top: widget.position.dy - size / 2,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            return Opacity(
              opacity: _opacity.value,
              child: Transform.scale(scale: _scale.value, child: child),
            );
          },
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}
