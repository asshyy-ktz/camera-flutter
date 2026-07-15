import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

/// Reads device media via `photo_manager` (grid) and `image_picker` (single
/// pick), keeping the plugins out of the presentation layer.
class GalleryService {
  GalleryService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Requests library access. Returns whether access (full or limited) exists.
  Future<bool> hasAccess() async {
    final PermissionState state = await PhotoManager.requestPermissionExtend();
    return state.hasAccess;
  }

  /// Loads a page of recent images as [AssetEntity]s for the grid.
  Future<List<AssetEntity>> recentImages({int page = 0, int size = 60}) async {
    final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );
    if (paths.isEmpty) return <AssetEntity>[];
    return paths.first.getAssetListPaged(page: page, size: size);
  }

  /// Simple single-image pick via the OS picker. Returns a file path or null.
  Future<String?> pickImage() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.gallery);
    return file?.path;
  }

  /// Resolves an [AssetEntity] to a readable file path.
  Future<String?> resolvePath(AssetEntity asset) async {
    final file = await asset.file;
    return file?.path;
  }
}
