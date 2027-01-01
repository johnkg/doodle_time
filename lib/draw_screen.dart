import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'board_painter.dart';
import 'paper_gestures.dart';
import 'portfolio.dart';
import 'coloring_gallery.dart';
import 'daily.dart';
import 'drawing_controller.dart';
import 'drawing_store.dart';
import 'guide_painter.dart';
import 'line_study.dart';
import 'guided_lesson.dart';
import 'guides.dart';
import 'lesson_practice.dart';
import 'models.dart';
import 'pages.dart';
import 'parental_gate.dart';
import 'save_png_stub.dart' if (dart.library.js_interop) 'save_png_web.dart';
import 'sound_service.dart';
import 'speech_service.dart';
import 'unlock.dart';
import 'studio_style.dart';

enum _Mode { study, paper, canvas }

class DrawScreen extends StatefulWidget {
  const DrawScreen(
      {super.key,
      this.store,
      this.progressStore,
      this.now,
      this.initialGuide,
      this.initialPage});
  final ColoringPage? initialPage;
  final DrawingGuide? initialGuide;

  /// Clock, injectable for tests. Null = real time.
  final DateTime Function()? now;

  /// Where to keep the drawing between launches. Null = don't save.
  final DrawingStore? store;

  /// Where finished lessons (stickers) are kept. Null = don't save.
  final ProgressStore? progressStore;

  @override
  State<DrawScreen> createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  late final DrawingController c = DrawingController(store: widget.store)
    ..color = kPalette.last
    ..brushSize = 2;
  bool _colors = false;
  final SoundService sound = SoundService();
  final SpeechService speech = SpeechService();
  final GlobalKey _boardKey = GlobalKey();
  bool _full = false;
  double _opacity = .27;
  DrawingGuide? _guide;
  int _step = 0;
  int _replay = 0;
  bool _trace = false;
  bool _traceTips = true;

  /// True while the child draws on real paper: the lesson fills the screen
  /// and there is no canvas.
  bool _paper = false;
  Set<String> _done = {};

  DateTime get _today => widget.now?.call() ?? DateTime.now();

  /// The daily card shows on a fresh, empty canvas.
  bool get _showDaily => _guide == null && !c.canUndo && c.page == null;

  bool _hasLessonCanvas = false;

  Future<bool> _prepareCanvas() async {
    if ((c.canUndo || c.canRedo || c.page != null) && !await _confirmClear()) {
      return false;
    }
    if (!mounted) return false;
    c.setPage(null);
    c.setColor(kPalette.last);
    c.setBrushSize(2);
    return true;
  }

  Future<void> _startGuide(DrawingGuide g,
      {bool paper = false, bool trace = false}) async {
    if (!paper && !await _prepareCanvas()) return;
    if (!mounted) return;
    _hasLessonCanvas = !paper;
    setState(() {
      _guide = g;
      _colors = false;
      _trace = trace;
      _step = 0;
      _paper = paper;
    });
    _speakStep();
  }

  /// Asks where the child wants to draw, then starts the lesson.
  Future<void> _chooseMode(DrawingGuide g) async {
    final mode = await showDialog<_Mode>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(g.name,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _finishedArt(g, 120),
            Text(
                studioSkills[g.name] ??
                    [
                      'First shapes',
                      'Building forms',
                      'Fine details'
                    ][g.level - 1],
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, _Mode.study),
                icon: const Icon(Icons.draw_outlined),
                label: const Text('Drawing study · 8 stages')),
            const SizedBox(height: 12),
            Text('Line practice · ${g.steps.length} steps'),
            Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, _Mode.paper),
                  child: const Text('On paper')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, _Mode.canvas),
                  child: const Text('In the app')),
            ]),
          ],
        ),
      ),
    );
    if (mode == null || !mounted) return;
    if (mode == _Mode.study) {
      await _showStudy(g);
      return;
    }
    await _startGuide(g, paper: mode == _Mode.paper);
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Future.wait([c.restore(), _loadProgress()]);
    if (mounted && c.page != null) setState(() => _colors = true);
    final page = widget.initialPage;
    if (mounted && page != null && page != c.page) await _selectPage(page);
    final guide = widget.initialGuide;
    if (mounted && guide != null) await _startGuide(guide, trace: true);
  }

  Future<void> _loadProgress() async {
    final store = widget.progressStore;
    if (store == null) return;
    try {
      final done = await store.loadDone();
      if (mounted) setState(() => _done = done);
    } catch (_) {
      // Unreadable progress: start with no stickers.
    }
  }

  @override
  void dispose() {
    c.saveNow();
    c.dispose();
    sound.dispose();
    speech.dispose();
    super.dispose();
  }

  /// Reads the current lesson step aloud (follows the Sounds switch).
  void _speakStep() {
    final g = _guide;
    if (g == null || !sound.enabled) return;
    final text = g.steps[_step].text;
    speech
        .speak(_paper && _step == 0 ? 'Get a pencil and a paper. $text' : text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: studioPaper,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) {
              final screen = box.biggest;
              // Wide landscape: lesson goes in a column beside the canvas.
              final wide =
                  screen.width >= 900 && screen.width >= screen.height * 1.2;
              final sideLesson = wide && (_guide != null || c.page == null);
              if (_guide != null && _paper) return _paperLesson(screen, wide);
              if (_full) {
                return Stack(fit: StackFit.expand, children: [
                  _canvas(),
                  Positioned(
                      top: 10,
                      right: 18,
                      child: Material(
                          color: studioPaper,
                          borderRadius: BorderRadius.circular(28),
                          child: Row(children: [
                            IconButton(
                                tooltip: 'Undo',
                                onPressed: c.canUndo ? c.undo : null,
                                icon: const Icon(Icons.undo)),
                            IconButton(
                                tooltip: 'Redo',
                                onPressed: c.canRedo ? c.redo : null,
                                icon: const Icon(Icons.redo)),
                            IconButton(
                                tooltip: 'Exit full screen',
                                onPressed: () => setState(() => _full = false),
                                icon: const Icon(Icons.fullscreen_exit))
                          ])))
                ]);
              }
              return Column(
                children: [
                  _topBar(),
                  if (_guide == null && guidesByPicture[c.page?.name] != null)
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(children: [
                          Expanded(
                              child: Text(c.page!.name,
                                  style: studioTitle.copyWith(fontSize: 19))),
                          TextButton.icon(
                              onPressed: () =>
                                  _showStudy(guidesByPicture[c.page!.name]!),
                              icon:
                                  const Icon(Icons.play_circle_outline_rounded),
                              label: const Text('Drawing guide')),
                        ])),
                  if (_guide != null && !wide)
                    _guidePanel(screen)
                  else if (!wide && _showDaily) ...[
                    _dailyBanner(),
                  ],
                  Expanded(
                    child: sideLesson
                        ? Row(
                            children: [
                              SizedBox(
                                width:
                                    (screen.width * 0.27).clamp(280.0, 360.0),
                                child: _guide == null
                                    ? _dailyBanner(side: true)
                                    : _guideSidePanel(),
                              ),
                              Expanded(child: _canvas()),
                            ],
                          )
                        : _canvas(),
                  ),
                  _bottomPanel(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---- top bar ------------------------------------------------------------

  Widget _topBar() {
    final compact = MediaQuery.sizeOf(context).width < 940;
    Widget action(String label, IconData icon, VoidCallback? onTap) => compact
        ? IconButton(
            constraints: const BoxConstraints.tightFor(width: 42, height: 48),
            style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            tooltip: label,
            icon: Icon(icon),
            onPressed: onTap)
        : Tooltip(
            message: label,
            child: TextButton.icon(
                onPressed: onTap, icon: Icon(icon), label: Text(label)));
    return Padding(
        padding:
            EdgeInsets.symmetric(horizontal: compact ? 4 : 16, vertical: 6),
        child: Row(children: [
          IconButton(
              tooltip: 'Learning path',
              icon: const Icon(Icons.arrow_back_rounded, color: studioInk),
              onPressed: () => Navigator.pop(context)),
          Expanded(
              child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text('Sketchbook',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          studioTitle.copyWith(fontSize: compact ? 18 : 22)))),
          action('My drawings', Icons.collections_outlined, _organize),
          action('Pictures', Icons.auto_stories_outlined, _pickPage),
          action('Undo', Icons.undo_rounded, c.canUndo ? c.undo : null),
          action('Redo', Icons.redo_rounded, c.canRedo ? c.redo : null),
          action(
              'Clear',
              Icons.delete_outline,
              c.canUndo
                  ? () async {
                      if (await _confirmClear() && mounted) c.clear();
                    }
                  : null),
          action('Grown-ups', Icons.lock_outline, _grownUps),
        ]));
  }

  String? _artTitle;
  String? _lastArchive;
  Future<bool> _keep(bool finished, {bool automatic = false}) async {
    if (c.ops.isEmpty) return true;
    final size = _boardKey.currentContext?.size;
    if (!finished && automatic && _lastArchive == c.encode()) return true;
    final a = Artwork(
        _guide?.name ?? c.page?.name ?? _artTitle ?? 'Free sketch',
        c.encode(),
        c.aspect ?? size?.aspectRatio ?? 1,
        finished,
        DateTime.now(),
        _guide == null || _paper ? null : _step,
        _guide?.design);
    try {
      await Portfolio.add(a);
      _lastArchive = a.data;
      if (!automatic && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved in My drawings')));
      }
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save. Check your device storage.')));
      }
      return false;
    }
  }

  Future<void> _gallery() async {
    List<Artwork> items;
    try {
      items = await Portfolio.read();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Local storage is unavailable.')));
      }
      return;
    }
    if (!mounted) return;
    final a = await Navigator.push<Artwork>(
        context, MaterialPageRoute(builder: (_) => MyGallery(items)));
    if (!mounted || a == null) return;
    if (c.canUndo &&
        c.encode() != a.data &&
        !await _keep(false, automatic: true)) {
      return;
    }
    if (!mounted) return;
    c.decode(a.data);
    c.aspect = a.aspect;
    setState(() {
      _colors = c.page != null;
      _artTitle = a.title;
      _guide = a.step == null
          ? null
          : a.design != null && designNames.contains(a.title)
              ? designLesson(a.title, a.design!)
              : drawingGuides.where((g) => g.name == a.title).firstOrNull;
      _step = a.step ?? 0;
      _trace = _guide != null;
      _hasLessonCanvas = _trace;
      _paper = false;
    });
    await c.saveNow();
  }

  void _organize() {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    showModalBottomSheet<void>(
        context: context,
        builder: (ctx) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.collections_outlined),
                  title: const Text('My drawings'),
                  subtitle: const Text('Resume, replay, compare or export'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _gallery();
                  }),
              for (final complete in [false, true])
                ListTile(
                    leading: Icon(complete
                        ? Icons.check_circle_outline
                        : Icons.bookmark_border),
                    title:
                        Text(complete ? 'Save finished drawing' : 'Save draft'),
                    enabled: c.canUndo,
                    onTap: () {
                      Navigator.pop(ctx);
                      _keep(complete);
                    }),
            ])));
  }

  Future<void> _grownUps() async {
    final ok = await showParentalGate(context);
    if (!ok || !mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Save picture (web)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _savePicture();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.lock_open),
                title: const Text('Unlock all lessons'),
                value: _done.contains(unlockAllKey),
                onChanged: (v) {
                  final next = {..._done};
                  v ? next.add(unlockAllKey) : next.remove(unlockAllKey);
                  setState(() => _done = next);
                  setSheetState(() {});
                  widget.progressStore?.saveDone(next).catchError((_) {});
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up),
                title: const Text('Sounds and voice'),
                value: sound.enabled,
                onChanged: (v) => setSheetState(() => sound.enabled = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePicture() async {
    final messenger = ScaffoldMessenger.of(context);
    final boundary =
        _boardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return;
    final saved = await savePng(
      data.buffer.asUint8List(),
      'doodle-${DateTime.now().millisecondsSinceEpoch}.png',
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Saved! Look in your Downloads.'
              : 'Saving pictures works on web for now.',
        ),
      ),
    );
  }

  Future<bool> _confirmClear() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start over? 🧹', style: TextStyle(fontSize: 28)),
        content: c.canUndo
            ? const Text('Your drawing will be kept in My drawings.')
            : null,
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          FilledButton.tonal(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 56)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No', style: TextStyle(fontSize: 22)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 56)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
    if (yes != true) return false;
    if (c.canUndo && !await _keep(false, automatic: true)) return false;
    _artTitle = null;
    return true;
  }

  /// A locked lesson was tapped: say which lesson opens it.
  void _explainLocked(DrawingGuide before) {
    final line = 'Draw the ${before.name} first to open this one!';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('🔒 $line')));
    if (sound.enabled) speech.speak(line);
  }

  Future<void> _showStudy(DrawingGuide g) async {
    final finished = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => LineStudy(g, allowTrace: false)));
    if (mounted && finished == true) await _finishLesson(g);
  }

  Future<void> _selectPage(ColoringPage? page) async {
    if ((c.canUndo || c.canRedo) && !await _confirmClear()) return;
    if (!mounted) return;
    c.setPage(page);
    if (page != null && c.color == kPalette.last) c.setColor(kPalette[5]);
    setState(() {
      _guide = null;
      _colors = page != null;
    });
  }

  void _pickPage() {
    showModalBottomSheet<void>(
      backgroundColor: studioPaper,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
          child: DefaultTabController(
              length: 2,
              initialIndex: c.page == null ? 0 : 1,
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(children: [
                    Row(children: [
                      const Expanded(
                          child: Text('Drawing library', style: studioTitle)),
                      IconButton(
                          tooltip: 'Close library',
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close)),
                    ]),
                    TabBar(
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        labelColor: studioAccent,
                        indicatorColor: studioAccent,
                        tabs: [
                          Tab(text: 'Lessons · ${drawingGuides.length}'),
                          Tab(
                              text:
                                  'Color a picture · ${coloringPages.length}'),
                        ]),
                    Expanded(
                        child: TabBarView(children: [
                      SingleChildScrollView(
                          child: Column(children: [
                        for (final track in lessonTracks) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${track.name}   ${track.guides.where((g) => _done.contains(g.name)).length}/${track.guides.length}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: studioInk,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: track.guides
                                    .where((g) => _done.contains(g.name))
                                    .length /
                                track.guides.length,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 10),
                          // One chain of lessons: finish a lesson to open the next.
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < track.guides.length;
                                    i++) ...[
                                  if (i > 0)
                                    Container(
                                      width: 8,
                                    ),
                                  _LessonNode(
                                    guide: track.guides[i],
                                    locked: !isUnlocked(track, i, _done),
                                    done: _done.contains(track.guides[i].name),
                                    onTap: () {
                                      if (!isUnlocked(track, i, _done)) {
                                        _explainLocked(lessonBefore(track, i)!);
                                        return;
                                      }
                                      Navigator.pop(ctx);
                                      _chooseMode(track.guides[i]);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ])),
                      ColoringGallery(
                          includeBlank: true,
                          onGuide: (g) {
                            Navigator.pop(ctx);
                            _showStudy(g);
                          },
                          onSelected: (page) {
                            Navigator.pop(ctx);
                            _selectPage(page);
                          }),
                    ]))
                  ])))),
    );
  }

  // ---- daily drawing --------------------------------------------------------

  Widget _finishedArt(DrawingGuide g, double side) => SizedBox.square(
        dimension: side,
        child: StudyArt(g),
      );

  Widget _dailyBanner({bool side = false}) {
    if ((c.mirror || c.oval) && !c.canUndo && !c.canRedo) {
      return Container(
        margin: EdgeInsets.fromLTRB(12, 6, side ? 0 : 12, side ? 6 : 0),
        padding: EdgeInsets.all(side ? 20 : 12),
        decoration: _guideBox,
        alignment: Alignment.centerLeft,
        child: Semantics(
          liveRegion: true,
          child: Text(
            c.oval
                ? 'Want to draw an egg? Make a tall oval. Add a nest with the pencil.'
                : 'Want butterfly wings? Draw a loop on the left. Mirror makes the other wing.',
            style: const TextStyle(fontSize: 16, height: 1.3, color: studioInk),
          ),
        ),
      );
    }
    final today = _today;
    final g = dailyGuide(today);
    final doneToday = _done.contains(dayKey(today));
    final streak = dailyStreak(_done, today);
    final start = FilledButton.icon(
        style: FilledButton.styleFrom(
            backgroundColor: studioAccent, minimumSize: const Size(0, 44)),
        onPressed: () => _chooseMode(g),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(doneToday ? 'Again' : 'Start'));
    final heading = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(doneToday ? 'Done today!' : "Today's drawing",
              style: studioLabel.copyWith(letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text('Draw ${'AEIOU'.contains(g.name[0]) ? 'an' : 'a'} ${g.name}',
              style: studioTitle.copyWith(fontSize: side ? 24 : 18)),
          if (streak >= 2)
            Text('$streak days in a row',
                style: const TextStyle(color: studioAccent)),
        ]);
    return Container(
        margin: EdgeInsets.fromLTRB(12, 6, side ? 0 : 12, side ? 6 : 0),
        padding: EdgeInsets.all(side ? 20 : 12),
        decoration: _guideBox,
        child: side
            ? SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    heading,
                    const SizedBox(height: 16),
                    AspectRatio(aspectRatio: 1, child: StudyArt(g)),
                    const SizedBox(height: 16),
                    const Text(
                        'Use this sketch as a reference, or follow the eight stages of the drawing study.',
                        style: TextStyle(
                            height: 1.4, color: studioInk, fontSize: 16)),
                    const SizedBox(height: 18),
                    start,
                    const SizedBox(height: 12),
                    TextButton.icon(
                        onPressed: _pickPage,
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Browse drawings')),
                  ]))
            : Row(children: [
                _finishedArt(g, 64),
                const SizedBox(width: 10),
                Expanded(child: heading),
                start
              ]));
  }

  // ---- step-by-step guide ---------------------------------------------------

  /// Lesson picture; tap it to see it full size.
  Widget _guidePicture(DrawingGuide g) => GestureDetector(
        onTap: () => _showBigPicture(g),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffdae5e3), width: 1),
          ),
          child: TweenAnimationBuilder<double>(
            key: ValueKey((g.name, _step, _replay)),
            duration: Duration(
                milliseconds: MediaQuery.disableAnimationsOf(context)
                    ? 0
                    : 1700 +
                        math.min(2300, g.steps[_step].shapes.length * 150)),
            tween: Tween(begin: 0, end: 1),
            builder: (_, t, child) => CustomPaint(
                painter:
                    GuidePreviewPainter(g, _step, progress: t, pencil: true)),
          ),
        ),
      );

  /// Step label with the "hear it" and "close" buttons.
  Widget _guideHeader(DrawingGuide g) {
    const tight = BoxConstraints.tightFor(width: 40, height: 40);
    return Row(
      children: [
        Expanded(
          child: Text(
            '${g.name} · step ${_step + 1} of ${g.steps.length}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: studioInk,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Hear the step',
          constraints: tight,
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.volume_up),
          onPressed: () => speech.speak(g.steps[_step].text),
        ),
        IconButton(
          tooltip: _paper ? 'Draw in the app' : 'Draw on paper',
          constraints: tight,
          padding: EdgeInsets.zero,
          icon: Icon(_paper ? Icons.brush : Icons.description_outlined),
          onPressed: () async {
            if (!_hasLessonCanvas) {
              if (!await _prepareCanvas() || !mounted) return;
              _hasLessonCanvas = true;
            }
            setState(() => _paper = !_paper);
            if (_paper) _speakStep();
          },
        ),
        IconButton(
          tooltip: 'Close lesson',
          constraints: tight,
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.close),
          onPressed: () => setState(() => _guide = null),
        ),
      ],
    );
  }

  Widget _guideText(DrawingGuide g, double fontSize) => Text(
        SpeechService.speakable(g.steps[_step].text),
        style: TextStyle(fontSize: fontSize, color: studioInk, height: 1.3),
      );

  /// Back and Next (or Done) buttons.
  Widget _guideButtons(DrawingGuide g) {
    final isLast = _step == g.steps.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(value: (_step + 1) / g.steps.length),
        Row(children: [
          IconButton(
              tooltip: 'Replay strokes',
              onPressed: () => setState(() => _replay++),
              icon: const Icon(Icons.replay)),
          if (!_paper)
            IconButton(
                tooltip: _trace ? 'Hide tracing guide' : 'Show tracing guide',
                isSelected: _trace,
                onPressed: () => setState(() => _trace = !_trace),
                icon: const Icon(Icons.layers_outlined),
                selectedIcon: const Icon(Icons.layers)),
          if (_step > 0) ...[
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero, minimumSize: const Size(0, 48)),
                onPressed: () {
                  setState(() => _step--);
                  _speakStep();
                },
                child: const Text('Back', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero, minimumSize: const Size(0, 48)),
              onPressed: _nextStep,
              child: Text(isLast ? 'Done' : 'Next',
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
        ]),
      ],
    );
  }

  BoxDecoration get _guideBox => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffdae5e3), width: 1),
      );

  /// Lesson panel above the canvas (phones and portrait). The picture is sized
  /// by height as well as width so the canvas keeps most of the screen.
  Widget _guidePanel(Size screen) {
    final g = _guide!;
    final side =
        math.min(screen.width * 0.26, screen.height * 0.14).clamp(80.0, 150.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _guideBox,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: side, height: side, child: _guidePicture(g)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _guideHeader(g),
                      _guideText(g, 16),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _guideButtons(g),
          ],
        ),
      ),
    );
  }

  /// Lesson panel as a column left of the canvas (wide landscape screens), so
  /// the canvas keeps its full height and the picture can be big.
  Widget _guideSidePanel() {
    final g = _guide!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 0, 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _guideBox,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AspectRatio(aspectRatio: 1, child: _guidePicture(g)),
              const SizedBox(height: 10),
              _guideHeader(g),
              Align(
                alignment: Alignment.centerLeft,
                child: _guideText(g, 22),
              ),
              const SizedBox(height: 8),
              _guideButtons(g),
            ],
          ),
        ),
      ),
    );
  }

  /// Whole-screen lesson for drawing on real paper: big picture, one step at a
  /// time, no canvas.
  Widget _paperLesson(Size screen, bool wide) {
    final g = _guide!;
    // A square as big as fits; without the AspectRatio the picture has no
    // size of its own and collapses.
    final picture = Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: _guideBox,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _guidePicture(g),
            ),
          ),
        ),
      ),
    );
    final info = Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _guideBox,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _guideHeader(g),
              if (_step == 0)
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text('Get a pencil and a paper',
                      style: TextStyle(fontSize: 18, color: studioAccent)),
                ),
              _guideText(g, 24),
              const SizedBox(height: 8),
              _guideButtons(g),
            ],
          ),
        ),
      ),
    );
    return wide
        ? Row(
            children: [
              Expanded(child: picture),
              SizedBox(
                width: (screen.width * 0.34).clamp(300.0, 420.0),
                child: Align(alignment: Alignment.center, child: info),
              ),
            ],
          )
        : Column(
            children: [
              Expanded(child: picture),
              info,
            ],
          );
  }

  void _showBigPicture(DrawingGuide g) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: AspectRatio(
            aspectRatio: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CustomPaint(painter: GuidePreviewPainter(g, _step)),
            ),
          ),
        ),
      ),
    );
  }

  void _nextStep() {
    final g = _guide;
    if (g == null) return;
    if (_step < g.steps.length - 1) {
      setState(() => _step++);
      _speakStep();
      return;
    }
    _finishLesson(g);
  }

  Future<void> _finishLesson(DrawingGuide g) async {
    if (!_paper && _guide == g && c.canUndo) {
      await _keep(true, automatic: true);
      if (!mounted) return;
      _artTitle = g.name;
    }
    final isNew = !_done.contains(g.name);
    final next = lessonAfter(g);
    final opensNext = next != null && isNew && !_done.contains(unlockAllKey);
    final today = _today;
    final isDaily = g.name == dailyGuide(today).name;
    setState(() {
      _guide = null;
      _done = {..._done, g.name, if (isDaily) dayKey(today)};
    });
    sound.play('fill.wav');
    if (sound.enabled) {
      speech.speak('Great job! You drew a ${g.name}!'
          '${opensNext ? ' You opened the ${next.name}!' : ''}');
    }
    try {
      await widget.progressStore?.saveDone(_done);
    } catch (_) {
      // Progress is best effort.
    }
    if (!mounted) return;
    final advance = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, t, child) =>
                  Transform.scale(scale: t, child: child),
              child: _finishedArt(g, 116),
            ),
            const SizedBox(height: 8),
            Text(
              'You drew a ${g.name}! 🎉',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isNew ? 'New sticker ⭐' : 'Great job! ⭐',
              style: const TextStyle(fontSize: 20),
            ),
            if (studioChecks[g.name] case final check?)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(check, textAlign: TextAlign.center)),
            if (pencilCourse.contains(g) &&
                pencilCourse.every((study) => _done.contains(study.name)))
              const Text('Pencil studio complete!',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            if (opensNext)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '🔓 ${next.name} is open now',
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            if (isDaily) ...[
              const SizedBox(height: 8),
              const Text(
                "Today's drawing done! 🌟",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          if (next != null)
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Next · ${next.name}')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(140, 56)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Yay! 🎉', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
    if (mounted && advance == true && next != null) await _chooseMode(next);
  }

  // ---- canvas -------------------------------------------------------------

  Widget _canvas() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: LayoutBuilder(
          builder: (context, constraints) => Align(
              alignment: _guide == null && c.page == null && !_full
                  ? Alignment.bottomCenter
                  : Alignment.center,
              child: AspectRatio(
                  aspectRatio: c.aspect ?? constraints.biggest.aspectRatio,
                  child: DecoratedBox(
                    key: const ValueKey('canvas'),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xffdae5e3)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(21),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final size = box.biggest;
                          c.graphite = !_colors;
                          return PaperGestures(
                            controller: c,
                            key: ValueKey((c.page, _guide)),
                            onTapTool: () => sound.play(
                                c.tool == Tool.fill ? 'fill.wav' : 'pop.wav'),
                            child: Stack(fit: StackFit.expand, children: [
                              RepaintBoundary(
                                key: _boardKey,
                                child: c.page?.tile == null
                                    ? CustomPaint(
                                        size: size, painter: BoardPainter(c))
                                    : ColoringSheet(
                                        tile: c.page!.tile!,
                                        builder: (image) => CustomPaint(
                                            size: size,
                                            painter:
                                                BoardPainter(c, sheet: image))),
                              ),
                              if (_guide != null && _trace)
                                IgnorePointer(
                                    child: Opacity(
                                        opacity: _opacity,
                                        child: CustomPaint(
                                            painter: GuidePreviewPainter(
                                                _guide!, _step)))),
                              if (_guide != null &&
                                  _trace &&
                                  _traceTips &&
                                  _opacity > 0 &&
                                  c.live != null &&
                                  c.tool == Tool.brush)
                                IgnorePointer(
                                    child: CustomPaint(
                                        painter: TraceCuePainter(
                                            _guide!.steps[_step],
                                            c.live!.points.last))),
                            ]),
                          );
                        },
                      ),
                    ),
                  )))),
    );
  }

  // ---- bottom panel -------------------------------------------------------

  void _opacityControls() {
    showModalBottomSheet<void>(
        context: context,
        builder: (_) => StatefulBuilder(
            builder: (_, refresh) => SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Tracing opacity · ${(_opacity * 100).round()}%',
                          style: studioTitle.copyWith(fontSize: 20)),
                      Slider(
                          value: _opacity,
                          onChanged: (v) {
                            setState(() {
                              _trace = true;
                              _opacity = v;
                            });
                            refresh(() {});
                          }),
                      SwitchListTile(
                          title: const Text('Live tracing tips'),
                          value: _traceTips,
                          onChanged: (v) {
                            setState(() => _traceTips = v);
                            refresh(() {});
                          }),
                      const Text(
                          'Pinch with two fingers to zoom and move the paper.'),
                    ])))));
  }

  Widget _bottomPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                IconButton(
                    tooltip: 'Full screen',
                    icon: const Icon(Icons.fullscreen),
                    onPressed: () => setState(() => _full = true)),
                if (_guide != null)
                  IconButton(
                      tooltip: 'Tracing opacity',
                      icon: const Icon(Icons.opacity),
                      onPressed: _opacityControls),
                if (c.page != null)
                  _ToolButton(
                    icon: Icons.format_color_fill,
                    label: 'Fill',
                    selected: c.tool == Tool.fill,
                    onTap: () => c.setTool(Tool.fill),
                  ),
                _ToolButton(
                  icon: Icons.edit_outlined,
                  label: 'Pencil',
                  selected: c.tool == Tool.brush &&
                      !c.mirror && !c.straightLine && !c.oval,
                  onTap: () => c.setTool(Tool.brush),
                ),
                _ToolButton(
                  icon: Icons.auto_fix_normal_outlined,
                  label: 'Erase',
                  selected: c.tool == Tool.eraser,
                  onTap: () => c.setTool(Tool.eraser),
                ),
                if (_guide == null && c.page == null)
                  _ToolButton(
                    icon: Icons.flip,
                    label: 'Mirror',
                    selected: c.mirror,
                    onTap: () => c.setTool(Tool.brush, mirror: !c.mirror),
                  ),
                if (_guide == null && c.page == null)
                  _ToolButton(
                    icon: Icons.horizontal_rule,
                    label: 'Line',
                    selected: c.straightLine,
                    onTap: () => c.setTool(Tool.brush, line: !c.straightLine),
                  ),
                if (_guide == null && c.page == null)
                  Tooltip(
                    message: 'Drag from one corner to the other to draw an oval.',
                    child: _ToolButton(
                      icon: Icons.circle_outlined,
                      label: 'Oval',
                      selected: c.oval,
                      onTap: () => c.setTool(Tool.brush, oval: !c.oval),
                    ),
                  ),
                for (final item in [
                  (Tool.shade, Icons.gradient, 'Shade'),
                  (Tool.blend, Icons.blur_on, 'Blend'),
                  (Tool.lift, Icons.blur_circular, 'Soft erase')
                ])
                  _ToolButton(
                      icon: item.$2,
                      label: item.$3,
                      selected: c.tool == item.$1,
                      onTap: () => c.setTool(item.$1)),
                _ToolButton(
                  icon: Icons.emoji_emotions_outlined,
                  label: 'Stamp',
                  selected: c.tool == Tool.stamp,
                  onTap: () => c.setTool(Tool.stamp),
                ),
                const SizedBox(width: 4),
                for (final s in [2.0, ...kBrushSizes])
                  _SizeDot(
                    size: s,
                    selected: c.brushSize == s,
                    onTap: () => c.setBrushSize(s),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: c.tool == Tool.stamp ? _stampRow() : _colorRow(),
          ),
        ],
      ),
    );
  }

  Widget _colorRow() {
    return Row(
      children: [
        TextButton.icon(
            onPressed: () {
              setState(() => _colors = !_colors);
              if (!_colors) c.setColor(kPalette.last);
            },
            icon: Icon(_colors ? Icons.edit_outlined : Icons.palette_outlined),
            label: Text(_colors ? 'Graphite' : 'Colors')),
        if (_colors) _RainbowDot(selected: c.rainbow, onTap: c.setRainbow),
        for (final col in _colors
            ? kPalette
            : const [
                Color(0xff212121),
                Color(0xff45484c),
                Color(0xff73777b),
                Color(0xffa6acb0),
                Color(0xffd3d7db)
              ])
          _ColorDot(
            color: col,
            selected: !c.rainbow && c.color == col,
            onTap: () => c.setColor(col),
          ),
      ],
    );
  }

  Widget _stampRow() {
    return Row(
      children: [
        for (final s in kStamps)
          _StampChoice(
            emoji: s,
            selected: c.stamp == s,
            onTap: () => c.setStamp(s),
          ),
      ],
    );
  }
}

// ---- small widgets ----------------------------------------------------------

class _ToolButton extends StatelessWidget {
  const _ToolButton(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : studioInk;
    return Semantics(
        selected: selected,
        button: true,
        child: Material(
            color: selected ? studioAccent : Colors.white,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: onTap,
                child: SizedBox(
                    width: 60,
                    height: 55,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 22, color: color),
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(label,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: color,
                                      fontWeight: FontWeight.w600))),
                        ])))));
  }
}

class _SizeDot extends StatelessWidget {
  const _SizeDot({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? studioAccent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFF424242),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? studioInk : Colors.black12,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}

class _RainbowDot extends StatelessWidget {
  const _RainbowDot({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(colors: [
            Colors.red,
            Colors.orange,
            Colors.yellow,
            Colors.green,
            Colors.blue,
            Colors.purple,
            Colors.red,
          ]),
          border: Border.all(
            color: selected ? studioInk : Colors.black12,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}

class _StampChoice extends StatelessWidget {
  const _StampChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? const Color(0xffe2f3ee) : Colors.white,
          border: Border.all(
            color: selected ? studioAccent : Colors.black12,
            width: selected ? 4 : 2,
          ),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 30)),
      ),
    );
  }
}

/// Lesson preview with the same artwork and progress as the learning path.
class _LessonNode extends StatelessWidget {
  const _LessonNode({
    required this.guide,
    required this.locked,
    required this.done,
    required this.onTap,
  });

  final DrawingGuide guide;
  final bool locked;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: locked ? '${guide.name}, locked' : guide.name,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 96,
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: done ? studioAccent : const Color(0xffdae5e3),
                          width: done ? 2 : 1),
                    ),
                    child: Opacity(
                      opacity: locked ? 0.78 : 1,
                      child: StudyArt(guide),
                    ),
                  ),
                  if (locked)
                    const Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                            radius: 14, child: Icon(Icons.lock, size: 16))),
                  if (done)
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(Icons.check_circle,
                          color: studioAccent, size: 22),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                guide.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: locked ? Colors.black38 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
