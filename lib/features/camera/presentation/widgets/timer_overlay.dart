import 'package:flutter/material.dart';

/// Large animated countdown number shown before a timed capture fires.
class TimerOverlay extends StatelessWidget {
  const TimerOverlay({super.key, required this.value});

  /// The current countdown value; when `<= 0` nothing is shown.
  final int value;

  @override
  Widget build(BuildContext context) {
    if (value <= 0) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: Colors.black38,
          child: Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey<int>(value),
              tween: Tween<double>(begin: 1.6, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (BuildContext context, double scale, Widget? child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: Text(
                '$value',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  shadows: <Shadow>[
                    Shadow(blurRadius: 24, color: Colors.black54),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
