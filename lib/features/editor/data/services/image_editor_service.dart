import 'dart:io';
import 'dart:ui' show Color;

import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Wraps `image_cropper` (native crop/rotate UI) and the `image` package
/// (in-process pixel adjustments) behind a single editor-facing API.
class ImageEditorService {
  ImageEditorService();

  /// Monotonic counter guaranteeing every edit writes to a fresh path, so the
  /// preview's `ValueKey(path)` always changes and the image reloads.
  int _seq = 0;

  /// Opens the native cropper with a set of preset aspect ratios.
  /// Returns the cropped file path, or null if the user cancelled.
  Future<String?> crop(String sourcePath) async {
    // In image_cropper 8.x the aspect-ratio presets live inside the
    // per-platform UI settings, not as a top-level parameter.
    const List<CropAspectRatioPreset> presets = <CropAspectRatioPreset>[
      CropAspectRatioPreset.original,
      CropAspectRatioPreset.square,
      CropAspectRatioPreset.ratio4x3,
      CropAspectRatioPreset.ratio16x9,
    ];

    final CroppedFile? cropped = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      uiSettings: <PlatformUiSettings>[
        AndroidUiSettings(
          toolbarTitle: 'Crop',
          toolbarColor: const Color(0xFF0A0A0A),
          toolbarWidgetColor: const Color(0xFFFFFFFF),
          lockAspectRatio: false,
          aspectRatioPresets: presets,
        ),
        IOSUiSettings(title: 'Crop', aspectRatioPresets: presets),
      ],
    );
    return cropped?.path;
  }

  Future<String> rotate90(String sourcePath) =>
      _transform(sourcePath, (img.Image i) => img.copyRotate(i, angle: 90));

  Future<String> flipHorizontal(String sourcePath) =>
      _transform(sourcePath, (img.Image i) => img.flipHorizontal(i));

  Future<String> flipVertical(String sourcePath) =>
      _transform(sourcePath, (img.Image i) => img.flipVertical(i));

  /// Applies brightness/contrast/saturation in a single pass.
  ///
  /// - [brightness]: -100..100
  /// - [contrast]: 0..200 (100 = no change)
  /// - [saturation]: 0..200 (100 = no change)
  Future<String> adjust(
    String sourcePath, {
    required double brightness,
    required double contrast,
    required double saturation,
  }) {
    return _transform(sourcePath, (img.Image image) {
      return img.adjustColor(
        image,
        brightness: 1.0 + (brightness / 100.0),
        contrast: contrast / 100.0,
        saturation: saturation / 100.0,
      );
    });
  }

  Future<String> _transform(
    String sourcePath,
    img.Image Function(img.Image) op,
  ) async {
    final img.Image? decoded =
        img.decodeImage(await File(sourcePath).readAsBytes());
    if (decoded == null) return sourcePath;
    final img.Image result = op(decoded);

    final Directory dir = await getTemporaryDirectory();
    final String target = p.join(
      dir.path,
      'edit_${p.basenameWithoutExtension(sourcePath)}_${_seq++}.jpg',
    );
    await File(target).writeAsBytes(img.encodeJpg(result, quality: 95));
    return target;
  }
}
