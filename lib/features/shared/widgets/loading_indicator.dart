import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

/// Centered spinner with an optional message, used while the camera warms up.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(color: AppColors.accent),
          if (message != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(message!, style: const TextStyle(color: Colors.white70)),
          ],
        ],
      ),
    );
  }
}
