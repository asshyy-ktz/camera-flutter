import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/permissions/permission_service.dart';

/// Onboarding gate that requests camera (and microphone) access before the
/// live camera can be shown. Handles the permanently-denied state with a link
/// to system settings.
class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key});

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage> {
  final PermissionService _permissions = getIt<PermissionService>();
  PermissionResult? _result;
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _request());
  }

  Future<void> _request() async {
    setState(() => _requesting = true);
    final PermissionResult camera = await _permissions.requestCamera();
    // Microphone is needed for video; request it but don't block on denial.
    await _permissions.requestMicrophone();

    if (!mounted) return;
    setState(() {
      _result = camera;
      _requesting = false;
    });

    if (camera == PermissionResult.granted && mounted) {
      context.go(AppRoutes.camera);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool permanentlyDenied =
        _result == PermissionResult.permanentlyDenied;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.photo_camera,
                  size: 72, color: AppColors.accent),
              const SizedBox(height: 24),
              const Text(
                'Camera access required',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                permanentlyDenied
                    ? 'Camera access was denied. Enable it in Settings to '
                        'continue.'
                    : 'This app needs access to your camera and microphone to '
                        'take photos and record video.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 32),
              if (_requesting)
                const CircularProgressIndicator(color: AppColors.accent)
              else
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 12),
                  ),
                  onPressed: permanentlyDenied
                      ? () => _permissions.openSettings()
                      : _request,
                  child: Text(
                      permanentlyDenied ? 'Open Settings' : 'Grant Access'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
