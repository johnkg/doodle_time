import 'package:flutter/material.dart';

import 'draw_screen.dart';
import 'drawing_store.dart';
import 'emoji_font.dart';
import 'studio.dart';
import 'pages.dart';
import 'coach.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait(
      [loadEmojiFont(), loadColoringPages(), CoachHistory.local.restore()]);
  runApp(
    KidsDrawApp(
      store: PrefsDrawingStore(),
      progressStore: PrefsProgressStore(),
    ),
  );
}

class KidsDrawApp extends StatelessWidget {
  const KidsDrawApp({super.key, this.store, this.progressStore, this.now});

  /// Null in tests so nothing touches device storage.
  final DrawingStore? store;
  final ProgressStore? progressStore;

  /// Clock for tests. Null = real time.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doodle Time',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff007869),
        fontFamilyFallback: kEmojiFallback,
      ),
      home: Studio(
          store: progressStore,
          now: now,
          sketchbook: (guide, page) => DrawScreen(
                initialPage: page,
                initialGuide: guide,
                store: store,
                progressStore: progressStore,
                now: now,
              )),
    );
  }
}
