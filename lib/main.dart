import 'play_break.dart';
import 'package:flutter/material.dart';

import 'draw_screen.dart';
import 'drawing_store.dart';
import 'emoji_font.dart';
import 'studio.dart';
import 'pages.dart';
import 'family.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final family = Family();
  await Future.wait([loadEmojiFont(), loadColoringPages(), family.load()]);
  runApp(FamilyApp(family));
}

class FamilyApp extends StatelessWidget {
  const FamilyApp(this.family, {super.key});
  final Family family;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: family,
      builder: (_, __) => KidsDrawApp(
          key: ObjectKey(family.artists),
          family: family,
          store: PrefsDrawingStore(family.prefix),
          progressStore: PrefsProgressStore(family.prefix)));
}

class KidsDrawApp extends StatelessWidget {
  const KidsDrawApp(
      {super.key, this.family, this.store, this.progressStore, this.now});

  final Family? family;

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
      builder: family == null || family!.temporary || family!.artists.isEmpty
          ? null
          : (_, child) => PlayBreak(prefix: family!.prefix, child: child!),
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff007869),
        fontFamilyFallback: kEmojiFallback,
      ),
      home: family?.artists.isEmpty == true
          ? SetupArtist(family!, 0)
          : Studio(
              family: family,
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
