import 'package:camera_flutter/core/constants/filter_constants.dart';
import 'package:camera_flutter/features/camera/domain/entities/color_filter_entity.dart';
import 'package:camera_flutter/features/camera/presentation/widgets/filter_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('renders a label for every filter', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      FilterStrip(selected: FilterCatalog.normal, onSelected: (_) {}),
    ));

    for (final ColorFilterEntity filter in FilterCatalog.all) {
      expect(find.text(filter.name), findsOneWidget);
    }
  });

  testWidgets('tapping a filter invokes the callback',
      (WidgetTester tester) async {
    ColorFilterEntity? selected;
    await tester.pumpWidget(wrap(
      FilterStrip(
        selected: FilterCatalog.normal,
        onSelected: (ColorFilterEntity f) => selected = f,
      ),
    ));

    await tester.tap(find.text('Sepia'));
    await tester.pump();

    expect(selected, FilterCatalog.sepia);
  });
}
