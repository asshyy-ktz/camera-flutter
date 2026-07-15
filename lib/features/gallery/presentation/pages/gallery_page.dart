import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../data/services/gallery_service.dart';
import '../bloc/gallery_cubit.dart';
import '../widgets/photo_grid.dart';

/// Device photo grid. Tapping an image opens it in the editor.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GalleryCubit>(
      create: (_) => GalleryCubit(service: getIt<GalleryService>())..load(),
      child: const _GalleryView(),
    );
  }
}

class _GalleryView extends StatelessWidget {
  const _GalleryView();

  Future<void> _openInEditor(BuildContext context, AssetEntity asset) async {
    final String? path = await context.read<GalleryCubit>().resolve(asset);
    if (path != null && context.mounted) {
      context.push(AppRoutes.editor, extra: path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: BlocBuilder<GalleryCubit, GalleryState>(
        builder: (BuildContext context, GalleryState state) {
          switch (state.status) {
            case GalleryStatus.initial:
            case GalleryStatus.loading:
              return const LoadingIndicator(message: 'Loading photos…');
            case GalleryStatus.permissionDenied:
              return ErrorView(
                message: 'Photo library access is needed to browse your '
                    'photos.',
                retryLabel: 'Open Settings',
                onRetry: PhotoManager.openSetting,
              );
            case GalleryStatus.error:
              return ErrorView(
                message: state.error ?? 'Could not load photos.',
                onRetry: () => context.read<GalleryCubit>().load(),
              );
            case GalleryStatus.loaded:
              if (state.assets.isEmpty) {
                return const Center(
                  child: Text('No photos found',
                      style: TextStyle(color: Colors.white54)),
                );
              }
              return PhotoGrid(
                assets: state.assets,
                onTap: (AssetEntity asset) => _openInEditor(context, asset),
              );
          }
        },
      ),
    );
  }
}
