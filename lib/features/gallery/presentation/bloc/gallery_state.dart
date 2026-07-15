part of 'gallery_cubit.dart';

enum GalleryStatus { initial, loading, loaded, permissionDenied, error }

class GalleryState extends Equatable {
  const GalleryState({
    this.status = GalleryStatus.initial,
    this.assets = const <AssetEntity>[],
    this.error,
  });

  final GalleryStatus status;
  final List<AssetEntity> assets;
  final String? error;

  GalleryState copyWith({
    GalleryStatus? status,
    List<AssetEntity>? assets,
    String? error,
  }) {
    return GalleryState(
      status: status ?? this.status,
      assets: assets ?? this.assets,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, assets, error];
}
