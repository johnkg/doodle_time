import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doodle_time/board_painter.dart';
import 'package:doodle_time/drawing_controller.dart';
import 'package:doodle_time/learning.dart';
import 'package:doodle_time/models.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/paper_gestures.dart';
import 'package:doodle_time/portfolio.dart';
import 'package:doodle_time/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  testWidgets(
      'paper proportions stay fixed across drawing, full screen and gallery resume',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const KidsDrawApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sketchbook'));
    await tester.pumpAndSettle();
    final paper = find.byKey(const ValueKey('canvas'));
    final original = tester.getRect(paper);
    await tester.drag(paper, const Offset(42, 28));
    await tester.pumpAndSettle();
    expect(tester.getRect(paper).top, closeTo(original.top, .01));
    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();
    expect(tester.getSize(paper).aspectRatio,
        closeTo(original.size.aspectRatio, .001));
    await tester.tap(find.byTooltip('Exit full screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('My drawings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();
    final saved = await Portfolio.read();
    expect(
        saved.single.drawing.aspect, closeTo(original.size.aspectRatio, .001));
    await tester.tap(find.byTooltip('My drawings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My drawings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Free sketch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resume drawing'));
    await tester.pumpAndSettle();
    expect(tester.getSize(paper).aspectRatio,
        closeTo(original.size.aspectRatio, .001));
  });

  test('recommendations follow the strongest unfinished path', () {
    expect(recommendation({}).name, 'Sphere');
    expect(recommendation({'Fish', 'Bird'}).name, 'Turtle');
    expect(recommendation({'Fish', 'Sphere', 'Pear'}).name, 'Eye');
  });
  testWidgets('courses launch studies and display milestones', (tester) async {
    await tester.pumpWidget(const KidsDrawApp());
    await tester.tap(find.byTooltip('My progress'));
    await tester.pumpAndSettle();
    expect(find.text('First drawing'), findsOneWidget);
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily challenge'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 8'), findsOneWidget);
  });
  test('pressure and graphite tools survive storage and replay', () async {
    final c = DrawingController()..graphite = true;
    const size = Size.square(180);
    for (final tool in [Tool.brush, Tool.shade, Tool.blend, Tool.lift]) {
      c.setTool(tool);
      c.pointerDown(const Offset(25, 25), size, pressure: .2);
      c.pointerMove(const Offset(150, 150), size, pressure: .85);
      c.pointerUp();
    }
    final copy = DrawingController()..decode(c.encode());
    expect(copy.ops.cast<StrokeOp>().map((s) => s.medium),
        ['pencil', 'shade', 'blend', 'lift']);
    expect((copy.ops.first as StrokeOp).pressure, [.2, .85]);
    for (final value in [0.0, .15, .5, .7, 1.0]) {
      final recorder = ui.PictureRecorder();
      BoardPainter(copy, playback: value).paint(Canvas(recorder), size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(180, 180);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(data!.getUint8((25 * 180 + 25) * 4 + 1),
          value == 0 ? equals(255) : lessThan(255));
      image.dispose();
      picture.dispose();
    }
    copy.dispose();
    c.dispose();
  });
  testWidgets('two finger navigation neither stamps nor leaves stray lines',
      (tester) async {
    final c = DrawingController();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: PaperGestures(
                controller: c,
                onTapTool: () => fail('tap'),
                child: const ColoredBox(color: Colors.white)))));
    for (final tool in [Tool.stamp, Tool.brush]) {
      c.setTool(tool);
      final first =
          await tester.startGesture(const Offset(110, 80), pointer: 1);
      final second =
          await tester.startGesture(const Offset(160, 80), pointer: 2);
      await second.moveTo(const Offset(210, 80));
      await first.up();
      await second.up();
      await tester.pump();
      expect(c.live, isNull);
      expect(c.ops, isEmpty);
      await tester.tap(find.text('200% · Reset'));
      await tester.pumpAndSettle();
    }
    c.dispose();
  });
  testWidgets('saved versions reopen with drawing data and lesson stage',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = DrawingController()..setPage(savedColoringPages['Tiger cub']);
    c.pointerDown(const Offset(30, 30), const Size.square(80));
    await Portfolio.add(
        Artwork('Tiger cub', c.encode(), 1, false, DateTime(2026, 1, 1), 2));
    await Portfolio.add(
        Artwork('Tiger cub', c.encode(), 1, true, DateTime(2026, 1, 2), null));
    final list = await Portfolio.read();
    expect(list.first.finished, isTrue);
    expect(list.last.step, 2);
    expect(list.last.drawing.ops.single, isA<FillOp>());
    await tester.runAsync(() => c.page!.tile!.load());
    await tester.pumpWidget(MaterialApp(home: MyGallery(list)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drafts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiger cub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Replay drawing'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Resume drawing'), findsOneWidget);
    c.dispose();
  });
}
