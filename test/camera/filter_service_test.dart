import 'package:camera_flutter/core/constants/filter_constants.dart';
import 'package:camera_flutter/features/camera/data/services/filter_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('FilterService.applyMatrix', () {
    late img.Image source;

    setUp(() {
      // A 2x2 image with a single mid-gray pixel to reason about easily.
      source = img.Image(width: 2, height: 2);
      for (final img.Pixel px in source) {
        px.setRgba(100, 150, 200, 255);
      }
    });

    test('identity (Normal) matrix leaves pixels unchanged', () {
      final img.Image out =
          FilterService.applyMatrix(source, FilterCatalog.normal.matrix);
      final img.Pixel px = out.getPixel(0, 0);
      expect(px.r, 100);
      expect(px.g, 150);
      expect(px.b, 200);
    });

    test('B&W matrix produces equal RGB channels (grayscale)', () {
      final img.Image out =
          FilterService.applyMatrix(source, FilterCatalog.bw.matrix);
      final img.Pixel px = out.getPixel(0, 0);
      expect(px.r, px.g);
      expect(px.g, px.b);
    });

    test('values are clamped into the 0..255 range', () {
      // Vivid boosts contrast heavily; ensure nothing overflows.
      final img.Image bright = img.Image(width: 1, height: 1);
      bright.getPixel(0, 0).setRgba(255, 255, 255, 255);

      final img.Image out =
          FilterService.applyMatrix(bright, FilterCatalog.vivid.matrix);
      final img.Pixel px = out.getPixel(0, 0);

      expect(px.r, inInclusiveRange(0, 255));
      expect(px.g, inInclusiveRange(0, 255));
      expect(px.b, inInclusiveRange(0, 255));
    });

    test('sepia shifts toward warm tones (r >= b)', () {
      final img.Image out =
          FilterService.applyMatrix(source, FilterCatalog.sepia.matrix);
      final img.Pixel px = out.getPixel(0, 0);
      expect(px.r >= px.b, isTrue);
    });
  });

  group('FilterCatalog', () {
    test('every filter defines a valid 20-element matrix', () {
      for (final filter in FilterCatalog.all) {
        expect(filter.matrix.length, 20, reason: '${filter.name} matrix size');
      }
    });

    test('exposes 8 filters with Normal first', () {
      expect(FilterCatalog.all.length, 8);
      expect(FilterCatalog.all.first.name, 'Normal');
      expect(FilterCatalog.all.first.isIdentity, isTrue);
    });
  });
}
