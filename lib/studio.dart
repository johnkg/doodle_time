import 'package:flutter/material.dart';

import 'daily.dart';
import 'family.dart';
import 'activities.dart';
import 'stories.dart';
import 'academy.dart';
import 'coach.dart';
import 'course.dart';
import 'atelier.dart';
import 'learning.dart';
import 'pages.dart';
import 'coloring_gallery.dart';
import 'drawing_store.dart';
import 'guides.dart';
import 'guided_lesson.dart';
import 'unlock.dart';

import 'line_study.dart';
import 'lesson_draft.dart';
import 'studio_style.dart';

class Studio extends StatefulWidget {
  const Studio(
      {super.key, required this.sketchbook, this.family, this.store, this.now});
  final Family? family;
  final Widget Function(DrawingGuide? guide, ColoringPage? page) sketchbook;
  final ProgressStore? store;
  final DateTime Function()? now;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  Set<String> done = {};
  String? lastFinished;
  static const ideas = {
    'Sphere':
        'Want to make a planet? Draw a ring around your ball. Hide the part that goes behind it.',
    'Pear':
        'Want to draw a tiny pear friend? Curve out for a round belly, then back in for a skinny top.',
  };
  final music = StudioMusic();
  var latestDraft = LessonDraft.latest();

  void refreshDrafts() {
    if (!mounted) return;
    setState(() {
      latestDraft = LessonDraft.latest();
    });
  }

  @override
  void dispose() {
    music.dispose();
    super.dispose();
  }

  Future<void> course() async {
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => PathCourse(track, () => done, study)));
    if (mounted) setState(() {});
  }

  Future<void> room() async {
    final target = await Navigator.push<RoomAction>(
        context,
        MaterialPageRoute(
            builder: (_) => Atelier(
                name: widget.family?.current.name ?? 'Artist',
                music: music,
                level: rewards.level,
                guide: lessons.firstWhere((g) => !done.contains(g.name),
                    orElse: () => lessons.last))));
    if (!mounted || target == null) return;
    switch (target) {
      case RoomAction.course:
        await course();
      case RoomAction.sketch:
        await sketch();
      case RoomAction.stories:
        await activity(Stories(done));
      case RoomAction.design:
        await activity(CreativeStudio(rewards.level));
    }
  }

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

  late int selected = widget.family?.current.path ?? 0;
  LessonTrack get track => lessonTracks[selected];
  List<DrawingGuide> get lessons => track.guides;

  Future<void> sketch([DrawingGuide? guide, ColoringPage? page]) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => widget.sketchbook(guide, page)));
    refreshDrafts();
    if (mounted) await load();
  }

  Widget preview(int i) {
    final guide = lessons[i];
    final name = pictureName(guide);
    final tile = coloringPages.where((p) => p.name == name).firstOrNull?.tile;
    return tile == null ? StudyArt(guide) : ColoringPreview(tile);
  }

  Future<void> choosePicture() async {
    final selection = await showModalBottomSheet<Object>(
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
                          onGuide: (g) => Navigator.pop(ctx, g),
                          onSelected: (p) => Navigator.pop(ctx, p))),
                ]))));
    if (!mounted) return;
    if (selection is DrawingGuide) await study(selection);
    if (selection is ColoringPage) await sketch(null, selection);
  }

  Widget selector() => LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth >= 820
            ? 5
            : box.maxWidth < 320
                ? 2
                : 3;
        return Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (i, t) in lessonTracks.indexed)
            SizedBox(
                width: (box.maxWidth - 6 * (cols - 1)) / cols,
                height: 52,
                child: Semantics(
                    selected: selected == i,
                    button: true,
                    child: Material(
                        color: selected == i ? studioAccent : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                            onTap: () => setState(() => selected = i),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 4),
                                child: Row(children: [
                                  if (box.maxWidth / cols >= 144) ...[
                                    Icon(
                                        [
                                          Icons.draw_outlined,
                                          Icons.park_outlined,
                                          Icons.rocket_launch_outlined,
                                          Icons.pets_outlined,
                                          Icons.landscape_outlined,
                                          Icons.face_outlined,
                                          Icons.animation,
                                          Icons.smart_toy_outlined,
                                          Icons.coffee_outlined
                                        ][i],
                                        color: selected == i
                                            ? Colors.white
                                            : studioAccent,
                                        size: 19),
                                    const SizedBox(width: 6)
                                  ],
                                  Expanded(
                                      child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                        FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(t.name,
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: selected == i
                                                        ? Colors.white
                                                        : studioInk))),
                                        FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                                '${t.guides.length} drawings',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: selected == i
                                                        ? Colors.white
                                                        : studioAccent)))
                                      ]))
                                ]))))))
        ]);
      });

  Rewards get rewards => Rewards(done, CoachHistory.local.completed.length);

  Future<void> activity(Widget page) async {
    final g = await Navigator.push<DrawingGuide>(
        context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    setState(() {});
    if (g != null) await study(g);
  }

  Widget extras() {
    final f = widget.family;
    final score = rewards;
    final choice = f?.current.goal ?? 1;
    Widget tile(String title, IconData icon, Widget page) => Expanded(
        child: Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
                onTap: () => activity(page),
                child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Column(children: [
                      Icon(icon, size: 22, color: studioAccent),
                      const SizedBox(height: 4),
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: studioInk)))
                    ])))));
    return Column(children: [
      if (f?.temporary == true)
        const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
                'Profiles unavailable. Drawing as a guest. Check device storage and reopen the app to try again.')),
      Material(
          color: const Color(0xffd7eee7),
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(18),
          child: Row(children: [
            if (f != null && !f.temporary)
              Expanded(
                  child: InkWell(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => Profiles(f))),
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            Icon(avatars[f.current.avatar],
                                color: studioAccent),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(f.current.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: studioInk))),
                            const Icon(Icons.expand_more)
                          ])))),
            Expanded(
                child: InkWell(
                    onTap: () => activity(ChallengeBoard(done, score)),
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(children: [
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                  'Level ${score.level}  ·  ${score.xp} XP',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: studioInk))),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                              value: 1 - score.remaining / 60,
                              color: studioAccent,
                              backgroundColor: Colors.white,
                              minHeight: 5,
                              borderRadius: BorderRadius.circular(5))
                        ]))))
          ])),
      const SizedBox(height: 8),
      Row(children: [
        tile('Creative Studio', Icons.auto_fix_high_outlined,
            CreativeStudio(score.level)),
        const SizedBox(width: 6),
        tile('Drawing stories', Icons.menu_book, Stories(done)),
        const SizedBox(width: 6),
        tile('Challenges', Icons.emoji_events_outlined,
            ChallengeBoard(done, score))
      ]),
      if (f != null && !f.temporary)
        Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
                icon: const Icon(Icons.arrow_circle_right_outlined),
                onPressed: () => activity([
                      const Academy(),
                      CreativeStudio(score.level),
                      Stories(done)
                    ][choice]),
                label: Text([
                  'Build skills in Technique academy',
                  'Invent a character in Creative Studio',
                  'Find inspiration in a story'
                ][choice])))
    ]);
  }

  Future<void> open(int i) async {
    if (!isUnlocked(track, i, done)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content:
                Text('Finish ${lessons[i - 1].name} to open this study.')));
      return;
    }
    await study(lessons[i]);
  }

  Future<void> study(DrawingGuide g, {bool independent = false}) async {
    final finished = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => LineStudy(g,
                allowTrace: !independent, independent: independent)));
    refreshDrafts();
    if (!mounted || finished == null) return;
    if (!finished) {
      await sketch(g);
      return;
    }
    final before = rewards;
    final today = widget.now?.call() ?? DateTime.now();

    setState(() {
      lastFinished = g.name;
      done = {
        ...done,
        g.name,
        if (dailyGuide(today).name == g.name) dayKey(today)
      };
    });
    try {
      await widget.store?.saveDone(done);
      if (mounted && rewards.xp > before.xp) {
        final won = challenges
            .where((c) => c.names.contains(g.name) && c.count(done) == 3)
            .map((c) => c.title)
            .join(', ');
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
              content: Text([
            '+${rewards.xp - before.xp} XP',
            if (won.isNotEmpty) '$won sticker',
            if (rewards.level > before.level) 'Level ${rewards.level}'
          ].join(' · '))));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Progress saved for this session only.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = curriculum[track.name]!;
    final unit = units[currentUnit(units, done)];
    final stage = unit.stage(done, CoachHistory.local.completed);
    final count = lessons.where((g) => done.contains(g.name)).length;
    final next = lessons.indexWhere((g) => !done.contains(g.name));
    final focus = next < 0 ? 0 : next;
    final narrow = MediaQuery.sizeOf(context).width < 680;
    final cover = track.name == 'Scenery' ? focus : lessons.length - 1;
    final idea = lessons.any((g) => g.name == lastFinished)
        ? ideas[lastFinished]
        : null;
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
                'Draw animals',
                'Draw a landscape',
                'Draw a portrait',
                'Anime portraits',
                'Meet a character',
                'Give objects a face'
              ][selected],
              style: studioTitle.copyWith(fontSize: narrow ? 30 : 42)),
          const SizedBox(height: 8),
          if (idea != null)
            Semantics(
              liveRegion: true,
              child: Text(
                idea,
                style: const TextStyle(
                    fontSize: 16, height: 1.4, color: Color(0xff516371)),
              ),
            )
          else
            Text(
              const [
                'From simple shapes to a fox portrait. Grab a pencil, paper and an eraser.',
                'Draw the sun, trees and flowers using circles, curves and simple lines.',
                'Build houses, trains and rockets from simple shapes. Try tracing the outlines on the canvas.',
                'Start with a fish and work up to a whale. Practice wings, paws and fur one step at a time.',
                'Start with the sun dipping into the sea. Add reflections, distant peaks and winding roads.',
                'Start with a face shape. Place the eyes, nose and mouth, then add hair and clothing.',
                'Learn expressive eyes, layered hair and costume details with three original portraits.',
                'Build a pocket droid, a forest sprite and a star wizard from simple silhouettes.',
                'Turn a warm drink, a cake and a little plant into expressive friends.'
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
    final artistPanel = Column(children: [
      RoomBanner(onTap: room, music: music),
      const SizedBox(height: 10),
      extras(),
    ]);
    final pathPanel = Column(children: [
      selector(),
      const SizedBox(height: 8),
      Material(
          color: studioInk,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
              onTap: course,
              leading:
                  const Icon(Icons.route_outlined, color: Color(0xffa4e7ce)),
              title: Text('${track.name} course',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${[
                    "Learn",
                    "Practice",
                    "Master",
                    "Review"
                  ][stage]} · ${unit.title}',
                  style: const TextStyle(color: Color(0xffb9e6d8))),
              trailing: const Icon(Icons.chevron_right, color: Colors.white))),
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
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text('Doodle Time',
                                        style: studioTitle.copyWith(
                                            fontSize: 21)))),
                            IconButton(
                                tooltip: 'My progress',
                                icon: const Icon(
                                    Icons.workspace_premium_outlined,
                                    color: studioAccent),
                                onPressed: () async {
                                  final g = await Navigator.push<DrawingGuide>(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => Learning(
                                              done,
                                              widget.now?.call() ??
                                                  DateTime.now(),
                                              artist: widget.family?.current)));
                                  if (mounted) setState(() {});
                                  if (mounted && g != null) await study(g);
                                }),
                            TextButton.icon(
                                onPressed: () => sketch(),
                                icon: const Icon(Icons.auto_stories_outlined),
                                label: const Text('Sketchbook')),
                          ]),
                          const SizedBox(height: 16),
                          FutureBuilder(
                              future: latestDraft,
                              builder: (context, snapshot) {
                                final draft = snapshot.data;
                                if (draft == null) {
                                  return const SizedBox.shrink();
                                }
                                final g = draft.guide;
                                return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Material(
                                        color: const Color(0xffdcf3ec),
                                        borderRadius: BorderRadius.circular(18),
                                        clipBehavior: Clip.antiAlias,
                                        child: ListTile(
                                          leading: SizedBox.square(
                                              dimension: 48,
                                              child: StudyArt(g,
                                                  stage: draft.step)),
                                          title: Text('Resume ${g.name}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: studioInk)),
                                          subtitle: Text(
                                              '${draft.master ? "Master" : "Practice"} · Step ${draft.step + 1} of ${g.steps.length}'),
                                          trailing: const Icon(
                                              Icons.play_circle_fill,
                                              size: 32,
                                              color: studioAccent),
                                          onTap: () => study(g,
                                              independent: draft.master),
                                        )));
                              }),
                          if (narrow) ...[
                            artistPanel,
                            const SizedBox(height: 12),
                            pathPanel,
                          ] else
                            Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: artistPanel),
                                  const SizedBox(width: 16),
                                  Expanded(child: pathPanel),
                                ]),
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
                                          height: 148, child: preview(cover)),
                                      const SizedBox(height: 12),
                                      hero
                                    ])
                                  : Row(children: [
                                      Expanded(child: hero),
                                      Expanded(
                                          child: Center(
                                              child: SizedBox.square(
                                                  dimension: 250,
                                                  child: preview(cover))))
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
                                                              '8 illustrated stages',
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
