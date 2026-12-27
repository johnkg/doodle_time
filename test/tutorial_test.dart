import 'package:doodle_time/pages.dart';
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
}
