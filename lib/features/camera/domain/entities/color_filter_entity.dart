import 'package:equatable/equatable.dart';

/// A named color filter defined by a 4x5 (20 element) color matrix.
///
/// The same matrix is used both for the real-time preview (via
/// [ColorFilter.matrix] in a `ColorFiltered` widget) and for baking the filter
/// into the saved image with the `image` package.
class ColorFilterEntity extends Equatable {
  const ColorFilterEntity({required this.name, required this.matrix})
      : assert(matrix.length == 20, 'A color matrix must have 20 elements.');

  final String name;
  final List<double> matrix;

  bool get isIdentity => name == 'Normal';

  @override
  List<Object?> get props => <Object?>[name, matrix];
}
