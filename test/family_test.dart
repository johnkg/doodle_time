import 'dart:ui' as ui;
import 'package:doodle_time/board_painter.dart';
import 'package:doodle_time/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doodle_time/activities.dart';
import 'package:doodle_time/coach.dart';
import 'package:doodle_time/drawing_store.dart';
import 'package:doodle_time/family.dart';
import 'package:doodle_time/guides.dart';
import 'package:doodle_time/guided_lesson.dart';
import 'package:doodle_time/lesson_practice.dart';
import 'package:doodle_time/main.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/portfolio.dart';
import 'package:doodle_time/stories.dart';
import 'package:doodle_time/techniques.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Portfolio.scope = '';
    CoachHistory.local = CoachHistory();
  });
  test('unreadable profile data leaves all legacy records intact', () async {
    SharedPreferences.setMockInitialValues(
        {Family.key: 'bad profile', 'doodle_time_drawing_v1': 'existing'});
    final f = Family();
    await f.load();
    expect(f.temporary, isTrue);
    await PrefsDrawingStore(f.prefix).save('guest drawing');
    expect(await PrefsDrawingStore().load(), 'existing');
    expect((await SharedPreferences.getInstance()).getString(Family.key),
        'bad profile');
  });
  test('family keeps first artist records and separates each store on restart',
      () async {
    await PrefsDrawingStore().save('existing');
    await PrefsProgressStore().saveDone({'Fish'});
    await Portfolio.add(
        Artwork('existing', '{}', 1, false, DateTime.now(), null));
    await CoachHistory.local.finish(techniques.first.exercises.first);
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Lia', path: 7));
    await f.select(1, artist: const Artist('Sam'));
    expect(await PrefsDrawingStore(f.prefix).load(), isNull);
    expect(await PrefsProgressStore(f.prefix).loadDone(), isEmpty);
    expect(await Portfolio.read(), isEmpty);
    expect(CoachHistory.local.completed, isEmpty);
    await PrefsDrawingStore(f.prefix).save('new');
    await PrefsProgressStore(f.prefix).saveDone({'Moon'});
    await Portfolio.add(
        Artwork('Rain scout', '{}', 1, false, DateTime.now(), 3, 15));
    final restored = Family();
    await restored.load();
    expect(restored.current.name, 'Sam');
    expect((await Portfolio.read()).single.design, 15);
    await restored.select(0);
    expect(restored.current.path, 7);
    expect(await PrefsDrawingStore(restored.prefix).load(), 'existing');
    expect(await PrefsProgressStore(restored.prefix).loadDone(), {'Fish'});
    expect((await Portfolio.read()).single.title, 'existing');
    expect(CoachHistory.local.completed, {'Equal halves'});
    for (int i = 2; i < 5; i++) {
      await restored.select(i, artist: Artist('Artist $i'));
    }
    await expectLater(
        restored.select(5, artist: const Artist('Six')), throwsRangeError);
    expect(restored.artists, hasLength(5));
  });
  test(
      'rewards count only unique work, ignore settings and apply each theme bonus once',
      () {
    for (final c in challenges) {
      for (final n in c.names) {
        expect(drawingGuides.where((g) => g.name == n), hasLength(1));
      }
    }
    final done = {'Fish', 'Seahorse', 'Whale', 'unlock:all', 'day:2026-01-01'};
    expect(Rewards(done, 1).xp, 100);
    done.add('Fish');
    expect(Rewards(done, 1).level, 2);
    done.add('Dolphin');
    expect(Rewards(done, 1).xp, 120);
    expect(Rewards(done, 1).level, 3);
  });
  test('all custom combinations produce usable step guides', () {
    for (final name in designNames) {
      for (int v = 0; v < 45; v++) {
        final g = designLesson(name, v);
        expect(g.steps.length, 8);
        for (final step in g.steps.skip(5)) {
          expect(PracticeCheck(step).samples, isNotEmpty);
          expect(
              const Rect.fromLTWH(0, 0, 100, 100).contains(step.bounds.center),
              isTrue);
        }
        expect(skillFor(g, 4, Issue.none), isNotEmpty);
      }
    }
  });
  Future<void> phone(WidgetTester t, Widget app) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(app);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String label) async {
    final f = find.text(label).first;
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Oval saves a closed outline and keeps it with its artist',
      (t) async {
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Ari'));
    await f.select(1, artist: const Artist('Bo'));
    await t.pumpWidget(FamilyApp(f));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    BoardPainter board() {
      final paint = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is BoardPainter);
      return t.widget<CustomPaint>(paint).painter as BoardPainter;
    }

    await tap(t, 'Line');
    const hint = 'Drag from one corner to the other to draw an oval.';
    await t.longPress(find.text('Oval'));
    await t.pumpAndSettle();
    expect(find.text(hint), findsOneWidget);
    expect(board().c.ops, isEmpty);
    expect(board().c.straightLine, isTrue);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    final egg = find.textContaining('Want to draw an egg?');
    expect(egg, findsNothing);
    await tap(t, 'Oval');
    expect(egg, findsOneWidget);
    expect(t.getSemantics(egg), containsSemantics(isLiveRegion: true));
    expect(board().c.ops, isEmpty);
    await tap(t, 'Pencil');
    expect(egg, findsNothing);
    await tap(t, 'Oval');
    expect(board().c.straightLine, isFalse);
    expect(t.getSemantics(find.text('Oval')), containsSemantics(isSelected: true));
    await t.tap(find.byTooltip('Full screen'));
    await t.pumpAndSettle();
    final rect = t.getRect(find.byKey(const ValueKey('canvas')));
    Offset at(double x, double y) =>
        rect.topLeft + Offset(rect.width * x, rect.height * y);
    final gesture = await t.startGesture(at(.8, .7));
    await gesture.moveTo(at(.4, .5));
    await gesture.moveTo(at(.2, .3));
    await t.pump();
    final live = board().c.live!;
    expect(live.points.first, live.points.last);
    expect(live.pressure, hasLength(live.points.length));
    expect(live.points.first.dx, closeTo(.8, .001));
    await gesture.up();
    await t.pumpAndSettle();
    final saved = board().c.encode();
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(board().c.ops, isEmpty);
    await t.tap(find.byTooltip('Redo'));
    await t.pumpAndSettle();
    expect(board().c.encode(), saved);
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpWidget(const SizedBox());
    final restored = Family();
    await restored.load();
    await t.pumpWidget(FamilyApp(restored));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    final painter = board();
    await tap(t, 'Oval');
    expect(egg, findsNothing);
    await tap(t, 'Pencil');
    final oval = painter.c.ops.single as StrokeOp;
    expect(oval.points.first, oval.points.last);
    expect(painter.c.oval, isFalse);
    await t.runAsync(() async {
      final recorder = ui.PictureRecorder();
      painter.paint(Canvas(recorder), const Size.square(200));
      final picture = recorder.endRecording();
      final image = await picture.toImage(200, 200);
      final pixels = (await image.toByteData())!;
      bool ink(int x, int y) =>
          pixels.getUint32((y * 200 + x) * 4) != 0xffffffff;
      expect(ink(40, 100), isTrue);
      expect(ink(160, 100), isTrue);
      expect(ink(100, 60), isTrue);
      expect(ink(100, 140), isTrue);
      expect(ink(100, 100), isFalse);
      image.dispose();
      picture.dispose();
    });
    await t.tap(find.byTooltip('Learning path'));
    await t.pumpAndSettle();
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    await tap(t, 'Sketchbook');
    expect(board().c.ops, isEmpty);
    expect(board().c.oval, isFalse);
  });

  testWidgets('Line anchors the drag and saves one stroke for this artist',
      (t) async {
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Ari'));
    await f.select(1, artist: const Artist('Bo'));
    await t.pumpWidget(FamilyApp(f));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    BoardPainter board() {
      final paint = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is BoardPainter);
      return t.widget<CustomPaint>(paint).painter as BoardPainter;
    }

    await tap(t, 'Mirror');
    await tap(t, 'Line');
    expect(board().c.mirror, isFalse);
    expect(t.getSemantics(find.text('Line')), containsSemantics(isSelected: true));
    await t.tap(find.byTooltip('Full screen'));
    await t.pumpAndSettle();
    final rect = t.getRect(find.byKey(const ValueKey('canvas')));
    final gesture = await t.startGesture(rect.center);
    await gesture.moveBy(const Offset(0, 50));
    await gesture.moveBy(const Offset(80, -50));
    await t.pump();
    final live = board().c.live!;
    expect(live.points, hasLength(2));
    expect(live.pressure, hasLength(2));
    expect(live.points.first.dy, closeTo(live.points.last.dy, .001));
    expect(live.points.last.dx, greaterThan(live.points.first.dx));
    await gesture.up();
    await t.pumpAndSettle();
    final saved = board().c.encode();
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(board().c.ops, isEmpty);
    await t.tap(find.byTooltip('Redo'));
    await t.pumpAndSettle();
    expect(board().c.encode(), saved);
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpWidget(const SizedBox());
    final restored = Family();
    await restored.load();
    await t.pumpWidget(FamilyApp(restored));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    final line = board().c.ops.single as StrokeOp;
    expect(line.points, hasLength(2));
    expect(line.points.first.dy, line.points.last.dy);
    expect(line.mirrored, isFalse);
    expect(board().c.straightLine, isFalse);
    await t.tap(find.byTooltip('Learning path'));
    await t.pumpAndSettle();
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    await tap(t, 'Sketchbook');
    expect(board().c.ops, isEmpty);
    expect(board().c.straightLine, isFalse);
  });

  testWidgets('Mirror keeps both halves in one artist stroke across reloads',
      (t) async {
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Ari'));
    await f.select(1, artist: const Artist('Bo'));
    await t.pumpWidget(FamilyApp(f));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    BoardPainter board() => t.widget<CustomPaint>(find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is BoardPainter)).painter as BoardPainter;
    final idea = find.textContaining('Want butterfly wings?');
    expect(idea, findsNothing);
    expect(board().c.mirror, isFalse);
    await tap(t, 'Mirror');
    expect(idea, findsOneWidget);
    expect(t.getSemantics(idea), containsSemantics(isLiveRegion: true));
    expect(board().c.ops, isEmpty);
    expect(t.getSemantics(find.text('Mirror')), containsSemantics(isSelected: true));
    await tap(t, 'Mirror');
    expect(idea, findsNothing);
    expect(board().c.mirror, isFalse);
    await tap(t, 'Mirror');
    await t.tap(find.byTooltip('Full screen'));
    await t.pumpAndSettle();
    final rect = t.getRect(find.byKey(const ValueKey('canvas')));
    await t.dragFrom(rect.centerLeft + Offset(rect.width / 4, 0),
        const Offset(0, 50));
    await t.pumpAndSettle();
    expect((board().c.ops.single as StrokeOp).mirrored, isTrue);
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(board().c.ops, isEmpty);
    await t.tap(find.byTooltip('Redo'));
    await t.pumpAndSettle();
    expect(board().c.ops, hasLength(1));
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpWidget(const SizedBox());
    final restored = Family();
    await restored.load();
    await t.pumpWidget(FamilyApp(restored));
    await t.pumpAndSettle();
    await tap(t, 'Sketchbook');
    expect(board().c.mirror, isFalse);
    expect((board().c.ops.single as StrokeOp).mirrored, isTrue);
    await tap(t, 'Mirror');
    expect(idea, findsNothing);
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(idea, findsNothing);
    expect(board().c.canRedo, isTrue);
    await t.tap(find.byTooltip('Redo'));
    await t.pumpAndSettle();
    final painter = board();
    await t.runAsync(() async {
      final recorder = ui.PictureRecorder();
      painter.paint(Canvas(recorder), const Size.square(200));
      final picture = recorder.endRecording();
      final image = await picture.toImage(200, 200);
      final pixels = (await image.toByteData())!;
      bool ink(int x) {
        for (int y = 0; y < 200; y++) {
          if (pixels.getUint32((y * 200 + x) * 4) != 0xffffffff) return true;
        }
        return false;
      }
      expect(ink(50), isTrue);
      expect(ink(149), isTrue);
      expect(ink(100), isFalse);
      image.dispose();
      picture.dispose();
    });
    await t.tap(find.byTooltip('Learning path'));
    await t.pumpAndSettle();
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    await tap(t, 'Sketchbook');
    expect(board().c.ops, isEmpty);
    expect(board().c.mirror, isFalse);
  });

  testWidgets('Sphere idea is optional and stays in the current artist session',
      (t) async {
    final platform = t.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    platform.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Ari'));
    await f.select(1, artist: const Artist('Bo'));
    await phone(t, FamilyApp(f));
    final idea = find.textContaining('Want to make a planet?');
    expect(idea, findsNothing);
    await tap(t, 'Start · Sphere');
    await tap(t, 'On paper');
    for (int step = 1; step < 8; step++) {
      await tap(t, 'Next step');
    }
    await tap(t, 'Finish study');
    expect(idea, findsOneWidget);
    expect(t.getSemantics(idea), containsSemantics(isLiveRegion: true));
    expect(find.text('Continue · Pear'), findsOneWidget);
    expect(await PrefsProgressStore(f.prefix).loadDone(), contains('Sphere'));
    await t.drag(idea, const Offset(0, 900));
    await t.pumpAndSettle();
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    expect(idea, findsNothing);
    expect(await PrefsProgressStore(f.prefix).loadDone(), isEmpty);
    await tap(t, 'Ari');
    await tap(t, 'Bo');
    final restored = Family();
    await restored.load();
    await t.pumpWidget(FamilyApp(restored));
    await t.pumpAndSettle();
    expect(restored.current.name, 'Bo');
    expect(idea, findsNothing);
    expect(find.text('Continue · Pear'), findsOneWidget);
  });

  testWidgets('Pear offers a curve idea without changing the next lesson or other artists',
      (t) async {
    final platform = t.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    platform.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final f = Family();
    await f.load();
    await f.select(0, artist: const Artist('Ari'));
    await PrefsProgressStore(f.prefix).saveDone({'Fish'});
    await f.select(1, artist: const Artist('Bo'));
    await PrefsProgressStore(f.prefix).saveDone({'Sphere'});
    await phone(t, FamilyApp(f));
    final idea = find.textContaining('tiny pear friend');
    expect(idea, findsNothing);
    await tap(t, 'Continue · Pear');
    await tap(t, 'On paper');
    for (int step = 1; step < pencilCourse[1].steps.length; step++) {
      await tap(t, 'Next step');
    }
    await tap(t, 'Finish study');
    expect(idea, findsOneWidget);
    expect(t.getSemantics(idea), containsSemantics(isLiveRegion: true));
    expect(find.textContaining('Want to make a planet?'), findsNothing);
    expect(find.text('Continue · Eye'), findsOneWidget);
    await t.drag(idea, const Offset(0, 900));
    await t.pumpAndSettle();
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    expect(idea, findsNothing);
    expect(await PrefsProgressStore(f.prefix).loadDone(), {'Fish'});
    await tap(t, 'Ari');
    await tap(t, 'Bo');
    final restored = Family();
    await restored.load();
    await t.pumpWidget(FamilyApp(restored));
    await t.pumpAndSettle();
    expect(restored.current.name, 'Bo');
    expect(await PrefsProgressStore(restored.prefix).loadDone(),
        containsAll(['Sphere', 'Pear']));
    expect(idea, findsNothing);
    await tap(t, 'Continue · Eye');
    expect(find.text('On paper'), findsOneWidget);
  });

  testWidgets('onboarding builds a personal home and can switch artists',
      (t) async {
    final f = Family();
    await f.load();
    await phone(t, FamilyApp(f));
    await t.enterText(find.byType(TextField), 'Ari');
    for (final label in [
      'Continue',
      'Anime',
      'Continue',
      'Intermediate',
      'Invent characters',
      'Start drawing'
    ]) {
      await tap(t, label);
    }
    expect(find.text('Anime portraits'), findsOneWidget);
    await t.tap(find.byTooltip('My progress'));
    await t.pumpAndSettle();
    expect(find.text('Sky pilot'), findsWidgets);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, 'Ari');
    await tap(t, 'Add artist');
    await t.enterText(find.byType(TextField), 'Bo');
    for (final label in ['Continue', 'Animals', 'Continue', 'Start drawing']) {
      await tap(t, label);
    }
    expect(find.text('Draw animals'), findsOneWidget);
    await tap(t, 'Bo');
    await tap(t, 'Ari');
    expect(find.text('Anime portraits'), findsOneWidget);
  });
  testWidgets('creative preview choices reach the player and persist',
      (t) async {
    await phone(t, const KidsDrawApp());
    for (final s in [
      'Creative Studio',
      'Wink',
      'Grin',
      'Hearts',
      'Draw Rain scout'
    ]) {
      await tap(t, s);
    }
    expect(t.widget<LineStudy>(find.byType(LineStudy)).guide.design, 16);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, 'Creative Studio');
    expect(
        t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Wink')).selected,
        isTrue);
  });
  testWidgets(
      'story finishes in guided drawing, updates XP and opens challenges',
      (t) async {
    await phone(t, const KidsDrawApp());
    for (final s in [
      'Drawing stories',
      stories.first.title,
      'Next page',
      'Next page',
      'Next page',
      'Draw Star wizard',
      'On paper',
      ...List.filled(7, 'Next step'),
      'Finish study'
    ]) {
      await tap(t, s);
    }
    expect(find.text('Level 1  ·  20 XP'), findsOneWidget);
    await tap(t, 'Challenges');
    await tap(t, 'Night explorers');
    await tap(t, 'Moon');
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
  });
}
