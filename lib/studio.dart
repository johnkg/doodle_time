import 'package:flutter/material.dart';

import 'daily.dart';
import 'pages.dart';
import 'coloring_gallery.dart';
import 'drawing_store.dart';
import 'guides.dart';
import 'speech_service.dart';
import 'unlock.dart';

import 'graphite.dart';
import 'studio_style.dart';

class Studio extends StatefulWidget {
  const Studio({super.key, required this.sketchbook, this.store, this.now});
  final Widget Function(DrawingGuide? guide, ColoringPage? page) sketchbook;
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

  int selected = 0;
  LessonTrack get track => lessonTracks[selected];
  List<DrawingGuide> get lessons => track.guides;

  Future<void> sketch([DrawingGuide? guide, ColoringPage? page]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => widget.sketchbook(guide, page)));
    if (mounted) await load();
  }

  Widget preview(int i) {
    final guide = lessons[i];
    final name = guide.name == 'Sailboat' ? 'Boat' : guide.name;
    final tile = coloringPages.where((p) => p.name == name).firstOrNull?.tile;
    return tile == null ? StudyArt(guide) : ColoringPreview(tile);
  }

  Future<void> choosePicture() async {
    final page = await showModalBottomSheet<ColoringPage>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: studioPaper,
        builder: (ctx) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(children: [
                  Row(children: [
                    const Expanded(
                        child: Text('Color a picture', style: studioTitle)),
                    IconButton(
                        tooltip: 'Close library',
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx)),
                  ]),
                  Expanded(
                      child: ColoringGallery(
                          onSelected: (p) => Navigator.pop(ctx, p))),
                ]))));
    if (mounted && page != null) await sketch(null, page);
  }

  Widget selector(bool narrow) => LayoutBuilder(builder: (context, box) {
        final columns = narrow ? 2 : 4;
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (i, t) in lessonTracks.indexed)
            SizedBox(
                width: (box.maxWidth - 8 * (columns - 1)) / columns,
                child: Semantics(
                    selected: selected == i,
                    button: true,
                    child: Material(
                        color: selected == i ? studioAccent : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                            onTap: () => setState(() => selected = i),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Row(children: [
                                  Icon(
                                      [
                                        Icons.draw_outlined,
                                        Icons.park_outlined,
                                        Icons.rocket_launch_outlined,
                                        Icons.pets_outlined
                                      ][i],
                                      size: 21,
                                      color: selected == i
                                          ? Colors.white
                                          : studioAccent),
                                  const SizedBox(width: 9),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(t.name,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: selected == i
                                                    ? Colors.white
                                                    : studioInk)),
                                        Text('${t.guides.length} drawings',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: selected == i
                                                    ? Colors.white
                                                    : studioAccent))
                                      ]))
                                ]))))))
        ]);
      });

  Future<void> open(int i) async {
    if (!isUnlocked(track, i, done)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content:
                Text('Finish ${lessons[i - 1].name} to open this study.')));
      return;
    }
    final g = lessons[i];
    final finished = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => GraphiteStudy(g)));
    if (!mounted || finished == null) return;
    if (!finished) {
      await sketch(g);
      return;
    }
    final today = widget.now?.call() ?? DateTime.now();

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
    final count = lessons.where((g) => done.contains(g.name)).length;
    final next = lessons.indexWhere((g) => !done.contains(g.name));
    final focus = next < 0 ? 0 : next;
    final narrow = MediaQuery.sizeOf(context).width < 680;
    final hero = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${track.name.toUpperCase()}   ·   ${lessons.length} DRAWINGS',
              style: studioLabel),
          const SizedBox(height: 10),
          Text(
              [
                'Learn to draw',
                'Explore nature',
                'Everyday shapes',
                'Draw animals'
              ][selected],
              style: studioTitle.copyWith(fontSize: narrow ? 30 : 42)),
          const SizedBox(height: 8),
          Text(
              const [
                'From simple shapes to a fox portrait. Grab a pencil, paper and an eraser.',
                'From sunset reflections to snowy shadows, practice light and texture in pencil.',
                'Build houses, trains and rockets from simple shapes. Try tracing the outlines on the canvas.',
                'Start with a fish and work up to a lion. Practice wings, paws and fur one step at a time.'
              ][selected],
              style: TextStyle(
                  fontSize: 16, height: 1.4, color: Color(0xff516371))),
          const SizedBox(height: 22),
          FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: studioAccent,
                  minimumSize: const Size(0, 50)),
              onPressed: () => open(focus),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                  '${next < 0 ? "Practice" : count == 0 ? "Start" : "Continue"} · ${lessons[focus].name}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold))),
        ]);
    return Scaffold(
        backgroundColor: studioPaper,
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
                                color: studioAccent, size: 30),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text('Doodle Time',
                                    style: studioTitle.copyWith(fontSize: 21))),
                            TextButton.icon(
                                onPressed: () => sketch(),
                                icon: const Icon(Icons.auto_stories_outlined),
                                label: const Text('Sketchbook')),
                          ]),
                          const SizedBox(height: 16),
                          selector(narrow),
                          const SizedBox(height: 8),
                          Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                  onTap: choosePicture,
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      child: Row(children: [
                                        const Icon(Icons.palette_outlined,
                                            color: studioAccent, size: 21),
                                        const SizedBox(width: 9),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                              const Text('Color a picture',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: studioInk)),
                                              Text(
                                                  '${coloringPages.length} pictures',
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      color: studioAccent)),
                                            ])),
                                        for (final name in [
                                          'Fish',
                                          'Butterfly',
                                          'Cat'
                                        ])
                                          SizedBox.square(
                                              dimension: narrow ? 38 : 50,
                                              child: ColoringPreview(
                                                  coloringPages
                                                      .firstWhere(
                                                          (p) => p.name == name)
                                                      .tile!)),
                                        const Icon(Icons.chevron_right,
                                            color: studioAccent)
                                      ])))),
                          const SizedBox(height: 16),
                          Container(
                              padding: EdgeInsets.all(narrow ? 20 : 32),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28)),
                              child: narrow
                                  ? Column(children: [
                                      SizedBox(
                                          height: 148,
                                          child: preview(lessons.length - 1)),
                                      const SizedBox(height: 12),
                                      hero
                                    ])
                                  : Row(children: [
                                      Expanded(child: hero),
                                      Expanded(
                                          child: Center(
                                              child: SizedBox.square(
                                                  dimension: 250,
                                                  child: preview(
                                                      lessons.length - 1))))
                                    ])),
                          const SizedBox(height: 28),
                          Row(children: [
                            Expanded(
                                child: Text(track.name,
                                    style: studioTitle.copyWith(fontSize: 21))),
                            Text('$count of ${lessons.length} complete',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: studioAccent))
                          ]),
                          const SizedBox(height: 14),
                          for (final (i, g) in lessons.indexed)
                            Row(children: [
                              SizedBox(
                                  width: 38,
                                  height: 136,
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned(
                                            top: i == 0 ? 68 : 0,
                                            bottom: i == lessons.length - 1
                                                ? 68
                                                : 0,
                                            width: 3,
                                            child: ColoredBox(
                                                color: done.contains(g.name)
                                                    ? studioAccent
                                                    : const Color(0xffd8e4e1))),
                                        CircleAvatar(
                                            radius: 17,
                                            backgroundColor:
                                                done.contains(g.name) ||
                                                        next == i
                                                    ? studioAccent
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
                                                            : studioInk)))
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
                                                  ? studioAccent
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
                                                    child: preview(i)),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                      Text(g.name,
                                                          style: studioTitle
                                                              .copyWith(
                                                                  fontSize:
                                                                      20)),
                                                      Text(
                                                          studioSkills[
                                                                  g.name] ??
                                                              '4 illustrated stages',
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
                                                          style: const TextStyle(
                                                              color:
                                                                  studioAccent,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 12)),
                                                    ])),
                                                Icon(
                                                    isUnlocked(track, i, done)
                                                        ? Icons.chevron_right
                                                        : Icons
                                                            .lock_outline_rounded,
                                                    color: studioInk,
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

class GraphiteStudy extends StatefulWidget {
  const GraphiteStudy(this.guide, {super.key, this.allowTrace = true});
  final bool allowTrace;
  final DrawingGuide guide;
  @override
  State<GraphiteStudy> createState() => _GraphiteStudyState();
}

class _GraphiteStudyState extends State<GraphiteStudy> {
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
    final g = widget.guide;
    final lesson = graphiteLessons[g.name];
    final text = lesson?[step] ?? _instructions[pencilCourse.indexOf(g)][step];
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
                        child: StudyArt(g, stage: step))))));
    final panel = SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                    child: Text('STEP ${step + 1} OF 4', style: studioLabel)),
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
                  style: studioTitle),
              const SizedBox(height: 10),
              Text(text,
                  style: const TextStyle(
                      fontSize: 17, height: 1.4, color: studioInk)),
              if (step == 3)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(lesson?.last ?? studioChecks[g.name]!,
                        style: const TextStyle(
                            color: studioAccent, fontWeight: FontWeight.bold))),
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
                                          ? studioAccent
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
                                                  StudyArt(g, stage: k))))))))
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
                            backgroundColor: studioAccent,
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
            title: Text(g.name, style: studioTitle),
            actions: [
              if (widget.allowTrace)
                TextButton.icon(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Trace'))
            ],
            centerTitle: true,
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                    color: studioAccent,
                    backgroundColor: studioPaper,
                    value: (step + 1) / 4))),
        body: SafeArea(
            child: wide
                ? Row(children: [
                    Expanded(child: art),
                    Container(
                        width: 380,
                        color: studioPaper,
                        alignment: Alignment.center,
                        child: panel)
                  ])
                : LayoutBuilder(
                    builder: (_, box) => Column(children: [
                          Expanded(child: art),
                          Container(
                              color: studioPaper,
                              constraints: BoxConstraints(
                                  maxHeight: box.maxHeight * 0.56),
                              child: panel)
                        ]))));
  }
}
