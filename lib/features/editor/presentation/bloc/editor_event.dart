part of 'editor_bloc.dart';

sealed class EditorEvent extends Equatable {
  const EditorEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class CropRequested extends EditorEvent {
  const CropRequested();
}

class RotateRequested extends EditorEvent {
  const RotateRequested();
}

class FlipHorizontalRequested extends EditorEvent {
  const FlipHorizontalRequested();
}

class FlipVerticalRequested extends EditorEvent {
  const FlipVerticalRequested();
}

/// Live slider values (not yet baked into the file).
class AdjustmentsChanged extends EditorEvent {
  const AdjustmentsChanged({
    required this.brightness,
    required this.contrast,
    required this.saturation,
  });

  final double brightness;
  final double contrast;
  final double saturation;

  @override
  List<Object?> get props => <Object?>[brightness, contrast, saturation];
}

/// Bake the current adjustment values into a new file.
class AdjustmentsCommitted extends EditorEvent {
  const AdjustmentsCommitted();
}

class EditsReset extends EditorEvent {
  const EditsReset();
}
