import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../data/services/storage_service.dart';
import '../../domain/entities/captured_media.dart';

/// Plays back a recorded video with "Retake" and "Use Video".
class VideoPreviewPage extends StatefulWidget {
  const VideoPreviewPage({super.key, required this.media});

  final CapturedMedia media;

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  final StorageService _storage = getIt<StorageService>();
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.media.path))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _initialized = true);
        _controller
          ..setLooping(true)
          ..play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _useVideo() async {
    setState(() => _saving = true);
    try {
      final bool saved = await _storage.saveVideoToGallery(widget.media.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(saved ? 'Saved to gallery' : 'Could not save')),
      );
      context.pop(widget.media.copyWith(savedToGallery: saved));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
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
          Center(
            child: _initialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const CircularProgressIndicator(color: AppColors.accent),
          ),
          if (_initialized)
            Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () => setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                }),
                child: AnimatedOpacity(
                  opacity: _controller.value.isPlaying ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.play_circle_fill,
                    color: Colors.white70,
                    size: 72,
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.replay, color: Colors.white),
                      label: const Text('Retake',
                          style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton.icon(
                      onPressed: _saving ? null : _useVideo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Use Video'),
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
