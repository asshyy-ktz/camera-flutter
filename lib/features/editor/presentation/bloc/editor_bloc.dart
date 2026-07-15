import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../data/services/image_editor_service.dart';

part 'editor_event.dart';
part 'editor_state.dart';

/// Drives the image editor: crop, rotate, flip and color adjustments.
///
/// Each successful operation writes a new file and updates [EditorState.path]
/// so the preview always points at the latest result.
class EditorBloc extends Bloc<EditorEvent, EditorState> {
  EditorBloc({required ImageEditorService service, required String sourcePath})
      : _service = service,
        super(EditorState(path: sourcePath, originalPath: sourcePath)) {
    on<CropRequested>(_onCrop);
    on<RotateRequested>(_onRotate);
    on<FlipHorizontalRequested>(_onFlipH);
    on<FlipVerticalRequested>(_onFlipV);
    on<AdjustmentsChanged>(_onAdjust);
    on<AdjustmentsCommitted>(_onCommit);
    on<EditsReset>(_onReset);
  }

  final ImageEditorService _service;

  Future<void> _run(
    Emitter<EditorState> emit,
    Future<String> Function() op,
  ) async {
    emit(state.copyWith(processing: true, clearError: true));
    try {
      final String path = await op();
      emit(state.copyWith(path: path, processing: false));
    } on StorageException catch (e) {
      emit(state.copyWith(processing: false, error: StorageFailure(e.message)));
    } catch (e) {
      emit(state.copyWith(processing: false, error: UnknownFailure('$e')));
    }
  }

  Future<void> _onCrop(CropRequested event, Emitter<EditorState> emit) async {
    emit(state.copyWith(processing: true, clearError: true));
    final String? cropped = await _service.crop(state.path);
    emit(state.copyWith(
      path: cropped ?? state.path,
      processing: false,
    ));
  }

  Future<void> _onRotate(RotateRequested event, Emitter<EditorState> emit) =>
      _run(emit, () => _service.rotate90(state.path));

  Future<void> _onFlipH(
    FlipHorizontalRequested event,
    Emitter<EditorState> emit,
  ) =>
      _run(emit, () => _service.flipHorizontal(state.path));

  Future<void> _onFlipV(
    FlipVerticalRequested event,
    Emitter<EditorState> emit,
  ) =>
      _run(emit, () => _service.flipVertical(state.path));

  /// Live slider changes: only update the in-memory values (cheap). The pixel
  /// pass runs on commit to avoid re-encoding the file on every drag frame.
  void _onAdjust(AdjustmentsChanged event, Emitter<EditorState> emit) {
    emit(state.copyWith(
      brightness: event.brightness,
      contrast: event.contrast,
      saturation: event.saturation,
    ));
  }

  Future<void> _onCommit(
    AdjustmentsCommitted event,
    Emitter<EditorState> emit,
  ) async {
    if (!state.hasAdjustments) return;
    await _run(
      emit,
      () async {
        final String path = await _service.adjust(
          state.path,
          brightness: state.brightness,
          contrast: state.contrast,
          saturation: state.saturation,
        );
        return path;
      },
    );
    emit(state.copyWith(
      brightness: 0,
      contrast: 100,
      saturation: 100,
    ));
  }

  void _onReset(EditsReset event, Emitter<EditorState> emit) {
    emit(EditorState(path: state.originalPath, originalPath: state.originalPath));
  }
}
