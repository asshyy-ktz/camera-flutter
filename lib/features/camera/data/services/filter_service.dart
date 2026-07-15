import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/color_filter_entity.dart';

/// Bakes a [ColorFilterEntity] into an image file.
///
/// The same 4x5 matrix that drives the live `ColorFiltered` preview is applied
/// pixel-by-pixel here so the saved photo matches what the user saw.
class FilterService {
  const FilterService();

  /// Applies [filter] to the image at [sourcePath] and writes the result to a
  /// new file, returning its path. Identity filters short-circuit and return
  /// the original path untouched.
  Future<String> applyToFile(String sourcePath, ColorFilterEntity filter) async {
    if (filter.isIdentity) return sourcePath;

    final File source = File(sourcePath);
    final img.Image? decoded = img.decodeImage(await source.readAsBytes());
    if (decoded == null) return sourcePath;

    final img.Image output = applyMatrix(decoded, filter.matrix);

    final Directory dir = await getTemporaryDirectory();
    final String target = p.join(
      dir.path,
      '${p.basenameWithoutExtension(sourcePath)}_${filter.name.toLowerCase()}.jpg',
    );
    await File(target).writeAsBytes(img.encodeJpg(output, quality: 95));
    return target;
  }

  /// Pure transform: applies a 4x5 color [matrix] to every pixel of [src].
  ///
  /// Exposed (and static) so it can be unit-tested without any file I/O.
  static img.Image applyMatrix(img.Image src, List<double> matrix) {
    assert(matrix.length == 20, 'A color matrix must have 20 elements.');
    final img.Image out = img.Image.from(src);

    for (final img.Pixel px in out) {
      final double r = px.r.toDouble();
      final double g = px.g.toDouble();
      final double b = px.b.toDouble();
      final double a = px.a.toDouble();

      final num nr = matrix[0] * r +
          matrix[1] * g +
          matrix[2] * b +
          matrix[3] * a +
          matrix[4];
      final num ng = matrix[5] * r +
          matrix[6] * g +
          matrix[7] * b +
          matrix[8] * a +
          matrix[9];
      final num nb = matrix[10] * r +
          matrix[11] * g +
          matrix[12] * b +
          matrix[13] * a +
          matrix[14];
      final num na = matrix[15] * r +
          matrix[16] * g +
          matrix[17] * b +
          matrix[18] * a +
          matrix[19];

      px
        ..r = nr.clamp(0, 255).toInt()
        ..g = ng.clamp(0, 255).toInt()
        ..b = nb.clamp(0, 255).toInt()
        ..a = na.clamp(0, 255).toInt();
    }
    return out;
  }
}
