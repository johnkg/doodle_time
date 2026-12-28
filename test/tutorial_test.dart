import 'package:doodle_time/pages.dart';
import 'package:doodle_time/drawing_coach.dart';
import 'package:doodle_time/stroke_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doodle_time/guided_lesson.dart';
import 'package:doodle_time/techniques.dart';
import 'package:doodle_time/tutorial.dart';
import 'package:doodle_time/lesson_practice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  final drill = techniques.first.exercises.first;
  test('tutorial follows unfinished sections and supports undo', () {
    final t = Tutorial(PracticeCheck(drill.steps.first));
    expect(t.part, 0);
    t.update([
      [const Offset(12, 20), const Offset(88, 20)]
    ]);
    expect(t.part, 0);
    t.update([
      [const Offset(12, 50), const Offset(88, 50)]
    ]);
    expect(t.done, isTrue);
    t.update([]);
    expect(t.part, 0);
  });
  testWidgets('tutorial advances on lift, undo and exit preserve practice',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: LineStudy(drill)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Interactive tutorial'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Part 1 of'), findsOneWidget);
    final rect = tester.getRect(find.byKey(const ValueKey('lesson-pad')));
    await tester.dragFrom(rect.centerLeft + Offset(.12 * rect.width, 0),
        Offset(.32 * rect.width, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Part 2 of'), findsOneWidget);
    await tester.dragFrom(rect.centerLeft + Offset(.44 * rect.width, 0),
        Offset(.44 * rect.width, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('every section'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo stroke'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Part 2 of'), findsOneWidget);
    await tester.tap(find.text('Exit tutorial'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Part 2 of'), findsNothing);
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Check lines'))
            .onPressed,
        isNotNull);
  });

  test('model distinguishes translation from size and missing marks', () {
    final points = PracticeCheck(drill.steps.first).samples;
    expect(classify(features(points, points)), PatternType.aligned);
    expect(
        classify(features(
            points, points.map((p) => p + const Offset(0, 12)).toList())),
        PatternType.shifted);
    expect(classify(features(points, points.take(10).toList())),
        PatternType.unfinished);
    final scaled =
        points.map((p) => Offset(50 + (p.dx - 50) * .65, p.dy)).toList();
    expect(classify(features(points, scaled)), PatternType.smaller);
    expect(classify(List.filled(9, 1.0)), isNull);
  });

  test('review uses the measured check when input is sparse', () {
    final check = PracticeCheck(drill.steps.first);
    final marks = [
      [const Offset(20, 40)]
    ];
    final text = check.evaluate(marks);
    expect(Review.analyze(check, marks, text).tip, text);
  });

  testWidgets('AI review explains a shifted stroke and guides a retry',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: LineStudy(drill)));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Try it');
    final rect = tester.getRect(find.byKey(const ValueKey('lesson-pad')));
    await tester.dragFrom(
        rect.topLeft + Offset(rect.width * .12, rect.height * .34),
        Offset(.76 * rect.width, 0));
    await tester.pumpAndSettle();
    await tap('Check lines');
    await tap('AI drawing coach');
    expect(find.text('Move a little down'), findsOneWidget);
    await tap('Guide me through it');
    expect(find.textContaining('Part 1 of'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo stroke'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Check lines'))
            .onPressed,
        isNull);
  });
}
