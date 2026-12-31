import 'dart:async';

import 'package:flutter/material.dart';

import 'coloring_gallery.dart';
import 'pages.dart';
import 'guide_painter.dart';
import 'guides.dart';
import 'lesson_practice.dart';
import 'lesson_comparison.dart';
import 'lesson_draft.dart';
import 'drawing_controller.dart';
import 'models.dart';
import 'portfolio.dart';
import 'coach.dart';
import 'drawing_coach.dart';
import 'tutorial.dart';
import 'line_study.dart';
import 'speech_service.dart';
import 'studio_style.dart';

class LineStudy extends StatefulWidget {
  const LineStudy(this.guide,
      {super.key, this.allowTrace = true, this.independent = false});
  final bool allowTrace, independent;

  final DrawingGuide guide;
  @override
  State<LineStudy> createState() => _LineStudyState();
}

class _LineStudyState extends State<LineStudy> with TickerProviderStateMixin {
  late final segment = AnimationController(vsync: this);
  late final draft = LessonDraft(guide, widget.independent);
  late final undone =
      List.generate(guide.steps.length, (_) => <List<PracticeStroke>>[]);
  bool touched = false, storageWarning = false;
  void checkpoint() {
    resumed = false;
    touched = true;
    if (saving) return;
    draft
      ..step = step
      ..furthest = furthest
      ..paper = paper
      ..drawing = drawing
      ..interactive = interactive
      ..hints = hints;
    final empty =
        step == 0 && furthest == 0 && !paper && strokes.every((s) => s.isEmpty);
    draft.write(empty ? null : draft.encode(strokes)).then((ok) {
      if (!ok && mounted && !storageWarning) {
        storageWarning = true;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save your place. Check device storage.')));
      }
    });
  }

  Future<void> restore() async {
    if (!await draft.read() || !mounted || touched || pointer != null) return;
    change(draft.step);
    setState(() {
      for (final (i, layer) in draft.layers.indexed) {
        strokes[i].addAll(layer);
      }
      resumed = true;
      furthest = draft.furthest;
      paper = draft.paper;
      drawing = draft.drawing;
      hints = draft.hints;
      interactive = draft.interactive;
      if (drawing) {
        demo.stop();
        refreshTutorial();
      } else if (paper) {
        demo.value = 1;
      }
    });
  }

  bool resumed = false;
  Future<void> restart() async {
    if (!mounted) return;
    final reset = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Start over?'),
                content: const Text(
                    'This clears the unfinished steps in this lesson.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Start over')),
                ]));
    if (!mounted || reset != true) return;
    for (final layer in strokes) {
      layer.clear();
    }
    for (final layer in undone) {
      layer.clear();
    }
    interactive = false;
    paper = false;
    furthest = 0;
    change(0);
    checkpoint();
  }

  void showPart() {
    final n = tutorial!.remaining.length;
    segment.duration =
        Duration(milliseconds: (n * 125).clamp(1400, 6200) * (slow ? 2 : 1));
    segment.forward(from: 0);
  }

  late final guide = widget.guide;
  late final strokes =
      List.generate(guide.steps.length, (_) => <PracticeStroke>[]);
  final voice = SpeechService();
  late final AnimationController demo = AnimationController(vsync: this);
  int step = 0;
  int? pointer;
  bool narrate = false;
  bool overview = false;
  bool manualZoom = false;
  static const full = Rect.fromLTWH(0, 0, 100, 100);

  Rect get focus {
    if (step < 2) return full;
    final b = current.bounds;
    final side = (b.longestSide + 20).clamp(42.0, 100.0);
    if (side > 88) return full;
    return Rect.fromLTWH((b.center.dx - side / 2).clamp(0, 100 - side),
        (b.center.dy - side / 2).clamp(0, 100 - side), side, side);
  }

  // Transform the entire practice surface so hit tests travel through the
  // same inverse transform. Stored strokes always stay in paper coordinates.
  Widget framed(Widget child, Rect target) => ClipRect(
      child: LayoutBuilder(
          builder: (context, box) => TweenAnimationBuilder<Rect?>(
              tween: RectTween(begin: full, end: overview ? full : target),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 380),
              curve: Curves.easeInOutCubic,
              child: child,
              builder: (_, rect, content) {
                final r = rect!;
                final scale = 100 / r.width;
                return Transform(
                    alignment: Alignment.topLeft,
                    transform: Matrix4.identity()
                      ..translateByDouble(-r.left * box.maxWidth / r.width,
                          -r.top * box.maxHeight / r.height, 0, 1)
                      ..scaleByDouble(scale, scale, 1, 1),
                    child: content);
              })));

  bool drawing = false, paper = false, slow = false, hints = true;
  final history = CoachHistory.local;
  late final exercise = courseFor(guide) != null;
  bool live = true;
  bool manualSpeed = false;
  bool autoSlow = false;
  bool interactive = false;
  Tutorial? tutorial;
  PracticeCheck? target;

  void refreshTutorial() {
    if (!interactive) {
      tutorial = null;
      return;
    }
    final lastPart = tutorial?.part;
    final session = tutorial ??= Tutorial(target ??= PracticeCheck(current));
    session.update(marks);
    if (!session.done &&
        session.part != lastPart &&
        !MediaQuery.disableAnimationsOf(context)) {
      showPart();
    }
    if (narrate) voice.speak(session.instruction);
  }

  void lift(int id) {
    if (pointer != id) return;
    setState(() {
      pointer = null;
      if (interactive) {
        cue = null;
        refreshTutorial();
      }
    });
    checkpoint();
  }

  TipCue? cue;
  PracticeCheck? check;
  Attempt? result;
  void follow(Offset p) {
    if (!live || !hints) return;
    cue = (target ??= PracticeCheck(current)).cue(p);
  }

  void adapt() {
    final recent = history.recent.firstOrNull;
    autoSlow = !manualSpeed &&
        recent != null &&
        recent.issue != Issue.none &&
        (recent.name == guide.name ||
            recent.skill == skillFor(guide, step, Issue.none));
    if (!manualSpeed) slow = autoSlow;
  }

  Future<void> reviewLines() async {
    final guideMe =
        await showDrawingCoach(context, current, check!, marks, feedback!);
    if (!mounted || guideMe != true) return;
    edit(() {
      interactive = true;
      hints = true;
    });
  }

  Future<void> warmup() async {
    final attempt = result;
    if (attempt == null) return;
    voice.dispose();
    final complete = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) =>
                LineStudy(history.suggested(attempt), allowTrace: false)));
    if (mounted && complete == true) {
      setState(() {
        feedback =
            'Back to your drawing. Retry this step or continue when ready.';
        result = null;
      });
    }
  }

  String? feedback;
  bool get last => step == guide.steps.length - 1;
  GuideStep get current => guide.steps[step];
  List<PracticeStroke> get marks => strokes[step];

  @override
  void initState() {
    super.initState();
    hints = !widget.independent;
    adapt();
    restore();
  }

  bool? reducedMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final previous = reducedMotion;
    reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (previous == null) {
      startStep();
    } else if (!previous && reducedMotion!) {
      if (demo.isAnimating) demo.value = 1;
      if (segment.isAnimating) segment.value = 1;
    }
  }

  // Only automatic playback follows the preference. Replay stays available.
  void startStep() {
    if (reducedMotion == true) {
      demo.value = 1;
      if (narrate) voice.speak(current.text);
    } else {
      play();
    }
  }

  void play({bool resume = false}) {
    final ms = (1900 + 29 * current.times.last).round().clamp(3200, 15000);
    demo.duration = Duration(milliseconds: ms * (slow ? 2 : 1));
    demo.forward(from: resume ? demo.value : 0);
    if (narrate && !resume) voice.speak(current.text);
  }

  @override
  void dispose() {
    segment.dispose();
    rail.dispose();
    demo.dispose();
    voice.dispose();
    super.dispose();
  }

  void change(int index) {
    segment.reset();
    voice.dispose();
    setState(() {
      step = index;
      cue = null;
      result = null;
      target = null;
      tutorial = null;
      adapt();
      overview = false;
      manualZoom = false;
      drawing = false;
      hints = !widget.independent;
      interactive = interactive && hints;
      pointer = null;
      check = null;
      feedback = null;
      startStep();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !rail.hasClients) return;
      final p = rail.position;
      rail.jumpTo((step * 72 + 36 - p.viewportDimension / 2)
          .clamp(0.0, p.maxScrollExtent));
    });
  }

  bool saving = false;
  int furthest = 0;
  Future<bool> selfCheck() async {
    return await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
                    scrollable: true,
                    title: const Text('Check your drawing'),
                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                      SizedBox.square(dimension: 180, child: reference()),
                      Text(studioChecks[guide.name] ??
                          'Look at the big shapes first. Would you change anything?'),
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Keep working')),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Finish drawing'))
                    ])) ??
        false;
  }

  Future<void> advance() async {
    if (!last) {
      if (step == furthest) furthest++;
      change(step + 1);
      checkpoint();
      return;
    }
    if (saving) return;
    saving = true;
    if (widget.independent) {
      final confirmed = await selfCheck();
      if (!mounted) return;
      if (!confirmed) {
        saving = false;
        return;
      }
    }
    if (exercise) {
      await history.finish(guide);
      unawaited(draft.write(null));
      if (mounted) Navigator.pop(context, true);
      return;
    }
    // Practice is in the same square coordinate space at every zoom.
    // Only archive the artist's own marks, leaving out construction strokes.
    final work = DrawingController()..aspect = 1;
    for (final (i, lines) in strokes.indexed) {
      if (guide.steps[i].shapes
          .every((shape) => shape.kind == GuideKind.guide)) {
        continue;
      }
      for (final points in lines) {
        if (points.isEmpty) continue;
        final op = StrokeOp(
            color: studioInk,
            width: 2.72,
            paperWidth: 400,
            rainbow: false,
            erase: false,
            first: points.first / 100);
        op.points.addAll(points.skip(1).map((p) => p / 100));
        work.ops.add(op);
      }
    }
    bool archived = true;
    if (work.canUndo) {
      try {
        await Portfolio.add(Artwork(guide.name, work.encode(), 1, true,
            DateTime.now(), null, guide.design));
      } catch (_) {
        archived = false;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'Drawing could not be saved. Check your device storage.')));
        }
      }
    }
    work.dispose();
    if (archived) unawaited(draft.write(null));
    if (mounted) Navigator.pop(context, true);
  }

  void edit(VoidCallback update) {
    segment.reset();
    setState(() {
      check = null;
      feedback = null;
      result = null;
      cue = null;
      update();
      if (pointer == null) refreshTutorial();
    });
    if (pointer == null) checkpoint();
  }

  void practice() {
    demo.stop();
    setState(() {
      drawing = true;
      refreshTutorial();
      paper = false;
    });
    checkpoint();
  }

  Widget pad() => LayoutBuilder(builder: (context, box) {
        Offset point(Offset p) => Offset(
            (p.dx * 100 / box.maxWidth).clamp(0, 100),
            (p.dy * 100 / box.maxHeight).clamp(0, 100));
        return Listener(
            key: const ValueKey('lesson-pad'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              if (pointer != null) return;
              pointer = event.pointer;
              edit(() {
                final p = point(event.localPosition);
                undone[step].clear();
                marks.add([p]);
                follow(p);
              });
            },
            onPointerMove: (event) {
              if (pointer != event.pointer) return;
              final next = point(event.localPosition);
              if ((next - marks.last.last).distance > .35) {
                setState(() {
                  marks.last.add(next);
                  follow(next);
                });
              }
            },
            onPointerUp: (event) {
              lift(event.pointer);
            },
            onPointerCancel: (event) {
              lift(event.pointer);
            },
            child: CustomPaint(
                size: box.biggest,
                foregroundPainter: hints && check == null && tutorial != null
                    ? TutorialPainter(tutorial!, segment)
                    : null,
                painter: PracticePainter(guide, step, strokes, hints, check,
                    cue: drawing && hints && live ? cue : null)));
      });

  Widget demonstration() => InteractiveViewer(
      key: ValueKey(step),
      maxScale: 4,
      child: AnimatedBuilder(
          animation: demo,
          builder: (_, child) {
            final complete = last && demo.isCompleted && !manualZoom;
            final progress = ((demo.value - .08) / .92).clamp(0.0, 1.0);
            return framed(
                CustomPaint(
                  size: Size.infinite,
                  painter: GuidePreviewPainter(guide, step,
                      progress: progress, pencil: true),
                ),
                complete ? full : focus);
          }));

  Widget controls() => drawing
      ? FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton.icon(
                onPressed: () {
                  setState(() {
                    drawing = false;
                    pointer = null;
                    play();
                  });
                },
                icon: const Icon(Icons.replay),
                label: const Text('Watch again')),
            IconButton(
                tooltip: hints ? 'Hide guide' : 'Show guide',
                onPressed: () {
                  setState(() {
                    hints = !hints;
                    if (!hints) {
                      interactive = false;
                      tutorial = null;
                    }
                    cue = null;
                  });
                  checkpoint();
                },
                icon: Icon(hints
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined)),
            IconButton(
                tooltip: live ? 'Mute live tips' : 'Enable live tips',
                onPressed: () => setState(() {
                      live = !live;
                      cue = null;
                    }),
                icon: Icon(
                    live
                        ? Icons.tips_and_updates_outlined
                        : Icons.lightbulb_outline,
                    color: live ? studioAccent : null)),
            IconButton(
                tooltip: 'Undo stroke',
                onPressed: marks.isEmpty || pointer != null
                    ? null
                    : () => edit(() => undone[step].add([marks.removeLast()])),
                icon: const Icon(Icons.undo)),
            IconButton(
                tooltip: 'Redo stroke',
                onPressed: undone[step].isEmpty || pointer != null
                    ? null
                    : () => edit(() => marks.addAll(undone[step].removeLast())),
                icon: const Icon(Icons.redo)),
            IconButton(
                tooltip: 'Retry step',
                onPressed: marks.isEmpty || pointer != null
                    ? null
                    : () => edit(() {
                          undone[step].add([...marks]);
                          marks.clear();
                        }),
                icon: const Icon(Icons.refresh)),
          ]))
      : AnimatedBuilder(
          animation: demo,
          builder: (_, child) => Row(children: [
                IconButton(
                    tooltip: demo.isAnimating
                        ? 'Pause'
                        : demo.isCompleted
                            ? 'Replay'
                            : 'Play',
                    onPressed: () => setState(() {
                          if (demo.isAnimating) {
                            demo.stop();
                          } else {
                            play(resume: !demo.isCompleted);
                          }
                        }),
                    icon: Icon(demo.isAnimating
                        ? Icons.pause_rounded
                        : demo.isCompleted
                            ? Icons.replay
                            : Icons.play_arrow_rounded)),
                Expanded(
                    child: Slider(
                  activeColor: studioAccent,
                  value: demo.value,
                  onChanged: (v) {
                    demo.value = v;
                  },
                )),
                TextButton(
                    onPressed: () => setState(() {
                          manualSpeed = true;
                          autoSlow = false;
                          slow = !slow;
                          if (demo.isAnimating) play(resume: true);
                        }),
                    child: Text(slow ? '0.5×' : '1×')),
              ]));

  Widget board() => Column(children: [
        Expanded(
            child: Center(
                child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ColoredBox(
                            color: Colors.white,
                            child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: drawing
                                    ? framed(pad(), focus)
                                    : demonstration())))))),
        ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: controls()),
      ]);

  String get prompt {
    if (feedback != null && drawing) return feedback!;
    if (paper) {
      if (last) {
        return studioChecks[guide.name] ??
            'Compare the outer shape and small details with your picture. What would you like to change?';
      }
      return 'Copy this step on paper. Check the size and position before moving on.';
    }
    if (drawing) {
      if (live && hints && cue != null) return cue!.message;
      if (tutorial != null) return tutorial!.instruction;
      if (!hints) return 'Draw from memory. Show the guide to compare.';
      return live
          ? 'Follow the pale lines. An orange ring will guide you back.'
          : 'Draw over the pale lines, or hide the guide to try it yourself.';
    }
    if (widget.independent) {
      return "Master challenge. Watch, then draw from memory or on paper.";
    }
    if (autoSlow) {
      return 'Playing at half speed after your last check. Tap 0.5× to speed up.';
    }
    if (history.confident) {
      return 'Three strong checks in a row. Try hiding the guide during practice.';
    }
    return 'Replay or slow down anytime.';
  }

  Widget reference() {
    final tile = savedColoringPages[pictureName(guide)]?.tile;
    return tile == null ? StudyArt(widget.guide) : ColoringPreview(tile);
  }

  Future<void> compare({bool lines = false}) async {
    final resume = demo.isAnimating;
    demo.stop();
    voice.dispose();
    await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            backgroundColor: Colors.white,
            child: SizedBox(
                width: 480,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(guide.name, style: studioTitle)),
                  Flexible(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            if (lines)
                              LessonComparison(guide, step, strokes)
                            else
                              AspectRatio(
                                  aspectRatio: 1,
                                  child: InteractiveViewer(
                                      maxScale: 5, child: reference())),
                            const SizedBox(height: 10),
                            Text(
                                lines
                                    ? 'Slide across step ${step + 1} to compare. Try Overlay to check the spacing.'
                                    : studioChecks[guide.name] ??
                                        'Look for the largest shape first. Where does it sit in the picture?',
                                style: const TextStyle(
                                    color: studioAccent, fontSize: 16)),
                          ]))),
                  Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Back to lesson'))),
                ]))));
    if (mounted && resume) play(resume: true);
  }

  Widget panel() => SingleChildScrollView(
      key: ValueKey(step),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Tooltip(
              message: 'View reference',
              child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                      onTap: compare,
                      child: SizedBox.square(
                          dimension: 62,
                          child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: reference()))))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('STEP ${step + 1} OF ${guide.steps.length}',
                    style: studioLabel),
                const SizedBox(height: 4),
                FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                        drawing
                            ? 'Your turn'
                            : paper
                                ? 'Draw on paper'
                                : 'Watch closely',
                        style: studioTitle))
              ])),
          IconButton(
              tooltip: narrate ? 'Mute coach' : 'Read aloud',
              isSelected: narrate,
              onPressed: () {
                setState(() => narrate = !narrate);
                if (narrate) {
                  voice.speak(current.text);
                } else {
                  voice.dispose();
                }
              },
              icon: Icon(
                  narrate ? Icons.volume_up_rounded : Icons.volume_off_outlined,
                  color: studioAccent)),
        ]),
        if (resumed)
          Row(children: [
            const Icon(Icons.bookmark_added_outlined,
                size: 18, color: studioAccent),
            const SizedBox(width: 6),
            const Expanded(
                child: Text('Lesson resumed',
                    style: TextStyle(color: studioAccent))),
            TextButton(onPressed: restart, child: const Text('Start over')),
          ]),
        const SizedBox(height: 6),
        Text(current.text,
            style:
                const TextStyle(fontSize: 17, height: 1.3, color: studioInk)),
        const SizedBox(height: 10),
        Text(prompt,
            style: const TextStyle(
                fontSize: 15,
                height: 1.3,
                color: studioAccent,
                fontWeight: FontWeight.w600)),
        if (!paper && check == null)
          Row(children: [
            Flexible(
              flex: 2,
              child: TextButton.icon(
                  onPressed: pointer != null
                      ? null
                      : () {
                          interactive = !interactive;
                          hints = true;
                          cue = null;
                          practice();
                        },
                  icon: Icon(interactive ? Icons.close : Icons.gesture),
                  label: Text(
                      interactive ? 'Exit tutorial' : 'Interactive tutorial')),
            ),
            if (drawing && tutorial != null && !tutorial!.done)
              IconButton(
                  tooltip: 'Show this part',
                  onPressed: pointer == null ? showPart : null,
                  icon:
                      const Icon(Icons.play_circle_fill, color: studioAccent)),
            if (drawing && tutorial != null)
              Expanded(
                  child: LinearProgressIndicator(
                      value: tutorial!.part / tutorial!.count,
                      color: studioAccent,
                      semanticsLabel: 'Sections completed')),
          ]),
        if (drawing && check != null)
          Wrap(spacing: 6, children: [
            TextButton.icon(
                onPressed: () => compare(lines: true),
                icon: const Icon(Icons.compare),
                label: const Text('Compare lines')),
            TextButton.icon(
                onPressed: reviewLines,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('AI drawing coach')),
            if (!exercise && result != null && result!.issue != Issue.none)
              TextButton.icon(
                  onPressed: warmup,
                  icon: const Icon(Icons.school_outlined),
                  label: Text('Practice ${history.suggested(result!).name}')),
          ]),
        if (drawing && check != null)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 16, children: [
                Text('Lines covered  ${check!.coverage}%', style: studioLabel),
                Text('Accuracy  ${check!.accuracy}%', style: studioLabel),
              ])),
        const SizedBox(height: 4),
        SizedBox(
            height: 64,
            child: ListView.builder(
                key: ValueKey(step),
                controller: rail,
                scrollDirection: Axis.horizontal,
                itemCount: guide.steps.length,
                itemExtent: 72,
                itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            side: BorderSide(
                                width: 2,
                                color: i == step
                                    ? studioAccent
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(12)),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                            onTap: widget.independent && i > furthest
                                ? null
                                : () {
                                    change(i);
                                    checkpoint();
                                  },
                            child: Semantics(
                                label: 'Step ${i + 1}',
                                selected: i == step,
                                child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: StudyArt(guide, stage: i))))))))
      ]));

  final rail = ScrollController(keepScrollOffset: false);

  Widget actions() {
    final ready = paper || (drawing && feedback != null);
    return Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Row(children: [
          IconButton.outlined(
              tooltip: 'Previous',
              onPressed: step == 0
                  ? null
                  : () {
                      change(step - 1);
                      checkpoint();
                    },
              icon: const Icon(Icons.arrow_back)),
          const SizedBox(width: 4),
          TextButton(
              onPressed: () {
                if (paper) {
                  practice();
                } else {
                  setState(() {
                    pointer = null;
                    drawing = false;
                    paper = true;
                    demo.value = 1;
                  });
                  checkpoint();
                }
              },
              child: Text(paper ? 'In app' : 'On paper')),
          const SizedBox(width: 6),
          Expanded(
              child: FilledButton(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: studioAccent),
                  onPressed: ready
                      ? advance
                      : !drawing
                          ? practice
                          : marks.isEmpty
                              ? null
                              : () {
                                  segment.reset();
                                  setState(() {
                                    check = PracticeCheck(current);
                                    feedback = check!.evaluate(marks);
                                    cue = null;
                                    history.record(guide, step, check!);
                                    result = history.recent.first;
                                    if (narrate) voice.speak(feedback!);
                                  });
                                },
                  child: Text(
                      ready
                          ? (last ? 'Finish study' : 'Next step')
                          : drawing
                              ? 'Check lines'
                              : interactive
                                  ? 'Continue tutorial'
                                  : 'Try it',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)))),
        ]));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 800 || (size.width >= 560 && size.height < 500);
    final details = ColoredBox(
        color: studioPaper,
        child: Column(children: [Expanded(child: panel()), actions()]));
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(guide.name,
                    style: studioTitle.copyWith(fontSize: 22))),
            centerTitle: true,
            backgroundColor: Colors.white,
            actions: [
              if (focus != full)
                AnimatedBuilder(
                    animation: demo,
                    builder: (_, child) {
                      final whole = overview ||
                          (!drawing && last && demo.isCompleted && !manualZoom);
                      return IconButton(
                          tooltip:
                              whole ? 'Zoom to detail' : 'Show whole picture',
                          icon:
                              Icon(whole ? Icons.zoom_in : Icons.zoom_out_map),
                          onPressed: pointer == null
                              ? () => setState(() {
                                    manualZoom = true;
                                    overview = !whole;
                                  })
                              : null);
                    }),
              if (widget.allowTrace && !exercise)
                TextButton.icon(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Trace'))
            ],
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                    color: studioAccent,
                    backgroundColor: studioPaper,
                    value: (step + 1) / guide.steps.length))),
        body: SafeArea(
            child: LayoutBuilder(
                builder: (context, box) => wide
                    ? Row(children: [
                        Expanded(child: board()),
                        SizedBox(
                            width: (box.maxWidth * .45).clamp(310, 420),
                            child: details)
                      ])
                    : Column(children: [
                        Expanded(child: board()),
                        SizedBox(
                            height: (box.maxHeight * .49).clamp(180, 352),
                            child: details)
                      ]))));
  }
}
