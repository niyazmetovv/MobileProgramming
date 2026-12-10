import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('ImplicitDemo box grows mid-animation and settles at 220',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midSize = tester.getSize(find.byType(AnimatedContainer));
    expect(midSize.width, greaterThan(100));
    expect(midSize.width, lessThan(220));

    await tester.pumpAndSettle();
    final endSize = tester.getSize(find.byType(AnimatedContainer));
    expect(endSize.width, 220);
  });

  testWidgets('ImplicitDemo AnimatedOpacity FadeTransition reaches 1.0',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('ExplicitDemo shows 50 % after 1 second of forward playback',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('StaggeredDemo container reaches width 200 after pumpAndSettle',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final box = find.descendant(
      of: find.byType(Center),
      matching: find.byType(Container),
    );
    expect(tester.getSize(box).width, 200);
  });

  testWidgets('AnimatedListDemo adds Item 4 and removes it on delete',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Item 4'), findsOneWidget);

    final deleteButton = find.descendant(
      of: find.widgetWithText(ListTile, 'Item 4'),
      matching: find.byIcon(Icons.delete),
    );
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('HeroDemo navigates to HeroDetail with box-0 app bar',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  test('RingPainter shouldRepaint only when sweep or color changes', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for 1 second and renders WavePainter',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));

    await tester.pump(const Duration(seconds: 1));

    final hasWave = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .any((paint) => paint.painter is WavePainter);
    expect(hasWave, isTrue);
  });
}
