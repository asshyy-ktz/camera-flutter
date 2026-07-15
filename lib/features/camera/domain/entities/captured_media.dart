import 'package:equatable/equatable.dart';

/// The kind of media a capture produced.
enum MediaType { photo, video }

/// A piece of media captured by (or picked into) the app.
class CapturedMedia extends Equatable {
  const CapturedMedia({
    required this.path,
    required this.type,
    this.savedToGallery = false,
    this.duration,
  });

  final String path;
  final MediaType type;
  final bool savedToGallery;

  /// Only set for [MediaType.video].
  final Duration? duration;

  bool get isVideo => type == MediaType.video;
  bool get isPhoto => type == MediaType.photo;

  CapturedMedia copyWith({String? path, bool? savedToGallery}) {
    return CapturedMedia(
      path: path ?? this.path,
      type: type,
      savedToGallery: savedToGallery ?? this.savedToGallery,
      duration: duration,
    );
  }

  @override
  List<Object?> get props => <Object?>[path, type, savedToGallery, duration];
}
