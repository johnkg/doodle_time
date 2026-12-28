import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'coach.dart';
import 'guides.dart';
import 'line_study.dart';
import 'portfolio.dart';
import 'studio_style.dart';

part 'room_painter.dart';

enum RoomAction { course, sketch, stories, design }

/// The player belongs to the active artist's home, so music can keep playing
/// during a lesson and stops when the family switches artists.
class StudioMusic extends ChangeNotifier {
  AudioPlayer? _player;
  bool playing = false, busy = false, closed = false;
  Future<bool> toggle() async {
    if (busy || closed) return false;
    busy = true;
    try {
      final player = _player ??= AudioPlayer();
      if (playing) {
        await player.pause();
      } else {
        await player.setReleaseMode(ReleaseMode.loop);
        if (closed) return false;
        await player.play(AssetSource('sounds/atelier.mp3'), volume: .27);
      }
      playing = !playing;
      return true;
    } catch (_) {
      return false;
    } finally {
      busy = false;
      if (!closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    closed = true;
    _player?.dispose();
    super.dispose();
  }
}

class _MusicSwitch extends StatelessWidget {
  const _MusicSwitch(this.music);
  final StudioMusic music;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: music,
      builder: (_, __) => IconButton(
          tooltip: music.playing ? 'Pause studio music' : 'Play studio music',
          icon: Icon(
              music.playing
                  ? Icons.pause_circle_filled
                  : Icons.music_note_outlined,
              color: studioAccent),
          onPressed: () async {
            final ok = await music.toggle();
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Music is unavailable. Try again with audio enabled.')));
            }
          }));
}

class RoomBanner extends StatelessWidget {
  const RoomBanner({super.key, required this.onTap, required this.music});
  final VoidCallback onTap;
  final StudioMusic music;
  @override
  Widget build(BuildContext context) => Material(
      color: const Color(0xfff6e4ca),
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: Row(children: [
        Expanded(
            child: InkWell(
                onTap: onTap,
                child: Row(children: [
                  const SizedBox(
                      width: 88,
                      height: 78,
                      child: CustomPaint(painter: RoomPainter())),
                  const SizedBox(width: 12),
                  const Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('My studio',
                            style: TextStyle(
                                color: studioInk,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                        Text('Explore the room',
                            style: TextStyle(color: studioAccent, fontSize: 13))
                      ])),
                  const Icon(Icons.chevron_right, color: studioInk)
                ]))),
        _MusicSwitch(music)
      ]));
}

class Atelier extends StatefulWidget {
  const Atelier(
      {super.key,
      required this.music,
      required this.name,
      required this.level,
      required this.guide});
  final StudioMusic music;
  final String name;
  final int level;
  final DrawingGuide guide;
  @override
  State<Atelier> createState() => _AtelierState();
}

class _AtelierState extends State<Atelier> with SingleTickerProviderStateMixin {
  late final motion =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  final key = '${CoachHistory.local.prefix}doodle.room.1';
  int sky = 0, frame = 0;
  bool lamp = false, awake = false, showHints = true, ready = false;
  List<Artwork> art = [];
  static const views = ['Morning', 'Sunset', 'Moonlight'];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final values = (await SharedPreferences.getInstance()).getStringList(key);
      if (values != null) {
        sky = int.parse(values[0]).clamp(0, 2);
        lamp = values[1] == '1';
        frame = int.parse(values[2]);
      }
      art = await Portfolio.read();
    } catch (_) {/* A blank easel still opens the course. */}
    if (mounted) {
      setState(() => ready = true);
      animate();
    }
  }

  void animate() {
    if (!MediaQuery.disableAnimationsOf(context)) motion.forward(from: 0);
  }

  Future<void> update(VoidCallback action) async {
    setState(action);
    animate();
    final values = ['$sky', lamp ? '1' : '0', '$frame'];
    try {
      await (await SharedPreferences.getInstance()).setStringList(key, values);
    } catch (_) {/* Keep session settings. */}
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  Artwork? get selected =>
      art.where((a) => a.created.millisecondsSinceEpoch == frame).firstOrNull;
  Future<void> chooseArt() async {
    final id = await showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: Text('On the easel', style: studioTitle)),
              ListTile(
                  leading: SizedBox.square(
                      dimension: 52, child: StudyArt(widget.guide)),
                  title: Text(widget.guide.name),
                  subtitle: const Text('Next drawing on your path'),
                  onTap: () => Navigator.pop(ctx, 0)),
              if (art.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                        'Save a picture in Sketchbook or complete an on-screen lesson to hang your own art here.')),
              for (final a in art)
                ListTile(
                    leading: SizedBox.square(dimension: 52, child: ArtView(a)),
                    title: Text(a.title),
                    subtitle: Text(a.date),
                    onTap: () =>
                        Navigator.pop(ctx, a.created.millisecondsSinceEpoch)),
            ])));
    if (mounted && id != null) update(() => frame = id);
  }

  @override
  Widget build(BuildContext context) {
    void leave(RoomAction a) => Navigator.pop(context, a);
    final picture = selected;
    final music = widget.music;
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(
            title: Text("${widget.name}'s studio",
                overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                  tooltip: showHints ? 'Hide markers' : 'Show markers',
                  icon: Icon(
                      showHints ? Icons.touch_app : Icons.touch_app_outlined),
                  onPressed: () => setState(() => showHints = !showHints)),
              _MusicSwitch(music)
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 630),
                    child:
                        ListView(padding: const EdgeInsets.all(14), children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                              aspectRatio: 1,
                              child: LayoutBuilder(builder: (context, box) {
                                final k = box.maxWidth / 400;
                                Widget spot(String label, double x, double y, double w, double h, VoidCallback tap) => Positioned(
                                    left: x * k,
                                    top: y * k,
                                    width: w * k,
                                    height: h * k,
                                    child: Semantics(
                                        button: true,
                                        label: label,
                                        child: Tooltip(
                                            message: label,
                                            excludeFromSemantics: true,
                                            child: GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: ready ? tap : null,
                                                child: Align(
                                                    alignment:
                                                        Alignment.topRight,
                                                    child: showHints
                                                        ? Container(
                                                            width: 19,
                                                            height: 19,
                                                            decoration: BoxDecoration(
                                                                shape: BoxShape.circle,
                                                                border: Border.all(color: Colors.white, width: 2),
                                                                color: studioAccent,
                                                                boxShadow: const [
                                                                  BoxShadow(
                                                                      color: Colors
                                                                          .black26,
                                                                      blurRadius:
                                                                          4)
                                                                ]),
                                                            child: const Icon(
                                                                Icons.add,
                                                                color: Colors.white,
                                                                size: 14))
                                                        : null)))));
                                return Stack(fit: StackFit.expand, children: [
                                  AnimatedBuilder(
                                      animation:
                                          Listenable.merge([motion, music]),
                                      builder: (_, __) => CustomPaint(
                                          painter: RoomPainter(
                                              sky: sky,
                                              light: lamp,
                                              awake: awake,
                                              playing: music.playing,
                                              t: motion.value,
                                              level: widget.level))),
                                  Positioned(
                                      left: 158 * k,
                                      top: 146 * k,
                                      width: 101 * k,
                                      height: 104 * k,
                                      child: IgnorePointer(
                                          child: picture == null
                                              ? StudyArt(widget.guide)
                                              : ArtView(picture))),
                                  spot('Change window view', 28, 31, 148, 104,
                                      () => update(() => sky = (sky + 1) % 3)),
                                  spot('Play or pause the radio', 218, 37, 84,
                                      64, () async {
                                    final ok = await music.toggle();
                                    if (!context.mounted) return;
                                    if (ok) {
                                      animate();
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Music is unavailable.')));
                                    }
                                  }),
                                  spot('Open drawing stories', 307, 33, 76, 68,
                                      () => leave(RoomAction.stories)),
                                  spot('Switch lamp', 284, 149, 94, 123,
                                      () => update(() => lamp = !lamp)),
                                  spot('Choose art for the easel', 148, 135,
                                      121, 126, chooseArt),
                                  spot('Pet the cat', 14, 229, 125, 90, () {
                                    setState(() => awake = !awake);
                                    animate();
                                  }),
                                  spot('Open Sketchbook', 130, 293, 148, 95,
                                      () => leave(RoomAction.sketch)),
                                  spot('Open Creative Studio', 296, 279, 84, 87,
                                      () => leave(RoomAction.design)),
                                ]);
                              }))),
                      const SizedBox(height: 14),
                      Text('${views[sky]} · Level ${widget.level}',
                          style: studioLabel),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 42),
                          child: Text(
                              awake
                                  ? 'A happy purr! Tap the cat again for a nap.'
                                  : 'Tap the window, lamp or radio. Hang a drawing on the easel, or pet the sleeping cat.',
                              style: const TextStyle(
                                  color: studioInk, height: 1.4))),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                          style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 50),
                              backgroundColor: studioAccent),
                          onPressed: () => leave(RoomAction.course),
                          icon: const Icon(Icons.route),
                          label: const Text('Learn, practice and master')),
                      const SizedBox(height: 10),
                      Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            ActionChip(
                                label: const Text('Sketchbook'),
                                onPressed: () => leave(RoomAction.sketch)),
                            ActionChip(
                                label: const Text('Creative Studio'),
                                onPressed: () => leave(RoomAction.design)),
                            ActionChip(
                                label: const Text('Stories'),
                                onPressed: () => leave(RoomAction.stories))
                          ]),
                      const SizedBox(height: 8),
                      Text(
                          widget.level < 2
                              ? 'Reach level 2 to grow flowers on the windowsill.'
                              : widget.level < 3
                                  ? 'Reach level 3 for a string of star lights.'
                                  : widget.level < 5
                                      ? 'Reach level 5 for a patterned desk mat.'
                                      : 'Flowers, star lights and a patterned desk mat unlocked.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: studioAccent))
                    ])))));
  }
}
