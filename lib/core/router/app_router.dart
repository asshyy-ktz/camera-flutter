import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/camera/domain/entities/captured_media.dart';
import '../../features/camera/presentation/bloc/camera_bloc.dart';
import '../../features/camera/presentation/pages/camera_page.dart';
import '../../features/camera/presentation/pages/permission_page.dart';
import '../../features/camera/presentation/pages/photo_preview_page.dart';
import '../../features/camera/presentation/pages/video_preview_page.dart';
import '../../features/editor/presentation/pages/editor_page.dart';
import '../../features/gallery/presentation/pages/gallery_page.dart';
import '../constants/app_constants.dart';
import '../di/injection.dart';

/// Central go_router configuration.
class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.permission,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.permission,
        builder: (_, __) => const PermissionPage(),
      ),
      GoRoute(
        path: AppRoutes.camera,
        builder: (_, __) => BlocProvider<CameraBloc>(
          create: (_) => getIt<CameraBloc>(),
          child: const CameraPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.photoPreview,
        builder: (BuildContext context, GoRouterState state) {
          final CapturedMedia media = state.extra! as CapturedMedia;
          return PhotoPreviewPage(media: media);
        },
      ),
      GoRoute(
        path: AppRoutes.videoPreview,
        builder: (BuildContext context, GoRouterState state) {
          final CapturedMedia media = state.extra! as CapturedMedia;
          return VideoPreviewPage(media: media);
        },
      ),
      GoRoute(
        path: AppRoutes.editor,
        builder: (BuildContext context, GoRouterState state) {
          final String imagePath = state.extra! as String;
          return EditorPage(imagePath: imagePath);
        },
      ),
      GoRoute(
        path: AppRoutes.gallery,
        builder: (_, __) => const GalleryPage(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );
}
