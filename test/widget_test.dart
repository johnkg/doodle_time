import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:doodle_time/coach.dart';
import 'package:doodle_time/daily.dart';
import 'package:doodle_time/portfolio.dart';
import 'package:doodle_time/drawing_controller.dart';
import 'package:doodle_time/drawing_store.dart';
import 'package:doodle_time/guides.dart';
import 'package:doodle_time/line_study.dart';
import 'package:doodle_time/lesson_practice.dart';
import 'package:doodle_time/guided_lesson.dart';
import 'package:doodle_time/main.dart';
import 'package:doodle_time/models.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/parental_gate.dart';
import 'package:doodle_time/speech_service.dart';
import 'package:doodle_time/unlock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryStore implements DrawingStore {
  String? data;

  @override
  Future<String?> load() async => data;

  @override
  Future<void> save(String json) async => data = json;
}

class MemoryProgress implements ProgressStore {
  Set<String> done = {};

  @override
  Future<Set<String>> loadDone() async => {...done};

  @override
  Future<void> saveDone(Set<String> d) async => done = {...d};
}

Future<void> openSketchbook(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sketchbook'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  test('107 coloring pages use separate backgrounds and interiors', () {
    expect(coloringPages, hasLength(107));
    for (final page in coloringPages) {
      expect(page.regions.length, greaterThan(1), reason: page.name);
      expect(page.tile, isNotNull);
    }
    final c = DrawingController()..setPage(coloringPages[1]);
    c.pointerDown(const Offset(50, 50), const Size.square(100));
    expect((c.ops.single as FillOp).region, greaterThan(0));
    c.undo();
    expect(c.ops, isEmpty);
    c.redo();
    expect(c.ops, hasLength(1));
    c.dispose();
  });

  test('saved vector art retains its original fill map', () {
    final c = DrawingController()
      ..decode('{"v":2,"page":"House","ops":[{"t":"f","i":1,"c":4278190080}]}');
    expect(c.page, legacyPages.first);
    expect(c.ops.single, isA<FillOp>());
    final restored = DrawingController()..decode(c.encode());
    expect(restored.page, legacyPages.first);
    c.dispose();
    restored.dispose();
  });
  testWidgets('selecting a coloring picture opens the fill tool',
      (tester) async {
    await tester.runAsync(() async {
      for (final page in coloringPages) {
        await page.tile!.load();
      }
    });
    await openSketchbook(tester, const KidsDrawApp());
    await tester.tap(find.byTooltip('Pictures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Color a picture · 107'));
    // Let the decoded sheet futures finish in the real async zone.
    Future<void> settleSheets() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await settleSheets();
    expect(find.byType(RawImage), findsWidgets);
    await tester.tap(find.text('Fish'));
    await settleSheets();
    expect(find.text('Fill'), findsOneWidget);
    expect(find.text('Drawing library'), findsNothing);
  });

  test('each visible picture has a dedicated guide', () {
    expect(drawingGuides, hasLength(118));
    expect(
        studioChecks.keys, unorderedEquals(drawingGuides.map((g) => g.name)));
    expect(guidesByPicture, hasLength(drawingGuides.length));
    for (final page in coloringPages) {
      expect(guidesByPicture[page.name], isNotNull, reason: page.name);
    }
    expect(guidesByPicture['Boat']?.name, 'Sailboat');
  });

  test('old scenery keeps its original sheet and fills after saving', () {
    final c = DrawingController()
      ..decode(
          '{"v":2,"art":"graphite-1","page":"Ocean sunset","ops":[{"t":"f","i":1,"c":4278190080}]}');
    final restored = DrawingController()..decode(c.encode());
    expect(restored.page!.tile!.asset, endsWith('7-v1.png'));
    expect(restored.ops.single, isA<FillOp>());
    expect(savedColoringPages['Ocean sunset']!.tile!.asset, endsWith('/7.png'));
    restored.dispose();
    c.dispose();
  });

  testWidgets('gallery guides open directly and show a reference',
      (tester) async {
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Color a picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guide').first);
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
    await tester.tap(find.byTooltip('View reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to lesson'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
  });

  test('only one turtle is listed and retired turtle drawings still restore',
      () {
    expect(
        coloringPages
            .where((p) => p.name.toLowerCase().contains('turtle'))
            .single
            .name,
        'Turtle');
    final c = DrawingController()
      ..decode(
          '{"v":2,"art":"graphite-1","page":"Sea turtle","ops":[{"t":"f","i":1,"c":4278190080}]}');
    expect(c.page?.tile?.index, 47);
    expect(c.ops.single, isA<FillOp>());
    c.dispose();
  });

  testWidgets('scenery opens from home and filters the coloring gallery',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scenery').first);
    await tester.pumpAndSettle();
    expect(find.text('Start · Ocean sunset'), findsOneWidget);
    await tester.tap(find.text('Color a picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scenery · 18'));
    await tester.pumpAndSettle();
    expect(find.text('House'), findsNothing);
    for (final g in sceneryCourse.take(9)) {
      expect(find.text(g.name), findsOneWidget);
    }
    await tester.tap(find.text('Ocean sunset'));
    await tester.pumpAndSettle();
    expect(find.text('Fill'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('canvas')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drawing guide'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.undo_rounded))
            .onPressed,
        isNotNull);
  });

  test('Peaks remains replayable for returning artists', () {
    final t = lessonTracks.firstWhere((t) => t.name == 'Scenery');
    expect(lessonAfter(t.guides.first)?.name, 'Peaks');
    expect(isUnlocked(t, 1, {'Peaks'}), isTrue);
    expect(pencilCourse.any((g) => g.name == 'Peaks'), isFalse);
  });

  testWidgets('home opens the same coloring pictures directly', (tester) async {
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Color a picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Butterfly'));
    await tester.pumpAndSettle();
    expect(find.text('Fill'), findsOneWidget);
    expect(find.byTooltip('Pictures'), findsOneWidget);
  });

  testWidgets('sketchbook switches between graphite and colors',
      (tester) async {
    await openSketchbook(tester, const KidsDrawApp());
    await tester.tap(find.text('Colors'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Graphite'));
    await tester.pumpAndSettle();
    expect(find.text('Colors'), findsOneWidget);
    await tester.tap(find.byTooltip('Pictures'));
    await tester.pumpAndSettle();
    expect(find.text('Drawing library'), findsOneWidget);
    await tester.tap(find.text('Sphere'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Drawing study'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
  });

  testWidgets('every line study shows the full guide in eight stages',
      (tester) async {
    for (final g in drawingGuides) {
      final stages = g.steps;
      expect(stages, hasLength(8), reason: g.name);
      expect(stages.map((s) => s.text).toSet(), hasLength(8), reason: g.name);
      for (final step in stages) {
        expect(PracticeCheck(step).samples, isNotEmpty,
            reason: '${g.name}: ${step.text}');
        expect(step.times.last, greaterThan(0));
      }
      expect(
          stages.every((s) => s.text.isNotEmpty && s.shapes.isNotEmpty), isTrue,
          reason: g.name);
      await tester.pumpWidget(MaterialApp(
          home: Row(children: [
        for (int i = 0; i < 8; i++) Expanded(child: StudyArt(g, stage: i))
      ])));
      expect(find.byType(StudyArt), findsNWidgets(8));
      expect(find.byType(Image), findsNothing);
    }
  });
  test(
      'feedback distinguishes placement, proportions, omissions and stray lines',
      () {
    final check = PracticeCheck(GuideStep('box',
        [GuideShape(Path()..addRect(const Rect.fromLTRB(30, 30, 70, 70)))]));
    PracticeStroke box(double l, double t, double r, double b) =>
        [Offset(l, t), Offset(r, t), Offset(r, b), Offset(l, b), Offset(l, t)];
    final exact = box(30, 30, 70, 70);
    expect(check.evaluate([exact]), contains('You followed'));
    expect(check.coverage, 100);
    expect(check.accuracy, 100);
    expect(check.evaluate([box(20, 30, 60, 70)]), contains('right'));
    expect(check.evaluate([box(20, 30, 80, 70)]), contains('Narrow'));
    expect(check.evaluate([box(30, 40, 70, 60)]), contains('taller'));
    expect(check.evaluate([box(40, 40, 60, 60)]), contains('larger'));
    expect(check.evaluate([exact.sublist(0, 4)]), contains('orange dots'));
    expect(check.missed, isNotEmpty);
    expect(
        check.evaluate([
          exact,
          [const Offset(30, 30), const Offset(70, 70), const Offset(30, 30)]
        ]),
        contains('shorter'));
    expect(check.coverage, 100);
    expect(check.accuracy, lessThan(75));
    expect(check.missed, isEmpty);
  });

  testWidgets(
      'detail zoom preserves practice coordinates and supports overview',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lesson = guidesByPicture['House']!;
    await tester.pumpWidget(MaterialApp(home: LineStudy(lesson)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Step 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try it'));
    await tester.pumpAndSettle();
    final pad = find.byKey(const ValueKey('lesson-pad'));
    final size = tester.getSize(pad);
    final mark = lesson.steps[2].bounds.center;
    final location = tester
        .renderObject<RenderBox>(pad)
        .localToGlobal(mark * (size.width / 100));
    await tester.tapAt(location);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show whole picture'));
    await tester.pumpAndSettle();
    final canvas = find.descendant(of: pad, matching: find.byType(CustomPaint));
    final painter =
        tester.widget<CustomPaint>(canvas).painter as PracticePainter;
    expect((painter.strokes[2].single.single - mark).distance, lessThan(.01));
    expect(find.byTooltip('Zoom to detail'), findsOneWidget);
  });

  testWidgets('reduced motion opens guided steps complete and keeps practice available',
      (tester) async {
    final previousCoach = CoachHistory.local;
    final previousScope = Portfolio.scope;
    addTearDown(() {
      CoachHistory.local = previousCoach;
      Portfolio.scope = previousScope;
    });
    Portfolio.scope = 'reduced-motion.';
    CoachHistory.local = CoachHistory(Portfolio.scope);
    final platform = tester.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    platform.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start · Sphere'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start · Sphere'));
    await tester.pump();
    // MaterialPageRoute lays out its first frame offstage.
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(LineStudy), findsOneWidget);
    expect(find.byTooltip('Replay'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsNothing);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try it'));
    await tester.pumpAndSettle();
    await tester.drag(
        find.byKey(const ValueKey('lesson-pad')), const Offset(40, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Undo stroke'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Redo stroke'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check lines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next step'));
    await tester.pump();
    expect(find.text('STEP 2 OF 8'), findsOneWidget);
    expect(find.byTooltip('Replay'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('guided practice lets learners replay, check and retry strokes',
      (tester) async {
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start · Sphere'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start · Sphere'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Replay'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1×'));
    await tester.pumpAndSettle();
    expect(find.text('0.5×'), findsOneWidget);
    await tester.tap(find.text('Try it'));
    await tester.pumpAndSettle();
    final pad = find.byKey(const ValueKey('lesson-pad'));
    final rect = tester.getRect(pad);
    Future<void> draw(double x, double y, double dx, double dy) async {
      await tester.dragFrom(
          rect.topLeft + Offset(x * rect.width, y * rect.height),
          Offset(dx * rect.width, dy * rect.height));
      await tester.pumpAndSettle();
    }

    await draw(.13, .46, .60, 0);
    await tester.tap(find.text('Check lines'));
    await tester.pumpAndSettle();
    expect(find.textContaining('orange dots'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo stroke'));
    await tester.pumpAndSettle();
    await draw(.13, .46, .60, 0);
    await draw(.43, .16, 0, .60);
    await tester.tap(find.text('Check lines'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You followed'), findsOneWidget);
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 8'), findsOneWidget);
  });

  testWidgets('all paths list drawings and launch lessons from home',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    for (final t in lessonTracks) {
      final button = find.text(t.name).first;
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Start · ${t.guides.first.name}'), findsOneWidget);
      expect(find.text(t.guides[1].name), findsOneWidget);
    }
    await tester.tap(find.text('Animals').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start · Fish'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
    await tester.tap(find.text('Trace'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide tracing guide'), findsOneWidget);
    expect(find.textContaining('step 1 of'), findsOneWidget);
    final stroke = await tester
        .startGesture(tester.getCenter(find.byKey(const ValueKey('canvas'))));
    await stroke.moveBy(const Offset(30, 10));
    await tester.pump();
    final cue = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is TraceCuePainter);
    expect(cue, findsOneWidget);
    await stroke.up();
    await tester.pumpAndSettle();
    expect(cue, findsNothing);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Learning path'));
    await tester.pumpAndSettle();
    expect(find.text('Start · Fish'), findsOneWidget);
  });
  for (final size in const [Size(390, 844), Size(1200, 800)]) {
    testWidgets('line drawing course advances and restores progress on $size',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = MemoryProgress();
      await tester.pumpWidget(KidsDrawApp(progressStore: store));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Start · Sphere'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start · Sphere'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('On paper'));
      await tester.pumpAndSettle();
      for (int i = 1; i <= 8; i++) {
        expect(find.text('STEP $i OF 8'), findsOneWidget);
        final button = find.text(i == 8 ? 'Finish study' : 'Next step');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      expect(store.done, contains('Sphere'));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(KidsDrawApp(progressStore: store));
      await tester.pumpAndSettle();
      expect(find.text('Continue · Pear'), findsOneWidget);
    });
  }

  const size = Size(100, 100);
  testWidgets('paper lessons leave existing artwork intact', (tester) async {
    await openSketchbook(tester, const KidsDrawApp());
    await tester.tap(find.byKey(const ValueKey('canvas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pictures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sphere'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('On paper'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Draw in the app'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Draw in the app'), findsOneWidget);
    await tester.tap(find.byTooltip('Close lesson'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Today's drawing"), findsNothing);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Today's drawing"), findsOneWidget);
  });

  testWidgets('studio restores progress, replays and advances', (tester) async {
    final progress = MemoryProgress()..done.add('Sphere');
    await openSketchbook(tester, KidsDrawApp(progressStore: progress));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pictures'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pear'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('In the app'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show tracing guide'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide tracing guide'), findsOneWidget);
    await tester.tap(find.byTooltip('Replay strokes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('step 1 of'), findsOneWidget);
    for (int i = 1; i < pencilCourse[1].steps.length; i++) {
      await tester.tap(find.textContaining('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.textContaining('Done'));
    await tester.pumpAndSettle();
    expect(progress.done, contains('Pear'));
    await tester.tap(find.text('Next · Eye'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Highlights and texture')),
        findsOneWidget);
  });

  testWidgets('app starts with action buttons', (tester) async {
    await openSketchbook(tester, const KidsDrawApp());
    expect(find.byTooltip('Undo'), findsOneWidget);
    expect(find.byTooltip('Pictures'), findsOneWidget);
    expect(find.byTooltip('Grown-ups'), findsOneWidget);
  });

  testWidgets('full screen redo restores the saved stroke without leaving the canvas',
      (tester) async {
    final store = MemoryStore();
    await openSketchbook(tester, KidsDrawApp(store: store));
    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();

    bool enabled(String label) {
      final button = find.byWidgetPredicate(
          (widget) => widget is IconButton && widget.tooltip == label);
      return tester.widget<IconButton>(button).onPressed != null;
    }
    Future<void> settleSave() async {
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(enabled('Redo'), isFalse);
    final canvas = find.byKey(const ValueKey('canvas'));
    await tester.drag(canvas, const Offset(60, 30));
    await settleSave();
    final original = store.data;
    expect(original, isNotNull);
    expect(enabled('Undo'), isTrue);

    await tester.tap(find.byTooltip('Undo'));
    await settleSave();
    expect(store.data, isNot(original));
    expect(enabled('Undo'), isFalse);
    expect(enabled('Redo'), isTrue);

    await tester.tap(find.byTooltip('Redo'));
    await settleSave();
    expect(store.data, original);
    expect(enabled('Redo'), isFalse);
    expect(enabled('Undo'), isTrue);
    expect(find.byTooltip('Exit full screen'), findsOneWidget);
  });

  testWidgets('grown-ups button opens the math gate', (tester) async {
    await openSketchbook(tester, const KidsDrawApp());
    await tester.tap(find.byTooltip('Grown-ups'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Grown-ups only'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  group('drawing', () {
    test('stroke can be undone and redone', () {
      final c = DrawingController();
      c.pointerDown(const Offset(10, 10), size);
      c.pointerMove(const Offset(30, 30), size);
      c.pointerUp();
      expect(c.ops.length, 1);
      c.undo();
      expect(c.ops, isEmpty);
      c.redo();
      expect(c.ops.length, 1);
    });

    test('new action clears redo history', () {
      final c = DrawingController();
      c.pointerDown(const Offset(10, 10), size);
      c.pointerUp();
      c.undo();
      expect(c.canRedo, isTrue);
      c.pointerDown(const Offset(20, 20), size);
      c.pointerUp();
      expect(c.canRedo, isFalse);
    });

    test('single tap leaves a dot', () {
      final c = DrawingController();
      c.pointerDown(const Offset(50, 50), size);
      c.pointerUp();
      expect(c.ops.single, isA<StrokeOp>());
    });

    test('stamp tool adds a stamp on tap', () {
      final c = DrawingController();
      c.setStamp('⭐');
      c.pointerDown(const Offset(50, 50), size);
      c.pointerUp();
      expect(c.ops.single, isA<StampOp>());
    });

    test('picking a color after eraser returns to brush', () {
      final c = DrawingController();
      c.setTool(Tool.eraser);
      c.setColor(kPalette[3]);
      expect(c.tool, Tool.brush);
    });
  });

  group('coloring pages', () {
    test('fill tool colors the region under the tap', () {
      final c = DrawingController();
      c.setPage(coloringPages.first);
      expect(c.tool, Tool.fill);
      c.pointerDown(const Offset(5, 5), size); // sky
      c.pointerUp();
      final op = c.ops.single as FillOp;
      expect(op.region, 0);
    });

    test('tap outside any page leaves no fill on blank canvas', () {
      final c = DrawingController();
      c.setTool(Tool.fill);
      c.pointerDown(const Offset(5, 5), size);
      c.pointerUp();
      expect(c.ops, isEmpty);
    });

    test('switching page clears the drawing', () {
      final c = DrawingController();
      c.pointerDown(const Offset(10, 10), size);
      c.pointerUp();
      c.setPage(null);
      expect(c.ops, isEmpty);
    });

    test('every page has unique name and regions', () {
      final names = coloringPages.map((p) => p.name).toSet();
      expect(names.length, coloringPages.length);
      for (final p in coloringPages) {
        expect(p.regions, isNotEmpty);
      }
    });

    test('every region has enough visible area to tap', () {
      // Sample the page every half unit; each region must be the top one
      // somewhere in at least 12 square units (48 samples).
      final tooSmall = <String>[];
      for (final p in coloringPages) {
        final hits = List<int>.filled(p.regions.length, 0);
        for (double y = 0.25; y < 100; y += 0.5) {
          for (double x = 0.25; x < 100; x += 0.5) {
            for (int i = p.regions.length - 1; i >= 0; i--) {
              if (p.regions[i].path.contains(Offset(x, y))) {
                hits[i]++;
                break;
              }
            }
          }
        }
        for (int i = 0; i < hits.length; i++) {
          if (hits[i] < 48) tooSmall.add('${p.name} region $i (${hits[i]})');
        }
      }
      expect(tooSmall, isEmpty);
    });
  });

  group('persistence', () {
    test('drawing survives save and restore', () async {
      final store = MemoryStore();
      final a = DrawingController(store: store);
      a.setPage(coloringPages[1]);
      a.setColor(kPalette[5]);
      a.pointerDown(const Offset(5, 5), size); // fill water
      a.pointerUp();
      a.setTool(Tool.brush);
      a.pointerDown(const Offset(40, 40), size);
      a.pointerMove(const Offset(60, 60), size);
      a.pointerUp();
      a.setStamp('🐶');
      a.pointerDown(const Offset(70, 70), size);
      a.pointerUp();
      await a.saveNow();

      final b = DrawingController(store: store);
      await b.restore();
      expect(b.page?.name, coloringPages[1].name);
      expect(b.ops.length, 3);
      expect(b.ops[0], isA<FillOp>());
      expect(b.ops[1], isA<StrokeOp>());
      expect((b.ops[1] as StrokeOp).points.length, 2);
      expect(b.ops[2], isA<StampOp>());
      expect((b.ops[2] as StampOp).emoji, '🐶');
      a.dispose();
      b.dispose();
    });

    test('corrupt save is ignored', () async {
      final store = MemoryStore()..data = '{not json';
      final c = DrawingController(store: store);
      await c.restore();
      expect(c.ops, isEmpty);
      c.dispose();
    });

    test('unknown ops in save are skipped', () {
      final c = DrawingController();
      c.decode(
          '{"v":2,"page":null,"ops":[{"t":"zzz"},{"t":"f","i":0,"c":4278190080}]}');
      expect(c.ops.length, 1);
      expect(c.ops.single, isA<FillOp>());
    });

    test('fills from saves made before the page redraw are dropped', () {
      final c = DrawingController();
      c.decode('{"v":1,"page":"Fish","ops":['
          '{"t":"f","i":3,"c":4278190080},'
          '{"t":"s","c":4278190080,"w":16,"r":false,"e":false,'
          '"p":[0.1,0.1,0.2,0.2]}]}');
      expect(c.page?.name, 'Fish');
      expect(c.ops.single, isA<StrokeOp>());
    });
  });

  group('draw guides', () {
    test('every guide is well formed', () {
      final names = drawingGuides.map((g) => g.name).toSet();
      expect(names.length, drawingGuides.length);
      for (final g in drawingGuides) {
        expect(g.steps.length, equals(8), reason: g.name);
        expect(g.level, inInclusiveRange(1, 3), reason: g.name);
        for (final s in g.steps) {
          expect(s.text, isNotEmpty, reason: g.name);
          expect(s.shapes, isNotEmpty, reason: '${g.name}: ${s.text}');
          for (final shape in s.shapes) {
            final b = shape.path.getBounds();
            expect(b.left, greaterThanOrEqualTo(0), reason: g.name);
            expect(b.top, greaterThanOrEqualTo(0), reason: g.name);
            expect(b.right, lessThanOrEqualTo(100), reason: g.name);
            expect(b.bottom, lessThanOrEqualTo(100), reason: g.name);
          }
        }
      }
    });

    test('helper lines start each lesson and are gone in the last step', () {
      for (final g in drawingGuides) {
        bool has(GuideStep s, GuideKind k) => s.shapes.any((x) => x.kind == k);
        expect(g.steps.any((s) => has(s, GuideKind.guide)), isTrue,
            reason: g.name);
        expect(has(g.steps.last, GuideKind.guide), isFalse, reason: g.name);
        expect(g.steps.any((s) => has(s, GuideKind.shade)), isTrue,
            reason: g.name);
      }
    });

    testWidgets('lesson walks through steps', (tester) async {
      await openSketchbook(tester, const KidsDrawApp());
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('In the app'));
      await tester.pumpAndSettle();
      final n = drawingGuides.firstWhere((g) => g.name == 'Sun').steps.length;
      expect(find.textContaining('step 1 of $n'), findsOneWidget);
      await tester.tap(find.textContaining('Next'));
      await tester.pumpAndSettle();
      expect(find.textContaining('step 2 of $n'), findsOneWidget);
      await tester.tap(find.textContaining('Back'));
      await tester.pumpAndSettle();
      expect(find.textContaining('step 1 of $n'), findsOneWidget);
    });
  });

  group('daily drawing', () {
    test('same date gives the same lesson at any time of day', () {
      expect(
        dailyGuide(DateTime(2026, 10, 23, 0, 5)).name,
        dailyGuide(DateTime(2026, 10, 23, 23, 55)).name,
      );
    });

    test('walks through every lesson before repeating', () {
      final seen = <String>{};
      for (int i = 0; i < drawingGuides.length; i++) {
        seen.add(dailyGuide(DateTime(2026, 10, 1 + i)).name);
      }
      expect(seen.length, drawingGuides.length);
    });

    test('day key format', () {
      expect(dayKey(DateTime(2026, 3, 5)), 'day:2026-03-05');
    });

    test('streak counts back from today or yesterday', () {
      final today = DateTime(2026, 10, 23);
      expect(dailyStreak({}, today), 0);
      expect(dailyStreak({dayKey(today)}, today), 1);
      // Today not done yet: yesterday and the day before still count.
      expect(
        dailyStreak(
          {dayKey(DateTime(2026, 10, 22)), dayKey(DateTime(2026, 10, 21))},
          today,
        ),
        2,
      );
      // A gap breaks the streak.
      expect(
        dailyStreak({dayKey(today), dayKey(DateTime(2026, 10, 21))}, today),
        1,
      );
      expect(dailyStreak({dayKey(DateTime(2026, 10, 20))}, today), 0);
    });

    testWidgets('banner shows today lesson and starts it', (tester) async {
      final now = DateTime(2026, 10, 23, 9);
      final g = dailyGuide(now);
      await openSketchbook(tester, KidsDrawApp(now: () => now));
      expect(find.textContaining(RegExp('Draw an? ${g.name}')), findsOneWidget);
      await tester.tap(find.textContaining('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('In the app'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('step 1 of ${g.steps.length}'),
        findsOneWidget,
      );
      expect(find.textContaining('Start'), findsNothing);
    });

    testWidgets('finishing the daily lesson marks the day', (tester) async {
      final now = DateTime(2026, 10, 23, 9);
      final g = dailyGuide(now);
      final progress = MemoryProgress();
      await openSketchbook(
        tester,
        KidsDrawApp(progressStore: progress, now: () => now),
      );
      await tester.tap(find.textContaining('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('In the app'));
      await tester.pumpAndSettle();
      for (int i = 0; i < g.steps.length - 1; i++) {
        await tester.tap(find.textContaining('Next'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.textContaining('Done'));
      await tester.pumpAndSettle();
      expect(find.textContaining("Today's drawing done"), findsOneWidget);
      expect(progress.done, containsAll([g.name, dayKey(now)]));
      await tester.tap(find.textContaining('Yay'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Done today'), findsOneWidget);
    });
  });

  group('stickers and voice', () {
    testWidgets('finishing a lesson gives a sticker', (tester) async {
      final progress = MemoryProgress();
      await openSketchbook(tester, KidsDrawApp(progressStore: progress));
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('In the app'));
      await tester.pumpAndSettle();
      final n = drawingGuides.firstWhere((g) => g.name == 'Sun').steps.length;
      for (int i = 0; i < n - 1; i++) {
        await tester.tap(find.textContaining('Next'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.textContaining('Done'));
      await tester.pumpAndSettle();
      expect(find.textContaining('You drew a Sun'), findsOneWidget);
      expect(find.textContaining('New sticker'), findsOneWidget);
      expect(progress.done, contains('Sun'));
    });

    // Share of the screen height the canvas must keep during a lesson.
    for (final (size, share) in const [
      (Size(1200, 800), 0.5),
      (Size(1400, 700), 0.5),
      (Size(390, 844), 0.44),
      (Size(360, 640), 0.25),
    ]) {
      testWidgets('lesson panel leaves the canvas room to draw on ($size)',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await openSketchbook(tester, const KidsDrawApp());
        await tester.tap(find.byTooltip('Pictures'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sun'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('In the app'));
        await tester.pumpAndSettle();
        expect(find.textContaining('step 1 of'), findsOneWidget);
        expect(tester.getSize(find.byKey(const ValueKey('canvas'))).height,
            greaterThan(size.height * share));
      });
    }

    test('speakable keeps words and drops emoji', () {
      expect(
          SpeechService.speakable('Draw a big circle ⭕'), 'Draw a big circle');
      expect(SpeechService.speakable('Add two eyes 👀'), 'Add two eyes');
      expect(SpeechService.speakable('⭕'), isEmpty);
    });

    test('every lesson step has speakable words', () {
      for (final g in drawingGuides) {
        for (final s in g.steps) {
          expect(SpeechService.speakable(s.text), isNotEmpty, reason: s.text);
        }
      }
    });
  });

  group('lesson unlock paths', () {
    test('every lesson is in exactly one track', () {
      final inTracks = [
        for (final t in lessonTracks) ...t.guides.map((g) => g.name),
      ];
      expect(inTracks.length, drawingGuides.length);
      expect(inTracks.toSet(), drawingGuides.map((g) => g.name).toSet());
    });

    test('first lesson is open, the next opens when it is finished', () {
      final t = lessonTracks.first;
      expect(isUnlocked(t, 0, {}), isTrue);
      expect(isUnlocked(t, 1, {}), isFalse);
      expect(isUnlocked(t, 1, {t.guides[0].name}), isTrue);
      // Finishing a later lesson does not skip ahead.
      expect(isUnlocked(t, 2, {t.guides[0].name}), isFalse);
    });

    test('unlock all opens every lesson', () {
      for (final t in lessonTracks) {
        for (int i = 0; i < t.guides.length; i++) {
          expect(isUnlocked(t, i, {unlockAllKey}), isTrue);
        }
      }
    });

    test('lessonAfter and lessonBefore follow the track order', () {
      final t = lessonTracks.first;
      expect(lessonAfter(t.guides[0])?.name, t.guides[1].name);
      expect(lessonAfter(t.guides.last), isNull);
      expect(lessonBefore(t, 0), isNull);
      expect(lessonBefore(t, 1)?.name, t.guides[0].name);
    });

    testWidgets('a locked lesson says which one opens it', (tester) async {
      final t = lessonTracks.first;
      await openSketchbook(tester, const KidsDrawApp());
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.guides[1].name));
      await tester.pump();
      expect(find.textContaining('Draw the ${t.guides[0].name} first'),
          findsOneWidget);
      expect(find.textContaining('On paper'), findsNothing);
    });

    testWidgets('finished lesson opens the next one', (tester) async {
      final t = lessonTracks.first;
      final progress = MemoryProgress()..done = {t.guides[0].name};
      await openSketchbook(tester, KidsDrawApp(progressStore: progress));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.guides[1].name));
      await tester.pumpAndSettle();
      expect(find.textContaining('On paper'), findsOneWidget);
      expect(find.textContaining('In the app'), findsOneWidget);
    });

    testWidgets('grown-ups can unlock all lessons', (tester) async {
      final progress = MemoryProgress();
      await openSketchbook(tester, KidsDrawApp(progressStore: progress));
      await tester.tap(find.byTooltip('Grown-ups'));
      await tester.pumpAndSettle();
      final question =
          (tester.widget(find.textContaining('What is')) as Text).data!;
      final nums =
          RegExp(r'\d+').allMatches(question).map((m) => int.parse(m[0]!));
      await tester.tap(find.text('${nums.reduce((a, b) => a + b)}'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock all lessons'));
      await tester.pumpAndSettle();
      expect(progress.done, contains(unlockAllKey));
    });
  });

  group('draw on paper', () {
    Future<void> startSun(WidgetTester tester, String mode) async {
      await openSketchbook(tester, const KidsDrawApp());
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(mode));
      await tester.pumpAndSettle();
    }

    testWidgets('paper mode shows the lesson with no canvas', (tester) async {
      await startSun(tester, 'On paper');
      final n = drawingGuides.firstWhere((g) => g.name == 'Sun').steps.length;
      expect(find.byKey(const ValueKey('canvas')), findsNothing);
      expect(find.textContaining('Get a pencil and a paper'), findsOneWidget);
      expect(find.textContaining('step 1 of $n'), findsOneWidget);
      await tester.tap(find.textContaining('Next'));
      await tester.pumpAndSettle();
      expect(find.textContaining('step 2 of $n'), findsOneWidget);
      expect(find.textContaining('Get a pencil and a paper'), findsNothing);
    });

    testWidgets('can switch between paper and the app mid-lesson',
        (tester) async {
      await startSun(tester, 'On paper');
      await tester.tap(find.byTooltip('Draw in the app'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('canvas')), findsOneWidget);
      expect(find.textContaining('step 1 of'), findsOneWidget);
      await tester.tap(find.byTooltip('Draw on paper'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('canvas')), findsNothing);
    });

    testWidgets('finishing a lesson on paper gives the sticker',
        (tester) async {
      final progress = MemoryProgress();
      await openSketchbook(tester, KidsDrawApp(progressStore: progress));
      await tester.tap(find.byTooltip('Pictures'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('On paper'));
      await tester.pumpAndSettle();
      final n = drawingGuides.firstWhere((g) => g.name == 'Sun').steps.length;
      for (int i = 0; i < n - 1; i++) {
        await tester.tap(find.textContaining('Next'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.textContaining('Done'));
      await tester.pumpAndSettle();
      expect(progress.done, contains('Sun'));
      expect(find.textContaining('Moon is open now'), findsOneWidget);
    });
  });

  group('speech voice', () {
    Map<String, String> v(String name, [String locale = 'en-US']) =>
        {'name': name, 'locale': locale};

    test('prefers natural voices, skips non-English and novelty voices', () {
      final pick = SpeechService.pickVoice([
        v('Zarvox'),
        v('Amelie', 'fr-FR'),
        v('Microsoft David - English (United States)'),
        v('Google US English'),
        v('Microsoft Aria Online (Natural) - English (United States)'),
      ]);
      expect(pick?['name'], contains('Aria Online (Natural)'));
    });

    test('enhanced version of a friendly voice wins', () {
      final pick = SpeechService.pickVoice([
        v('Samantha'),
        v('Samantha (Enhanced)'),
      ]);
      expect(pick?['name'], 'Samantha (Enhanced)');
    });

    test('no English voice means no pick', () {
      expect(
          SpeechService.pickVoice([v('Amelie', 'fr-FR'), v('Fred')]), isNull);
      expect(SpeechService.pickVoice([]), isNull);
    });

    test('lively adds an exclamation mark only when needed', () {
      expect(SpeechService.lively('Draw a circle'), 'Draw a circle!');
      expect(SpeechService.lively('Great job!'), 'Great job!');
      expect(SpeechService.lively('Ready?'), 'Ready?');
    });
  });

  group('parental gate', () {
    test('has 4 unique options including the answer', () {
      for (int seed = 0; seed < 50; seed++) {
        final q = GateQuestion.random(math.Random(seed));
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.options, contains(q.answer));
        expect(q.options.every((o) => o > 0), isTrue);
      }
    });

    test('only the right answer is correct', () {
      final q = GateQuestion.random(math.Random(1));
      expect(q.isCorrect(q.answer), isTrue);
      expect(q.isCorrect(q.answer + 1), isFalse);
    });
  });

  group('web emoji font', () {
    // A character missing from the bundled font makes Flutter web fetch a
    // font from Google, so every emoji/symbol used in lib/ must be in it.
    test('covers every emoji used in the app', () {
      final covered = _cmapCodePoints(
          File('assets/fonts/NotoColorEmoji.ttf').readAsBytesSync());
      final used = <int>{
        for (final f in Directory('lib').listSync().whereType<File>())
          if (f.path.endsWith('.dart'))
            for (final r in f.readAsStringSync().runes)
              if (r >= 0x2000 && r != 0xFE0F && r != 0x200D) r,
      };
      final missing = [
        for (final r in used)
          if (!covered.contains(r))
            'U+${r.toRadixString(16).toUpperCase()} ${String.fromCharCode(r)}',
      ];
      expect(missing, isEmpty);
    });
  });
}

/// Code points in a TrueType font's format 12 cmap subtable.
Set<int> _cmapCodePoints(Uint8List font) {
  final d = ByteData.sublistView(font);
  final numTables = d.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + 16 * i;
    if (String.fromCharCodes(font, rec, rec + 4) == 'cmap') {
      cmap = d.getUint32(rec + 8);
    }
  }
  final out = <int>{};
  final subtables = d.getUint16(cmap + 2);
  for (var i = 0; i < subtables; i++) {
    final s = cmap + d.getUint32(cmap + 4 + 8 * i + 4);
    if (d.getUint16(s) != 12) continue;
    final groups = d.getUint32(s + 12);
    for (var g = 0; g < groups; g++) {
      final start = d.getUint32(s + 16 + 12 * g);
      final end = d.getUint32(s + 20 + 12 * g);
      for (var c = start; c <= end; c++) {
        out.add(c);
      }
    }
  }
  return out;
}
