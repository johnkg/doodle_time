import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'board_painter.dart';
import 'coloring_gallery.dart';
import 'drawing_controller.dart';
import 'parental_gate.dart';
import 'save_png_stub.dart' if (dart.library.js_interop) 'save_png_web.dart';
import 'studio_style.dart';

class Artwork {
  Artwork(this.title, this.data, this.aspect, this.finished, this.created,
      this.step,
      [this.design]);
  final String title, data;
  final double aspect;
  final bool finished;
  final DateTime created;
  final int? step, design;
  late final drawing = DrawingController()..decode(data);
  String get date => '${created.month}/${created.day}/${created.year}';
  String encode() => jsonEncode([
        title,
        data,
        aspect,
        finished,
        created.millisecondsSinceEpoch,
        step,
        design
      ]);
  factory Artwork.read(String source) {
    final a = jsonDecode(source) as List;
    return Artwork(
        a[0],
        a[1],
        (a[2] as num).toDouble(),
        a[3],
        DateTime.fromMillisecondsSinceEpoch(a[4]),
        a[5],
        a.length > 6 ? a[6] : null);
  }
}

/// Store each version independently. A full disk must never evict old work.
class Portfolio {
  static String scope = '';
  static Future<void> add(Artwork art) async {
    final prefix = "${scope}doodle.art.";
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
        '$prefix${art.created.microsecondsSinceEpoch}', art.encode())) {
      throw StateError('Storage unavailable');
    }
  }

  static Future<List<Artwork>> read() async {
    final prefix = "${scope}doodle.art.";
    final prefs = await SharedPreferences.getInstance();
    final items = <Artwork>[];
    for (final key in prefs.getKeys().where((key) => key.startsWith(prefix))) {
      try {
        items.add(Artwork.read(prefs.getString(key)!));
      } catch (_) {/* Skip one damaged entry. */}
    }
    items.sort((a, b) => b.created.compareTo(a.created));
    return items;
  }
}

class ArtView extends StatelessWidget {
  const ArtView(this.art, {super.key, this.progress = 1});
  final Artwork art;
  final double progress;
  @override
  Widget build(BuildContext context) {
    final c = art.drawing;
    final tile = c.page?.tile;
    Widget paint(ui.Image? sheet) => CustomPaint(
        size: Size.infinite,
        painter: BoardPainter(c, sheet: sheet, playback: progress));
    return Center(
        child: AspectRatio(
            aspectRatio: art.aspect,
            child: ClipRect(
                child: tile == null
                    ? paint(null)
                    : ColoringSheet(tile: tile, builder: paint))));
  }
}

class MyGallery extends StatefulWidget {
  const MyGallery(this.items, {super.key});
  final List<Artwork> items;
  @override
  State<MyGallery> createState() => _MyGalleryState();
}

class _MyGalleryState extends State<MyGallery> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final list = widget.items
        .where((a) => tab == 0 || a.finished == (tab == 1))
        .toList();
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('My drawings')),
        body: SafeArea(
            child: Column(children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('All')),
                    ButtonSegment(value: 1, label: Text('Finished')),
                    ButtonSegment(value: 2, label: Text('Drafts'))
                  ],
                  selected: {
                    tab
                  },
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => setState(() => tab = v.first))),
          Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('Save a drawing to see it here.'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(14),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: .8),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final a = list[i];
                        return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                                onTap: () async {
                                  final result = await Navigator.push<Artwork>(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              ArtDetail(a, widget.items)));
                                  if (context.mounted && result != null) {
                                    Navigator.pop(context, result);
                                  }
                                },
                                child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: ArtView(a)),
                                          Text(a.title,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                              overflow: TextOverflow.ellipsis),
                                          Text(
                                              '${a.finished ? "Finished" : "Draft"} · ${a.date}',
                                              style: const TextStyle(
                                                  color: studioAccent,
                                                  fontSize: 12)),
                                        ]))));
                      }))
        ])));
  }
}

class ArtDetail extends StatefulWidget {
  const ArtDetail(this.art, this.items, {super.key});
  final Artwork art;
  final List<Artwork> items;
  @override
  State<ArtDetail> createState() => _ArtDetailState();
}

class _ArtDetailState extends State<ArtDetail>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
      vsync: this,
      value: 1,
      duration: Duration(
          milliseconds:
              (widget.art.drawing.ops.length * 300).clamp(3000, 30000)));
  Artwork? before;
  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  Future<void> export(bool share) async {
    if (!await showParentalGate(context) || !mounted) return;
    final a = widget.art;
    final sheet = await a.drawing.page?.tile?.load();
    final size = a.aspect > 1
        ? Size(1600, 1600 / a.aspect)
        : Size(1600 * a.aspect, 1600);
    final recorder = ui.PictureRecorder();
    BoardPainter(a.drawing, sheet: sheet).paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(size.width.round(), size.height.round());
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (!mounted || bytes == null) return;
    if (share) {
      final yes = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: const Text('Share your drawing?'),
                  content: const Text(
                      'Choose where to share the PNG. Browsers without sharing will download it instead.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Continue')),
                  ]));
      if (yes != true || !mounted) return;
    }
    final action = share ? sharePng : savePng;
    final ok = await action(bytes.buffer.asUint8List(),
        'doodle-${a.created.millisecondsSinceEpoch}.png');
    if (mounted && !ok) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export unavailable or cancelled.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.art;
    final others = widget.items.where((b) => b != a).toList();
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: Text(a.title), actions: [
          IconButton(
              tooltip: 'Download PNG',
              icon: const Icon(Icons.download),
              onPressed: () => export(false)),
          IconButton(
              tooltip: 'Share or download',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => export(true)),
        ]),
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  if (others.isNotEmpty)
                    DropdownButton<Artwork>(
                        isExpanded: true,
                        hint: const Text('Compare with another drawing'),
                        value: before,
                        items: [
                          if (before != null)
                            const DropdownMenuItem<Artwork>(
                                child: Text('Show one drawing')),
                          for (final other in others)
                            DropdownMenuItem(
                                value: other,
                                child: Text(
                                    '${other.title} · ${other.date} · ${other.finished ? "Finished" : "Draft"}'))
                        ],
                        onChanged: (b) => setState(() => before = b)),
                  Expanded(
                      child: Row(children: [
                    if (before != null) Expanded(child: ArtView(before!)),
                    Expanded(
                        child: AnimatedBuilder(
                            animation: clock,
                            builder: (_, child) =>
                                ArtView(a, progress: clock.value))),
                  ])),
                  AnimatedBuilder(
                      animation: clock,
                      builder: (_, child) => Row(children: [
                            IconButton(
                                tooltip: clock.isAnimating
                                    ? 'Pause'
                                    : 'Replay drawing',
                                icon: Icon(clock.isAnimating
                                    ? Icons.pause
                                    : Icons.replay),
                                onPressed: () => setState(() {
                                      if (clock.isAnimating) {
                                        clock.stop();
                                      } else {
                                        clock.forward(
                                            from: clock.isCompleted
                                                ? 0
                                                : clock.value);
                                      }
                                    })),
                            Expanded(
                                child: Slider(
                                    value: clock.value,
                                    onChanged: (v) => clock.value = v))
                          ])),
                  FilledButton.icon(
                      icon: const Icon(Icons.draw_outlined),
                      label: const Text('Resume drawing'),
                      onPressed: () => Navigator.pop(context, a))
                ]))));
  }
}
