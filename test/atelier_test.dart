import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doodle_time/atelier.dart';
import 'package:doodle_time/coach.dart';
import 'package:doodle_time/course.dart';
import 'package:doodle_time/drawing_store.dart';
import 'package:doodle_time/guides.dart';
import 'package:doodle_time/main.dart';
import 'package:doodle_time/pages.dart';
import 'package:doodle_time/portfolio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CoachHistory.local = CoachHistory();
    Portfolio.scope = '';
  });
  test('every lesson appears exactly once in the correct path', () {
    expect(curriculum.keys, unorderedEquals(lessonTracks.map((t) => t.name)));
    for (final track in lessonTracks) {
      final units = curriculum[track.name]!;
      expect(units.expand((u) => u.pictures), unorderedEquals(track.guides),
          reason: track.name);
      for (final u in units) {
        final learned = {u.drill.name};
        final done = {u.finalPiece.name};
        expect(u.stage(done, {}), 0);
        expect(u.stage(done, learned), 1);
        if (u.needed == 2) {
          done.add(u.practice.first.name);
          expect(u.stage(done, learned), 1);
        }
        done.addAll(u.practice.take(u.needed).map((g) => g.name));
        expect(u.stage(done, learned), 3);
        done.remove(u.finalPiece.name);
        expect(u.stage(done, learned), 2);
      }
    }
  });
  Future<void> start(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(KidsDrawApp(progressStore: PrefsProgressStore()));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pumpAndSettle();
    await t.tap(f.first);
    await t.pumpAndSettle();
  }

  testWidgets('room changes persist for an artist and books open stories',
      (t) async {
    await start(t);
    await tap(t, find.text('My studio'));
    for (final label in [
      'Change window view',
      'Switch lamp',
      'Pet the cat',
      'Choose art for the easel'
    ]) {
      await tap(t, find.byTooltip(label));
    }
    await tap(t, find.text('Sphere'));
    expect(find.textContaining('happy purr'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, find.text('My studio'));
    final room = find
        .byWidgetPredicate((w) => w is CustomPaint && w.painter is RoomPainter);
    final paint = t.widget<CustomPaint>(room).painter as RoomPainter;
    expect(paint.sky, 1);
    expect(paint.light, isTrue);
    await tap(t, find.byTooltip('Open drawing stories'));
    expect(find.text('Read, listen, draw'), findsOneWidget);
  });
  testWidgets(
      'course teaches a skill, counts practice and finishes with a self-check',
      (t) async {
    await start(t);
    Future<void> press(String label) => tap(t, find.text(label));
    await press('Pencil studio course');
    expect(find.text('Finish Learn to open guided practice.'), findsOneWidget);
    Future<void> finish(String name, int count) async {
      await press(name);
      await press('On paper');
      for (int n = 1; n < count; n++) {
        await press('Next step');
      }
      await press('Finish study');
    }

    await finish('Value scale', 3);
    expect(CoachHistory.local.completed, contains('Value scale'));
    await finish('Sphere', 8);
    await press('Pear');
    expect(find.text('Trace'), findsNothing);
    await press('Try it');
    expect(find.byTooltip('Show guide'), findsOneWidget);
    await press('On paper');
    for (int n = 1; n < 8; n++) {
      await press('Next step');
    }
    await press('Finish study');
    await press('Keep working');
    await press('Finish study');
    await press('Finish drawing');
    expect(find.text('Unit complete'), findsOneWidget);
    expect(
        await PrefsProgressStore().loadDone(), containsAll(['Sphere', 'Pear']));
    await press('Next unit');
    expect(find.text('Feather barbs'), findsOneWidget);
  });
}
