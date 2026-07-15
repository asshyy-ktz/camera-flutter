import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../data/services/image_editor_service.dart';
import '../bloc/editor_bloc.dart';
import '../widgets/adjustment_sliders.dart';

/// Image editor screen. Provides its own [EditorBloc] scoped to [imagePath].
class EditorPage extends StatelessWidget {
  const EditorPage({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EditorBloc>(
      create: (_) => EditorBloc(
        service: getIt<ImageEditorService>(),
        sourcePath: imagePath,
      ),
      child: const _EditorView(),
    );
  }
}

class _EditorView extends StatelessWidget {
  const _EditorView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Edit'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Reset',
            onPressed: () => context.read<EditorBloc>().add(const EditsReset()),
          ),
          Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () =>
                  context.pop(context.read<EditorBloc>().state.path),
              child: const Text('Done',
                  style: TextStyle(color: AppColors.accent)),
            ),
          ),
        ],
      ),
      body: BlocBuilder<EditorBloc, EditorState>(
        builder: (BuildContext context, EditorState state) {
          final EditorBloc bloc = context.read<EditorBloc>();
          return Column(
            children: <Widget>[
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Center(
                      // Key on path so the image reloads after each edit.
                      child: Image.file(
                        File(state.path),
                        key: ValueKey<String>(state.path),
                      ),
                    ),
                    if (state.processing)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Colors.black38,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        _Tool(
                          icon: Icons.crop,
                          label: 'Crop',
                          onTap: () => bloc.add(const CropRequested()),
                        ),
                        _Tool(
                          icon: Icons.rotate_90_degrees_cw,
                          label: 'Rotate',
                          onTap: () => bloc.add(const RotateRequested()),
                        ),
                        _Tool(
                          icon: Icons.flip,
                          label: 'Flip H',
                          onTap: () =>
                              bloc.add(const FlipHorizontalRequested()),
                        ),
                        _Tool(
                          icon: Icons.flip_camera_android,
                          label: 'Flip V',
                          onTap: () => bloc.add(const FlipVerticalRequested()),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: AdjustmentSliders(
                        brightness: state.brightness,
                        contrast: state.contrast,
                        saturation: state.saturation,
                        onChanged: (double b, double c, double s) =>
                            bloc.add(AdjustmentsChanged(
                          brightness: b,
                          contrast: c,
                          saturation: s,
                        )),
                        onCommit: () => bloc.add(const AdjustmentsCommitted()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
