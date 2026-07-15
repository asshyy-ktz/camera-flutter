part of 'editor_bloc.dart';

/// Single, mutable-by-copy state for the editor.
class EditorState extends Equatable {
  const EditorState({
    required this.path,
    required this.originalPath,
    this.brightness = 0,
    this.contrast = 100,
    this.saturation = 100,
    this.processing = false,
    this.error,
  });

  /// Path to the current (latest) rendered image.
  final String path;

  /// The image the editor started from (used by reset).
  final String originalPath;

  final double brightness; // -100..100
  final double contrast; // 0..200
  final double saturation; // 0..200
  final bool processing;
  final Failure? error;

  bool get hasAdjustments =>
      brightness != 0 || contrast != 100 || saturation != 100;

  EditorState copyWith({
    String? path,
    String? originalPath,
    double? brightness,
    double? contrast,
    double? saturation,
    bool? processing,
    Failure? error,
    bool clearError = false,
  }) {
    return EditorState(
      path: path ?? this.path,
      originalPath: originalPath ?? this.originalPath,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      processing: processing ?? this.processing,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        path,
        originalPath,
        brightness,
        contrast,
        saturation,
        processing,
        error,
      ];
}
