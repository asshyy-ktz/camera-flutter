import 'package:get_it/get_it.dart';

import '../../features/camera/data/services/camera_service.dart';
import '../../features/camera/data/services/filter_service.dart';
import '../../features/camera/data/services/storage_service.dart';
import '../../features/camera/presentation/bloc/camera_bloc.dart';
import '../../features/editor/data/services/image_editor_service.dart';
import '../../features/gallery/data/services/gallery_service.dart';
import '../permissions/permission_service.dart';

/// Global service locator.
final GetIt getIt = GetIt.instance;

/// Registers services and factories. Call once from `main()` before `runApp`.
void configureDependencies() {
  // Services — singletons (stateless or intentionally shared hardware owner).
  getIt
    ..registerLazySingleton<PermissionService>(PermissionService.new)
    ..registerLazySingleton<CameraService>(CameraService.new)
    ..registerLazySingleton<StorageService>(StorageService.new)
    ..registerLazySingleton<FilterService>(FilterService.new)
    ..registerLazySingleton<ImageEditorService>(ImageEditorService.new)
    ..registerLazySingleton<GalleryService>(GalleryService.new);

  // Blocs — factories so each screen gets a fresh instance.
  getIt.registerFactory<CameraBloc>(
    () => CameraBloc(
      cameraService: getIt<CameraService>(),
      storageService: getIt<StorageService>(),
      filterService: getIt<FilterService>(),
    ),
  );
}
