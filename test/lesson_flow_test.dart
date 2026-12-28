import 'package:doodle_time/guided_lesson.dart';
import 'package:doodle_time/guides.dart';
import 'package:doodle_time/lesson_draft.dart';
import 'package:doodle_time/lesson_practice.dart';
import 'package:doodle_time/main.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/portfolio.dart';
import 'package:doodle_time/techniques.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Portfolio.scope = '';
  });
  test(
      'draft keeps Master work separate by profile and ignores bad coordinates',
      () async {
    final guide = drawingGuides.first;
    final saved = LessonDraft(guide, true)
      ..step = 2
      ..furthest = 3;
    final layers = List.generate(guide.steps.length, (_) => <PracticeStroke>[]);
    layers[2].add([const Offset(22.25, 60)]);
    await saved.write(saved.encode(layers));
    expect((await LessonDraft.latest())!.master, isTrue);
    expect(await LessonDraft(guide, false).read(), isFalse);
    Portfolio.scope = 'another.';
    expect(await LessonDraft.latest(), isNull);
    expect(await LessonDraft(guide, true).read(), isFalse);
    Portfolio.scope = '';
    final restored = LessonDraft(guide, true);
    expect(await restored.read(), isTrue);
    expect(restored.furthest, 3);
    expect(restored.layers[2].single.single, const Offset(22.25, 60));
    layers[2].first.add(const Offset(-5, 0));
    await saved.write(saved.encode(layers));
    expect(await LessonDraft(guide, true).read(), isFalse);
  });
  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  final pad = find.byKey(const ValueKey('lesson-pad'));
  PracticePainter paint(WidgetTester t) => t
      .widget<CustomPaint>(
          find.descendant(of: pad, matching: find.byType(CustomPaint)))
      .painter as PracticePainter;
  testWidgets(
      'resume from home restores marks and supports undo, redo and comparison',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(const KidsDrawApp());
    await t.pumpAndSettle();
    await press(t, find.text('Start · Sphere'));
    await press(t, find.text('Interactive tutorial'));
    await t.tap(find.byTooltip('Show this part'));
    await t.pump(const Duration(milliseconds: 400));
    expect(paint(t).strokes.first, isEmpty);
    await t.dragFrom(t.getCenter(pad), const Offset(48, 8));
    await t.pumpAndSettle();
    final end = paint(t).strokes.first.single.last;
    await t.pageBack();
    await t.pumpAndSettle();
    expect((await LessonDraft.latest())?.guide.name, 'Sphere');
    await t.drag(find.byType(ListView).first, const Offset(0, 1600));
    await t.pumpAndSettle();
    await press(t, find.text('Resume Sphere'));
    expect(find.text('Lesson resumed'), findsOneWidget);
    expect((paint(t).strokes.first.single.last - end).distance, lessThan(.01));
    await press(t, find.byTooltip('Undo stroke'));
    expect(paint(t).strokes.first, isEmpty);
    await press(t, find.byTooltip('Redo stroke'));
    expect(paint(t).strokes.first, hasLength(1));
    await press(t, find.byTooltip('Retry step'));
    expect(paint(t).strokes.first, isEmpty);
    await press(t, find.byTooltip('Redo stroke'));
    expect(paint(t).strokes.first, hasLength(1));
    await press(t, find.text('Check lines'));
    await press(t, find.text('Compare lines'));
    expect(find.text('My lines'), findsOneWidget);
    await press(t, find.text('Overlay'));
    expect(find.text('Less guide'), findsOneWidget);
    await t.drag(find.byType(Slider), const Offset(85, 0));
    await t.pumpAndSettle();
    expect(t.widget<Slider>(find.byType(Slider)).value, greaterThan(.5));
    await press(t, find.text('Back to lesson'));
    expect(paint(t).strokes.first, hasLength(1));
  });
  testWidgets('paper exercise resumes on the right step and clears on finish',
      (t) async {
    final drill = techniques.first.exercises.first;
    Future<void> open() async {
      await t.pumpWidget(MaterialApp(home: LineStudy(drill, key: UniqueKey())));
      await t.pumpAndSettle();
    }

    await open();
    await press(t, find.text('On paper'));
    await press(t, find.text('Next step'));
    await open();
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    await press(t, find.text('Next step'));
    await press(t, find.text('Finish study'));
    expect(await LessonDraft(drill, false).read(), isFalse);
  });
}
