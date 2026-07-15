import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../data/services/gallery_service.dart';

part 'gallery_state.dart';

/// Loads recent device images into a grid, handling the permission gate.
class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit({required GalleryService service})
      : _service = service,
        super(const GalleryState());

  final GalleryService _service;

  Future<void> load() async {
    emit(state.copyWith(status: GalleryStatus.loading));
    try {
      final bool access = await _service.hasAccess();
      if (!access) {
        emit(state.copyWith(status: GalleryStatus.permissionDenied));
        return;
      }
      final List<AssetEntity> assets = await _service.recentImages();
      emit(state.copyWith(status: GalleryStatus.loaded, assets: assets));
    } catch (e) {
      emit(state.copyWith(
        status: GalleryStatus.error,
        error: e.toString(),
      ));
    }
  }

  Future<String?> resolve(AssetEntity asset) => _service.resolvePath(asset);
}
