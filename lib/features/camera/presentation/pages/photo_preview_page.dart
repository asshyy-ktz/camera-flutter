import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../data/services/storage_service.dart';
import '../../domain/entities/captured_media.dart';

/// Shows a freshly captured photo with "Retake", "Edit" and "Use Photo".
class PhotoPreviewPage extends StatefulWidget {
  const PhotoPreviewPage({super.key, required this.media});

  final CapturedMedia media;

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage> {
  final StorageService _storage = getIt<StorageService>();
  bool _saving = false;

  Future<void> _usePhoto() async {
    setState(() => _saving = true);
    try {
      final bool saved = await _storage.savePhotoToGallery(widget.media.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? 'Saved to gallery' : 'Could not save'),
        ),
      );
      // Return the media (marked saved) to the caller and pop to the camera.
      context.pop(widget.media.copyWith(savedToGallery: saved));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Center(child: Image.file(File(widget.media.path))),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _PreviewAction(
                      icon: Icons.replay,
                      label: 'Retake',
                      onTap: () => context.pop(),
                    ),
                    _PreviewAction(
                      icon: Icons.tune,
                      label: 'Edit',
                      onTap: () => context.push(
                        AppRoutes.editor,
                        extra: widget.media.path,
                      ),
                    ),
                    _PreviewAction(
                      icon: Icons.check_circle,
                      label: 'Use Photo',
                      highlighted: true,
                      onTap: _saving ? null : _usePhoto,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_saving)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black38,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewAction extends StatelessWidget {
  const _PreviewAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final Color color = highlighted ? AppColors.accent : Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
