import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'guides.dart';
import 'speech_service.dart';
import 'studio_style.dart';

class DrawingStory {
  const DrawingStory(this.title, this.subject, this.scenes);
  final String title, subject;
  final List<String> scenes;
  DrawingGuide get guide => drawingGuides.firstWhere((g) => g.name == subject);
}

const stories = [
  DrawingStory('The moon\'s missing star', 'Star wizard', [
    'Every night, Sol counted the stars from the hill. Tonight there were only six.',
    'A little blink came from the grass. A star had tumbled down and landed on Sol\'s hat.',
    'Sol tipped the hat toward the moon. The little star rode a gust of wind back home.',
    'Draw Sol with a tall, curling hat. What would you tuck into the hatband for the next adventure?'
  ]),
  DrawingStory('A garden in a pocket', 'Lucky plant', [
    'A seed slept in the pocket of a blue coat all winter. It dreamed of a window of its own.',
    'One rainy morning, a hand found the seed and laid it in a little pot by the glass.',
    'A green tip pushed through the soil. Two leaves stretched out to catch the sun.',
    'Draw the little plant. Give its pot a face that shows how it feels in the sunshine.'
  ]),
  DrawingStory('A song for the sea', 'Dolphin', [
    'Pip listened to the boats knocking against the pier. Tap, tap, splash. It sounded like a song.',
    'Pip sang the tune into the deep blue water. A string of bubbles rose in reply.',
    'Out of the waves leapt a dolphin! It tapped the water with its tail. Tap, tap, splash.',
    'Draw the dolphin in midair. Add a trail of bubbles to show the rhythm of its song.'
  ]),
];

class Stories extends StatelessWidget {
  const Stories(this.done, {super.key});
  final Set<String> done;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: studioPaper,
      appBar: AppBar(title: const Text('Drawing stories')),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(padding: const EdgeInsets.all(18), children: [
                    const Text('Read, listen, draw', style: studioTitle),
                    const SizedBox(height: 10),
                    const Text(
                        'Each short story ends with a drawing for you to finish your way.'),
                    const SizedBox(height: 16),
                    for (final (i, s) in stories.indexed)
                      Card(
                          clipBehavior: Clip.antiAlias,
                          color: Colors.white,
                          child: InkWell(
                              onTap: () async {
                                final draw = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => StoryReader(i)));
                                if (context.mounted && draw == true) {
                                  Navigator.pop(context, s.guide);
                                }
                              },
                              child: Row(children: [
                                SizedBox(
                                    width: 110,
                                    height: 120,
                                    child:
                                        CustomPaint(painter: Scene(i, 2, 1))),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(s.title,
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: studioInk)),
                                      Text('Draw ${s.subject}',
                                          style: const TextStyle(
                                              color: studioAccent))
                                    ])),
                                Icon(
                                    done.contains(s.subject)
                                        ? Icons.check_circle
                                        : Icons.play_circle_outline,
                                    color: studioAccent),
                                const SizedBox(width: 10)
                              ])))
                  ])))));
}

class StoryReader extends StatefulWidget {
  const StoryReader(this.index, {super.key});
  final int index;
  @override
  State<StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<StoryReader>
    with SingleTickerProviderStateMixin {
  late final animation =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..forward();
  final speech = SpeechService();
  int page = 0;
  bool voice = false;
  DrawingStory get story => stories[widget.index];
  void move(int n) {
    speech.dispose();
    setState(() => page = n);
    animation.forward(from: 0);
    if (voice) speech.speak(story.scenes[page]);
  }

  @override
  void dispose() {
    animation.dispose();
    speech.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = page == story.scenes.length - 1;
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: Text(story.title), actions: [
          IconButton(
              tooltip: voice ? 'Mute story' : 'Read story aloud',
              onPressed: () {
                setState(() => voice = !voice);
                if (voice) {
                  speech.speak(story.scenes[page]);
                } else {
                  speech.dispose();
                }
              },
              icon: Icon(voice ? Icons.volume_up : Icons.volume_off_outlined))
        ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child:
                        ListView(padding: const EdgeInsets.all(18), children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                              aspectRatio: 1.35,
                              child: AnimatedBuilder(
                                  animation: animation,
                                  builder: (context, _) => CustomPaint(
                                      painter: Scene(
                                          widget.index,
                                          page,
                                          MediaQuery.disableAnimationsOf(
                                                  context)
                                              ? 1
                                              : animation.value))))),
                      const SizedBox(height: 18),
                      Row(children: [
                        Text('PAGE ${page + 1} OF 4', style: studioLabel),
                        const Spacer(),
                        IconButton(
                            tooltip: 'Replay page',
                            onPressed: () => move(page),
                            icon: const Icon(Icons.replay))
                      ]),
                      Text(story.scenes[page],
                          style: const TextStyle(
                              color: studioInk, fontSize: 21, height: 1.5)),
                      const SizedBox(height: 26),
                      Row(children: [
                        IconButton.outlined(
                            tooltip: 'Previous page',
                            onPressed: page > 0 ? () => move(page - 1) : null,
                            icon: const Icon(Icons.arrow_back)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: FilledButton(
                                style: FilledButton.styleFrom(
                                    backgroundColor: studioAccent,
                                    minimumSize: const Size(0, 50)),
                                onPressed: () => last
                                    ? Navigator.pop(context, true)
                                    : move(page + 1),
                                child: Text(last
                                    ? 'Draw ${story.subject}'
                                    : 'Next page')))
                      ])
                    ])))));
  }
}

class Scene extends CustomPainter {
  Scene(this.index, this.page, this.t);
  final int index, page;
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 140, size.height / 104);
    final sky = [
      const Color(0xff293464),
      const Color(0xffb6e6de),
      const Color(0xffffdca4)
    ][index];
    const gold = Color(0xffffce65), cream = Color(0xfffff6db);
    final brush = Paint();
    c.drawRect(
        const Rect.fromLTWH(0, 0, 140, 104),
        brush
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [sky, index == 0 ? const Color(0xff9278ad) : cream])
              .createShader(const Rect.fromLTWH(0, 0, 140, 104)));
    brush.shader = null;
    void oval(double x, double y, double w, double h, Color color) =>
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h),
            brush..color = color);
    void star(double x, double y, double r) {
      c.drawPath(
          Path()
            ..addPolygon([
              for (int i = 0; i < 10; i++)
                Offset(x, y) +
                    Offset.fromDirection(
                        i * math.pi / 5 - math.pi / 2, r * (i.isEven ? 1 : .46))
            ], true),
          brush..color = gold);
    }

    void hill(double y, int color, double phase) {
      final p = Path()..moveTo(0, 104);
      for (int x = 0; x <= 140; x++) {
        p.lineTo(x.toDouble(), y + 3 * math.sin(x / 9 + phase));
      }
      c.drawPath(
          p
            ..lineTo(140, 104)
            ..close(),
          brush..color = Color(color));
    }

    if (index == 0) {
      oval(110, 22, 26, 26, cream);
      oval(115, 18, 22, 22, sky);
      for (int i = 0; i < 6; i++) {
        star(9 + i * 16, 10 + i % 3 * 9, 2.8 + math.sin(9 * t + i));
      }
      hill(78, 0xff445580, 1);
      hill(88, 0xff192e52, 3);
      c.drawPath(
          Path()
            ..moveTo(31, 67)
            ..quadraticBezierTo(34, 46, 53, 39)
            ..lineTo(62, 42)
            ..lineTo(51, 44)
            ..lineTo(64, 67)
            ..close(),
          brush..color = const Color(0xff8350b0));
      oval(47, 68, 52, 9, gold);
      oval(47, 76, 29, 14, cream);
      for (final x in [41.0, 53.0]) {
        oval(x, 76, 2, 3, studioInk);
      }
      if (page > 0) {
        final a = page == 1
            ? 0.0
            : page == 2
                ? Curves.easeInOut.transform(t)
                : 1.0;
        star(61 + 28 * a, 41 - 29 * a - 3 * math.sin(10 * t), 6);
      }
    } else if (index == 1) {
      oval(109, 21, 26, 26, gold);
      for (int i = 0; i < 6; i++) {
        oval(18 + i * 17 + 8 * t, 14 + i % 3 * 4, 22, 9, cream);
      }
      hill(85, 0xff4c9e83, 0);
      c.drawPath(
          Path()
            ..addPolygon(const [
              Offset(45, 63),
              Offset(95, 63),
              Offset(88, 96),
              Offset(52, 96)
            ], true),
          brush..color = const Color(0xffc75e46));
      c.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(41, 60, 58, 8), const Radius.circular(3)),
          brush..color = const Color(0xffeb9161));
      if (page < 2) {
        oval(70, page == 0 ? 37 : 37 + 22 * t, 8, 5, const Color(0xff855137));
      } else {
        final a = page == 2 ? Curves.easeOut.transform(t) : 1.0;
        c.save();
        c.translate(70, 60);
        c.scale(a);
        c.rotate(.09 * math.sin(7 * t));
        oval(0, -17, 3, 35, studioAccent);
        for (final sign in [-1, 1]) {
          c.save();
          c.rotate(sign * .7);
          oval(0, -25, 14, 30, const Color(0xff258558));
          c.restore();
        }
        oval(0, -33, 13, 30, const Color(0xff68b36f));
        c.restore();
      }
    } else {
      oval(102, 35, 33, 33, gold);
      hill(56, 0xff52adc1, 6 * t);
      if (page == 0) {
        c.drawPath(
            Path()
              ..addPolygon([
                Offset(14, 50 + t * 4),
                Offset(60, 50 + t * 4),
                const Offset(52, 62),
                const Offset(23, 62)
              ], true),
            brush..color = studioInk);
        c.drawPath(
            Path()
              ..addPolygon(
                  const [Offset(34, 49), Offset(34, 16), Offset(56, 49)], true),
            brush..color = Colors.white);
      }
      if (page >= 2) {
        c.save();
        c.translate(16 + 90 * t, 72 - 45 * 4 * t * (1 - t));
        c.rotate((t - .5) * 2);
        oval(0, 0, 46, 17, const Color(0xff315d87));
        oval(21, -1, 16, 5, const Color(0xff315d87));
        c.drawPath(
            Path()
              ..addPolygon(
                  const [Offset(-18, 0), Offset(-30, -8), Offset(-29, 9)], true)
              ..addPolygon(
                  const [Offset(-6, -7), Offset(-7, -16), Offset(6, -7)], true),
            brush..color = const Color(0xff315d87));
        oval(14, -3, 2, 2, Colors.white);
        c.restore();
      }
      hill(67, 0xff287fa0, 3 + 8 * t);
      hill(80, 0xff195780, 2 + 9 * t);
      for (int i = 0; i < 10; i++) {
        oval(28 + i * 7.0, 98 - (i * 7 + 35 * t) % 62, 3, 3, Colors.white70);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Scene old) =>
      old.page != page || old.t != t || old.index != index;
}
