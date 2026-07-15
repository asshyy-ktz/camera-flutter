import '../../features/camera/domain/entities/color_filter_entity.dart';

/// Catalogue of the built-in color filters.
///
/// Each entry is a 4x5 color matrix laid out row-major:
/// ```
/// [ rR, rG, rB, rA, rOffset,
///   gR, gG, gB, gA, gOffset,
///   bR, bG, bB, bA, bOffset,
///   aR, aG, aB, aA, aOffset ]
/// ```
/// Offsets are in the 0..255 range (as expected by [ColorFilter.matrix]).
class FilterCatalog {
  const FilterCatalog._();

  static const ColorFilterEntity normal = ColorFilterEntity(
    name: 'Normal',
    matrix: <double>[
      1, 0, 0, 0, 0, //
      0, 1, 0, 0, 0, //
      0, 0, 1, 0, 0, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity warm = ColorFilterEntity(
    name: 'Warm',
    matrix: <double>[
      1.1, 0, 0, 0, 10, //
      0, 1.0, 0, 0, 5, //
      0, 0, 0.9, 0, -10, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity cool = ColorFilterEntity(
    name: 'Cool',
    matrix: <double>[
      0.9, 0, 0, 0, -10, //
      0, 1.0, 0, 0, 0, //
      0, 0, 1.1, 0, 10, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity bw = ColorFilterEntity(
    name: 'B&W',
    matrix: <double>[
      0.2126, 0.7152, 0.0722, 0, 0, //
      0.2126, 0.7152, 0.0722, 0, 0, //
      0.2126, 0.7152, 0.0722, 0, 0, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity sepia = ColorFilterEntity(
    name: 'Sepia',
    matrix: <double>[
      0.393, 0.769, 0.189, 0, 0, //
      0.349, 0.686, 0.168, 0, 0, //
      0.272, 0.534, 0.131, 0, 0, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity vintage = ColorFilterEntity(
    name: 'Vintage',
    matrix: <double>[
      0.9, 0.5, 0.1, 0, 0, //
      0.3, 0.8, 0.1, 0, 0, //
      0.2, 0.3, 0.5, 0, 0, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity vivid = ColorFilterEntity(
    name: 'Vivid',
    matrix: <double>[
      1.3, -0.1, -0.1, 0, 0, //
      -0.1, 1.3, -0.1, 0, 0, //
      -0.1, -0.1, 1.3, 0, 0, //
      0, 0, 0, 1, 0, //
    ],
  );

  static const ColorFilterEntity fade = ColorFilterEntity(
    name: 'Fade',
    matrix: <double>[
      0.8, 0.1, 0.1, 0, 30, //
      0.1, 0.8, 0.1, 0, 30, //
      0.1, 0.1, 0.8, 0, 30, //
      0, 0, 0, 1, 0, //
    ],
  );

  /// All filters in display order.
  static const List<ColorFilterEntity> all = <ColorFilterEntity>[
    normal,
    warm,
    cool,
    bw,
    sepia,
    vintage,
    vivid,
    fade,
  ];
}
