import 'package:bloc_test/bloc_test.dart';
import 'package:camera_flutter/features/editor/data/services/image_editor_service.dart';
import 'package:camera_flutter/features/editor/presentation/bloc/editor_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockImageEditorService extends Mock implements ImageEditorService {}

void main() {
  late MockImageEditorService service;
  const String source = '/tmp/original.jpg';

  setUp(() {
    service = MockImageEditorService();
  });

  EditorBloc build() => EditorBloc(service: service, sourcePath: source);

  test('initial state points at the source image', () {
    final EditorBloc bloc = build();
    expect(bloc.state.path, source);
    expect(bloc.state.originalPath, source);
    expect(bloc.state.hasAdjustments, isFalse);
  });

  blocTest<EditorBloc, EditorState>(
    'RotateRequested updates path via the service',
    setUp: () {
      when(() => service.rotate90(source))
          .thenAnswer((_) async => '/tmp/rotated.jpg');
    },
    build: build,
    act: (EditorBloc bloc) => bloc.add(const RotateRequested()),
    expect: () => <Matcher>[
      isA<EditorState>().having((s) => s.processing, 'processing', true),
      isA<EditorState>()
          .having((s) => s.path, 'path', '/tmp/rotated.jpg')
          .having((s) => s.processing, 'processing', false),
    ],
    verify: (_) => verify(() => service.rotate90(source)).called(1),
  );

  blocTest<EditorBloc, EditorState>(
    'AdjustmentsChanged stores values without touching the service',
    build: build,
    act: (EditorBloc bloc) => bloc.add(
      const AdjustmentsChanged(brightness: 20, contrast: 120, saturation: 90),
    ),
    expect: () => <Matcher>[
      isA<EditorState>()
          .having((s) => s.brightness, 'brightness', 20)
          .having((s) => s.contrast, 'contrast', 120)
          .having((s) => s.saturation, 'saturation', 90)
          .having((s) => s.hasAdjustments, 'hasAdjustments', true),
    ],
    verify: (_) => verifyNever(() => service.adjust(any(),
        brightness: any(named: 'brightness'),
        contrast: any(named: 'contrast'),
        saturation: any(named: 'saturation'))),
  );

  blocTest<EditorBloc, EditorState>(
    'EditsReset returns to the original path',
    build: build,
    seed: () => const EditorState(
      path: '/tmp/edited.jpg',
      originalPath: source,
      brightness: 40,
    ),
    act: (EditorBloc bloc) => bloc.add(const EditsReset()),
    expect: () => <Matcher>[
      isA<EditorState>()
          .having((s) => s.path, 'path', source)
          .having((s) => s.brightness, 'brightness', 0),
    ],
  );
}
