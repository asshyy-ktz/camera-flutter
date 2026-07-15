import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/errors/exceptions.dart';

/// Persists captured media to a private app directory and, on request, to the
/// device gallery via `photo_manager`.
class StorageService {
  const StorageService();

  /// Copies [sourcePath] into the app's documents directory with a stable
  /// name and returns the new path. Used to move temp captures somewhere the
  /// editor can safely read/overwrite.
  Future<String> persistToAppDir(String sourcePath, {String? filename}) async {
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      final String name = filename ?? p.basename(sourcePath);
      final String target = p.join(dir.path, name);
      await File(sourcePath).copy(target);
      return target;
    } on FileSystemException catch (e) {
      throw StorageException(e.message);
    }
  }

  /// Saves an image file to the device gallery. Returns whether it succeeded.
  Future<bool> savePhotoToGallery(String path) async {
    return _saveToGallery(
      () => PhotoManager.editor.saveImageWithPath(
        path,
        title: p.basename(path),
      ),
    );
  }

  /// Saves a video file to the device gallery. Returns whether it succeeded.
  Future<bool> saveVideoToGallery(String path) async {
    return _saveToGallery(
      () => PhotoManager.editor.saveVideo(
        File(path),
        title: p.basename(path),
      ),
    );
  }

  Future<bool> _saveToGallery(Future<AssetEntity?> Function() saver) async {
    try {
      final PermissionState state =
          await PhotoManager.requestPermissionExtend();
      if (!state.hasAccess) {
        throw const StorageException('Gallery access was not granted.');
      }
      final AssetEntity? asset = await saver();
      return asset != null;
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to save to gallery: $e');
    }
  }
}
