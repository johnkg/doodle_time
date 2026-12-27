import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doodle_time/coach.dart';
import 'package:doodle_time/guided_lesson.dart';
import 'package:doodle_time/guides.dart';
import 'package:doodle_time/learning.dart';
import 'package:doodle_time/lesson_practice.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/techniques.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  final drill = techniques.first.exercises.first;
  final history = CoachHistory.local;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    history.recent.clear();
    history.completed.clear();
  });

  test('all 15 exercises have three drawable steps on the page', () {
    final all = techniques.expand((t) => t.exercises);
    expect(all.map((e) => e.name).toSet(), hasLength(15));
    for (final e in all) {
      expect(e.steps, hasLength(3));
      for (final step in e.steps) {
        final samples = PracticeCheck(step).samples;
        expect(samples, isNotEmpty, reason: e.name);
        expect(
            samples.every(const Rect.fromLTWH(0, 0, 100, 100).contains), isTrue,
            reason: e.name);
      }
    }
  });

  test('corrected practice replaces a miss and progress survives reopening',
      () async {
    final check = PracticeCheck(drill.steps.first)
      ..evaluate([
        [const Offset(12, 20), const Offset(88, 20)]
      ]);
    await history.record(drill, 0, check);
    expect(history.weakest()!.skill, 'Proportions');
    await history.finish(drill);
    final restored = CoachHistory();
    await restored.restore();
    expect(restored.suggested(restored.weakest()!).name, 'Matching circles');
    check.evaluate([
      [const Offset(12, 50), const Offset(88, 50)]
    ]);
    await restored.record(drill, 0, check);
    expect(restored.weakest(), isNull);
    expect(restored.recent, hasLength(1));
    for (final i in [1, 2]) {
      final success = PracticeCheck(drill.steps[i]);
      success.evaluate([success.samples]);
      await restored.record(drill, i, success);
    }
    expect(restored.confident, isTrue);
  });

  Future<void> phone(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: home));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('progress recommends a targeted exercise or a harder drawing',
      (tester) async {
    final miss = PracticeCheck(drill.steps.first)
      ..evaluate([
        [const Offset(12, 20), const Offset(88, 20)]
      ]);
    await history.record(drill, 0, miss);
    await phone(tester, Learning({}, DateTime(2026)));
    expect(find.textContaining('after Equal halves, step 1'), findsOneWidget);
    for (final i in [0, 1, 2]) {
      final success = PracticeCheck(drill.steps[i]);
      success.evaluate([success.samples]);
      await history.record(drill, i, success);
    }
    await tester.pumpWidget(MaterialApp(home: Learning({}, DateTime(2026))));
    await tester.pumpAndSettle();
    expect(find.textContaining('Try a harder drawing'), findsOneWidget);
  });

  const pad = ValueKey('lesson-pad');
  testWidgets('tip direction changes during a single stroke without grading it',
      (tester) async {
    await phone(tester, LineStudy(drill, allowTrace: false));
    await tap(tester, 'Try it');
    final rect = tester.getRect(find.byKey(pad));
    final gesture =
        await tester.startGesture(rect.center - Offset(0, rect.height * .3));
    await tester.pump();
    expect(find.textContaining('Move down'), findsOneWidget);
    await gesture.moveTo(rect.center);
    await tester.pump();
    expect(find.textContaining('On track'), findsOneWidget);
    await gesture.up();
    await tester.tap(find.byTooltip('Mute live tips'));
    await tester.pumpAndSettle();
    expect(find.textContaining('On track'), findsNothing);
    expect(history.recent, isEmpty);
  });

  testWidgets('paper drills complete independently of picture lessons',
      (tester) async {
    await phone(tester, Learning({}, DateTime(2026)));
    for (final label in [
      'Technique academy',
      'Proportions',
      '1. Equal halves',
      'On paper',
      'Next step',
      'Next step',
      'Finish study'
    ]) {
      await tap(tester, label);
    }
    expect(find.text('1 of 3 complete'), findsOneWidget);
    expect(history.recent, isEmpty);
    expect(history.completed, {'Equal halves'});
  });

  testWidgets('a difficult step links to practice and slows playback',
      (tester) async {
    await phone(
        tester, LineStudy(drawingGuides.firstWhere((g) => g.name == 'Sphere')));
    await tap(tester, 'Try it');
    final rect = tester.getRect(find.byKey(pad));
    await tester.dragFrom(
        rect.topLeft + const Offset(12, 12), const Offset(24, 0));
    await tester.pump();
    await tap(tester, 'Check lines');
    final label = 'Practice ${history.suggested(history.recent.first).name}';
    await tap(tester, label);
    expect(find.text('STEP 1 OF 3'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(label), findsOneWidget);
    await tap(tester, 'Next step');
    expect(find.textContaining('Playing at half speed'), findsOneWidget);
  });
}
