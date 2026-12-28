import 'package:flutter/material.dart';
import 'lesson_practice.dart';
import 'guides.dart';
import 'studio_style.dart';
import 'stroke_model.dart';

class Review {
  const Review(this.title, this.tip, this.focus);
  final String title, tip;
  final Offset? focus;

  static Review analyze(
      PracticeCheck check, List<PracticeStroke> marks, String fallback) {
    final points =
        marks.where((s) => s.isNotEmpty).expand(check.resample).toList();
    if (points.isEmpty || check.samples.isEmpty) {
      return const Review('Start with one line',
          'Follow the first part of the guide and check again.', null);
    }
    final goal = boundsOf(check.samples), actual = boundsOf(points);
    final delta = goal.center - actual.center;
    final direction = delta.dx.abs() > delta.dy.abs()
        ? (delta.dx > 0 ? 'right' : 'left')
        : (delta.dy > 0 ? 'down' : 'up');
    final gap =
        check.missed.isEmpty ? null : check.missed[check.missed.length ~/ 2];
    if (check.issue == Issue.none) {
      return Review(
          'You found the shape',
          'You reached ${check.coverage}% of the guide. Try the next step with the guide hidden, then show it to compare.',
          null);
    }
    final guess =
        points.length < 3 || check.samples.length < 8 || goal.longestSide < 12
            ? null
            : classify(features(check.samples, points));
    switch (guess) {
      case PatternType.shifted when delta.distance > check.tolerance:
        return Review(
            'Move a little $direction',
            'Keep the same size. Pick one end of your line and move it $direction toward the teal guide. Use it to place the rest.',
            gap);
      case PatternType.larger when actual.longestSide > goal.longestSide * 1.15:
        return Review(
            'Bring the edges closer',
            'Your drawing reaches past the guide. Find the two ends of the teal line first, then join them with a shorter stroke.',
            gap);
      case PatternType.smaller when actual.longestSide < goal.longestSide * .85:
        return Review(
            'Give the shape more room',
            'Your drawing is a little small. Look at both ends of the teal guide, then reach a little farther as you draw.',
            gap);
      case PatternType.unfinished when gap != null:
        return Review(
            'Connect the missing lines',
            'Start inside the orange ring. Follow the teal line until it meets a mark you already drew. Lift and check again.',
            gap);
      case PatternType.uneven when check.accuracy < 80:
        return Review(
            'Steady the line',
            'Look just ahead of your pencil. Draw one smooth section along the teal line, then lift before changing direction.',
            gap);
      default:
        return Review('Compare the lines', fallback, gap);
    }
  }
}

class _Comparison extends CustomPainter {
  _Comparison(this.step, this.lines, this.focus);
  final GuideStep step;
  final List<PracticeStroke> lines;
  final Offset? focus;
  @override
  void paint(Canvas canvas, Size size) {
    final box =
        step.bounds.expandToInclude(boundsOf(lines.expand((l) => l).toList()));
    final scale = size.shortestSide / (box.longestSide + 14);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-box.center.dx, -box.center.dy);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = studioAccent
      ..strokeWidth = 4 / scale;
    for (final shape in step.shapes) {
      if (shape.kind != GuideKind.shine) canvas.drawPath(shape.path, pen);
    }
    pen
      ..color = studioInk
      ..strokeWidth = 2 / scale;
    for (final line in lines) {
      if (line.length == 1) {
        canvas.drawCircle(line.first, 1 / scale, pen);
      } else {
        canvas.drawPath(Path()..addPolygon(line, false), pen);
      }
    }
    if (focus != null) {
      canvas.drawCircle(
          focus!,
          10 / scale,
          pen
            ..color = const Color(0xffe96827)
            ..strokeWidth = 3 / scale);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Comparison old) =>
      old.step != step || old.focus != focus || old.lines != lines;
}

Future<bool?> showDrawingCoach(BuildContext context, GuideStep step,
    PracticeCheck check, List<PracticeStroke> marks, String feedback) {
  final review = Review.analyze(check, marks, feedback);
  return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: studioPaper,
      builder: (context) => SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      const Icon(Icons.auto_awesome, color: studioAccent),
                      const SizedBox(width: 10),
                      const Expanded(
                          child: Text('AI drawing coach',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: studioInk))),
                      const CloseButton(),
                    ]),
                    Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: Column(children: [
                          SizedBox(
                              height: MediaQuery.sizeOf(context)
                                      .height
                                      .clamp(400, 880) *
                                  .29,
                              width: double.infinity,
                              child: CustomPaint(
                                  painter:
                                      _Comparison(step, marks, review.focus))),
                          const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: Wrap(
                                  spacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Icon(Icons.horizontal_rule,
                                        color: studioAccent),
                                    Text('Guide',
                                        style: TextStyle(
                                            color: studioAccent,
                                            fontWeight: FontWeight.bold)),
                                    SizedBox(width: 12),
                                    Icon(Icons.horizontal_rule,
                                        color: studioInk),
                                    Text('Your lines',
                                        style: TextStyle(
                                            color: studioInk,
                                            fontWeight: FontWeight.bold))
                                  ]))
                        ])),
                    const SizedBox(height: 16),
                    Text(review.title, style: studioTitle),
                    const SizedBox(height: 8),
                    Text(review.tip,
                        style: const TextStyle(
                            color: studioInk, fontSize: 17, height: 1.35)),
                    const SizedBox(height: 16),
                    if (check.issue != Issue.none)
                      FilledButton.icon(
                          style: FilledButton.styleFrom(
                              backgroundColor: studioAccent,
                              minimumSize: const Size(0, 48)),
                          onPressed: () => Navigator.pop(context, true),
                          icon: const Icon(Icons.gesture),
                          label: const Text('Guide me through it'))
                    else
                      FilledButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Back to lesson')),
                    const SizedBox(height: 10),
                    const Text(
                        'Reviewed on this device. Suggestions can be wrong.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: studioInk)),
                  ]))));
}
