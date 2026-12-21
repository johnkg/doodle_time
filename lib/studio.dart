import 'package:flutter/material.dart';

import 'daily.dart';
import 'drawing_store.dart';
import 'guides.dart';
import 'speech_service.dart';
import 'unlock.dart';

const _ink = Color(0xff182c3a);
const _accent = Color(0xff007869);
const _paper = Color(0xfff4f7f6);
const _label = TextStyle(
    fontSize: 12,
    letterSpacing: 1.5,
    fontWeight: FontWeight.w800,
    color: _accent);
const _title = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: _ink,
    letterSpacing: -0.8);

/// Each row of the tutorial sheet is one study. The boundaries follow
/// the white gutters between the hand-drawn stages.
class StudyArt extends StatelessWidget {
  const StudyArt(this.study, {super.key, this.stage});
  final int study;
  final int? stage;
  @override
  Widget build(BuildContext context) {
    const rows = [0, 300, 606, 879, 1097, 1402];
    const cols = [0, 285, 560, 832, 1122];
    final col = stage;
    final sheet = col == null ? const Size(1254, 1254) : const Size(1122, 1402);
    final tile = col == null
        ? Rect.fromLTWH(study % 3 * 418.0, study ~/ 3 * 418.0, 418, 418)
        : Rect.fromLTRB(cols[col].toDouble(), rows[study].toDouble(),
            cols[col + 1].toDouble(), rows[study + 1].toDouble());
    return FittedBox(
        fit: BoxFit.contain,
        child: SizedBox.fromSize(
            size: tile.size,
            child: Stack(children: [
              Positioned(
                  left: -tile.left,
                  top: -tile.top,
                  width: sheet.width,
                  height: sheet.height,
                  child: Image.asset(
                      col == null ? 'assets/studies.png' : 'assets/stages.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: pencilCourse[study].name)),
            ])));
  }
}

class Studio extends StatefulWidget {
  const Studio({super.key, required this.sketchbook, this.store, this.now});
  final WidgetBuilder sketchbook;
  final ProgressStore? store;
  final DateTime Function()? now;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  Set<String> done = {};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final saved = await widget.store?.loadDone();
      if (mounted && saved != null) setState(() => done = saved);
    } catch (_) {/* Keep session progress if storage is unavailable. */}
  }

  Future<void> open(int i) async {
    if (!isUnlocked(lessonTracks.first, i, done)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(
                'Finish ${pencilCourse[i - 1].name} to open this study.')));
      return;
    }
    final finished = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => _Study(i)));
    if (finished != true || !mounted) return;
    final today = widget.now?.call() ?? DateTime.now();
    final g = pencilCourse[i];
    setState(() =>
        done = {...done, g.name, if (dailyGuide(today) == g) dayKey(today)});
    try {
      await widget.store?.saveDone(done);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Progress saved for this session only.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = pencilCourse.where((g) => done.contains(g.name)).length;
    final next = pencilCourse.indexWhere((g) => !done.contains(g.name));
    final focus = next < 0 ? 0 : next;
    final narrow = MediaQuery.sizeOf(context).width < 680;
    final hero = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('PENCIL COURSE', style: _label),
          const SizedBox(height: 10),
          Text('Learn to draw',
              style: _title.copyWith(fontSize: narrow ? 30 : 42)),
          const SizedBox(height: 8),
          const Text(
              'From simple shapes to a fox portrait. Grab a pencil, paper and an eraser.',
              style: TextStyle(
                  fontSize: 16, height: 1.4, color: Color(0xff516371))),
          const SizedBox(height: 22),
          FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: _accent, minimumSize: const Size(0, 50)),
              onPressed: () => open(focus),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                  '${next < 0 ? "Practice" : count == 0 ? "Start" : "Continue"} · ${pencilCourse[focus].name}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold))),
        ]);
    return Scaffold(
        backgroundColor: _paper,
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: ListView(
                        padding: EdgeInsets.symmetric(
                            horizontal: narrow ? 16 : 32, vertical: 16),
                        children: [
                          Row(children: [
                            const Icon(Icons.draw_rounded,
                                color: _accent, size: 30),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text('Doodle Time',
                                    style: _title.copyWith(fontSize: 21))),
                            TextButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: widget.sketchbook));
                                  if (mounted) await load();
                                },
                                icon: const Icon(Icons.auto_stories_outlined),
                                label: const Text('Sketchbook')),
                          ]),
                          const SizedBox(height: 20),
                          Container(
                              padding: EdgeInsets.all(narrow ? 20 : 32),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28)),
                              child: narrow
                                  ? Column(children: [
                                      const SizedBox(
                                          height: 175, child: StudyArt(4)),
                                      const SizedBox(height: 12),
                                      hero
                                    ])
                                  : Row(children: [
                                      Expanded(child: hero),
                                      const Expanded(
                                          child: SizedBox(
                                              height: 270, child: StudyArt(4)))
                                    ])),
                          const SizedBox(height: 28),
                          Row(children: [
                            const Expanded(
                                child: Text('Your path', style: _title)),
                            Text('$count of ${pencilCourse.length} complete',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _accent))
                          ]),
                          const SizedBox(height: 14),
                          for (final (i, g) in pencilCourse.indexed)
                            Row(children: [
                              SizedBox(
                                  width: 38,
                                  height: 136,
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned(
                                            top: i == 0 ? 68 : 0,
                                            bottom: i == pencilCourse.length - 1
                                                ? 68
                                                : 0,
                                            width: 3,
                                            child: ColoredBox(
                                                color: done.contains(g.name)
                                                    ? _accent
                                                    : const Color(0xffd8e4e1))),
                                        CircleAvatar(
                                            radius: 17,
                                            backgroundColor:
                                                done.contains(g.name) ||
                                                        next == i
                                                    ? _accent
                                                    : const Color(0xffd8e4e1),
                                            child: done.contains(g.name)
                                                ? const Icon(Icons.check,
                                                    color: Colors.white,
                                                    size: 20)
                                                : Text('${i + 1}',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: next == i
                                                            ? Colors.white
                                                            : _ink)))
                                      ])),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Material(
                                      color: Colors.white,
                                      clipBehavior: Clip.antiAlias,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          side: BorderSide(
                                              color: next == i
                                                  ? _accent
                                                  : Colors.transparent,
                                              width: 2)),
                                      child: InkWell(
                                          onTap: () => open(i),
                                          child: Padding(
                                              padding: const EdgeInsets.all(10),
                                              child: Row(children: [
                                                SizedBox.square(
                                                    dimension:
                                                        narrow ? 76 : 100,
                                                    child: StudyArt(i)),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                      Text(g.name,
                                                          style:
                                                              _title.copyWith(
                                                                  fontSize:
                                                                      20)),
                                                      Text(
                                                          studioSkills[g.name]!,
                                                          style: const TextStyle(
                                                              color: Color(
                                                                  0xff536574))),
                                                      const SizedBox(height: 5),
                                                      Text(
                                                          done.contains(g.name)
                                                              ? 'Replay'
                                                              : next == i
                                                                  ? 'Up next'
                                                                  : 'Level ${g.level}',
                                                          style:
                                                              const TextStyle(
                                                                  color:
                                                                      _accent,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize:
                                                                      12)),
                                                    ])),
                                                Icon(
                                                    isUnlocked(
                                                            lessonTracks.first,
                                                            i,
                                                            done)
                                                        ? Icons.chevron_right
                                                        : Icons
                                                            .lock_outline_rounded,
                                                    color: _ink,
                                                    size: 20)
                                              ]))))),
                            ]),
                          const SizedBox(height: 24),
                        ])))));
  }
}

const _instructions = [
  [
    'Draw a faint cross. Mark four equal distances from the center, then sweep a circle through the marks.',
    'Erase the cross. Save a patch of white at the upper left. Sketch a flat shadow to the right.',
    'Use the side of your pencil. Build up thin layers around the lower right curve.',
    'Darken the spot where the ball touches the ground. Soften the far edge of the shadow.',
  ],
  [
    'Balance a small circle above a bigger oval. Lean the top slightly to the right.',
    'Join the shapes with flowing curves. Erase the circles and add a bent stem and pointed leaf.',
    'Shade down the right side. Follow the curve of the pear and leave the left side bright.',
    'Press harder under the stem and at the base. Add fine leaf veins and a scattering of tiny dots.',
  ],
  [
    'Draw a low, flat shoreline. Overlap three triangles and mark a small bank on the right.',
    'Break the slopes into jagged edges. Add tiny distant trees and taller pines near the bank.',
    'Shade one side of each peak. Use short horizontal strokes to reflect the trees in the water.',
    'Deepen the trees nearest you. Keep the snowy ridges white and add dark gaps between the rocks.',
  ],
  [
    'Sketch an oval with a cross through it. Draw a circle at the center for the iris.',
    'Shape the lids into an almond. Let the top lid cover part of the iris. Add a round pupil.',
    'Keep two white highlights. Darken the pupil and flick short lines outward through the iris.',
    'Shade just below the upper lid. Draw lashes in small groups, lifting your pencil at each tip.',
  ],
  [
    'Split a circle down the middle. Add two tall ears, matching eye guides and a small muzzle circle.',
    'Use short tufts to shape the cheeks. Line up the eyes and center the nose above the chin.',
    'Shade inside the ears and around the eyes. Stroke away from the nose, leaving the cheeks pale.',
    'Deepen the pupils and nose, keeping tiny spots of light. Sweep fine whiskers out to each side.',
  ],
];

class _Study extends StatefulWidget {
  const _Study(this.index);
  final int index;
  @override
  State<_Study> createState() => _StudyState();
}

class _StudyState extends State<_Study> {
  int step = 0;
  final voice = SpeechService();
  @override
  void dispose() {
    voice.dispose();
    super.dispose();
  }

  void change(int i) {
    voice.dispose();
    setState(() => step = i);
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.index;
    final g = pencilCourse[i];
    final text = _instructions[i][step];
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final art = InteractiveViewer(
        key: ValueKey(step),
        minScale: 1,
        maxScale: 4,
        child: Center(
            child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 620, maxHeight: 620),
                child: SizedBox.expand(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: StudyArt(i, stage: step))))));
    final panel = SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Text('STEP ${step + 1} OF 4', style: _label)),
                IconButton(
                    tooltip: 'Read aloud',
                    icon: const Icon(Icons.volume_up_outlined),
                    onPressed: () => voice.speak(text)),
              ]),
              Text(
                  const [
                    'Build the shape',
                    'Refine the outline',
                    'Add shadows',
                    'Finish the details'
                  ][step],
                  style: _title),
              const SizedBox(height: 10),
              Text(text,
                  style:
                      const TextStyle(fontSize: 17, height: 1.4, color: _ink)),
              if (step == 3)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(studioChecks[g.name]!,
                        style: const TextStyle(
                            color: _accent, fontWeight: FontWeight.bold))),
              const SizedBox(height: 18),
              Row(children: [
                for (int k = 0; k < 4; k++)
                  Expanded(
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Material(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      color: k == step
                                          ? _accent
                                          : Colors.transparent,
                                      width: 2),
                                  borderRadius: BorderRadius.circular(12)),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                  onTap: () => change(k),
                                  child: Semantics(
                                      label: 'Step ${k + 1}',
                                      selected: k == step,
                                      child: AspectRatio(
                                          aspectRatio: 1,
                                          child: Padding(
                                              padding: const EdgeInsets.all(6),
                                              child:
                                                  StudyArt(i, stage: k))))))))
              ]),
              const SizedBox(height: 20),
              Row(children: [
                IconButton.outlined(
                    tooltip: 'Previous',
                    onPressed: step == 0 ? null : () => change(step - 1),
                    icon: const Icon(Icons.arrow_back)),
                const SizedBox(width: 10),
                Expanded(
                    child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: _accent,
                            minimumSize: const Size(0, 52)),
                        onPressed: () {
                          if (step == 3) {
                            Navigator.pop(context, true);
                          } else {
                            change(step + 1);
                          }
                        },
                        child: Text(step == 3 ? 'Finish study' : 'Next step',
                            style: const TextStyle(fontSize: 17)))),
              ])
            ]));
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            backgroundColor: Colors.white,
            title: Text(g.name, style: _title),
            centerTitle: true,
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                    color: _accent,
                    backgroundColor: _paper,
                    value: (step + 1) / 4))),
        body: SafeArea(
            child: wide
                ? Row(children: [
                    Expanded(child: art),
                    Container(
                        width: 380,
                        color: _paper,
                        alignment: Alignment.center,
                        child: panel)
                  ])
                : LayoutBuilder(
                    builder: (_, box) => Column(children: [
                          Expanded(child: art),
                          Container(
                              color: _paper,
                              constraints: BoxConstraints(
                                  maxHeight: box.maxHeight * 0.56),
                              child: panel)
                        ]))));
  }
}
