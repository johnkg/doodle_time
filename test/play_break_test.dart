import 'package:doodle_time/family.dart';
import 'package:doodle_time/main.dart';
import 'package:doodle_time/pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadColoringPages);

  testWidgets('artist menu gates reminders and keeps artists separate', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final family = Family();
    await family.select(0, artist: const Artist('Lia'));
    await family.select(1, artist: const Artist('Sam'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(FamilyApp(family));
    await tester.pumpAndSettle();
    final cue = find.text('Keep drawing');
    await tester.pump(const Duration(minutes: 31));
    expect(cue, findsNothing);

    Future<void> tap(String label) async {
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
    }

    await tap('Sam');
    await tap('Break reminders');
    await tap('Cancel');
    expect(find.text('10 minutes'), findsNothing);
    await tap('Break reminders');
    final question = tester.widget<Text>(find.textContaining('What is')).data!;
    final answer = RegExp(r'\d+').allMatches(question)
        .map((m) => int.parse(m[0]!)).reduce((a, b) => a + b);
    await tap('$answer');
    await tap('10 minutes');
    expect((await SharedPreferences.getInstance()).getInt('artist.1.doodle.break.minutes'), 10);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 9));
    expect(cue, findsNothing);
    await tester.pump(const Duration(minutes: 1));
    expect(cue, findsOneWidget);
    final reminder = find.text('Stretch your hands and rest your eyes.');
    expect(
      tester.getSemantics(reminder),
      containsSemantics(
        label: 'Stretch your hands and rest your eyes.',
        isLiveRegion: true,
      ),
    );
    expect(
      tester.getSemantics(cue),
      containsSemantics(label: 'Keep drawing', isButton: true, hasTapAction: true),
    );
    final button = find.widgetWithText(TextButton, 'Keep drawing');
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    await tap('Keep drawing');
    expect(reminder, findsNothing);
    expect(cue, findsNothing);
    await tap('Sam');
    await tap('Lia');
    await tester.pump(const Duration(minutes: 11));
    expect(cue, findsNothing);
    await tap('Lia');
    await tap('Sam');
    await tester.pump(const Duration(minutes: 10));
    expect(cue, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
