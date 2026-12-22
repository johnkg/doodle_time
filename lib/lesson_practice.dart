import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'guides.dart';
import 'studio_style.dart';

typedef PracticeStroke = List<Offset>;

/// Path samples and strokes share the guide's 100 × 100 coordinate system.
/// Only compare the new marks, so earlier stages don't affect this hint.
class PracticeCheck {
  PracticeCheck(GuideStep step) {
    for (final shape in step.shapes) {
      if (shape.kind == GuideKind.shine) continue;
      for (final curve in shape.path.computeMetrics()) {
        final count = math.max(1, (curve.length / 3).ceil());
        for (int i = 0; i <= count; i++) {
          final point = curve.getTangentForOffset(curve.length * i / count);
          if (point != null) samples.add(point.position);
        }
      }
    }
  }

  final samples = <Offset>[];
  final missed = <Offset>[];

  static double distanceSquared(Offset p, Offset a, Offset b) {
    final line = b - a;
    if (line.distanceSquared == 0) return (p - a).distanceSquared;
    final diff = p - a;
    final t = ((line.dx * diff.dx + line.dy * diff.dy) / line.distanceSquared)
        .clamp(0.0, 1.0);
    return (diff - line * t).distanceSquared;
  }

  String evaluate(List<PracticeStroke> strokes) {
    missed.clear();
    if (strokes.isEmpty) return 'Try following the pale lines first.';
    for (final point in samples) {
      final covered = strokes.any((stroke) {
        if ((point - stroke.first).distanceSquared <= 16) return true;
        for (var i = 1; i < stroke.length; i++) {
          if (distanceSquared(point, stroke[i - 1], stroke[i]) <= 16) {
            return true;
          }
        }
        return false;
      });
      if (!covered) missed.add(point);
    }
    if (missed.length > samples.length * .2) {
      final focus = missed.reduce((a, b) => a + b) / missed.length.toDouble();
      final area = focus.dy < 35
          ? 'near the top'
          : focus.dy > 65
              ? 'near the bottom'
              : focus.dx < 35
                  ? 'on the left'
                  : focus.dx > 65
                      ? 'on the right'
                      : 'in the middle';
      return 'Look $area. Follow the orange dots to add the missing lines.';
    }
    final marks = strokes.expand((s) => s);
    final outside = marks
        .where(
            (p) => !samples.any((target) => (p - target).distanceSquared < 49))
        .length;
    if (outside > marks.length * .35) {
      return 'You found the shape. Try shorter strokes closer to the guide.';
    }
    return 'You followed the main lines. Ready to move on?';
  }
}

class PracticePainter extends CustomPainter {
  PracticePainter(
      this.guide, this.stage, this.strokes, this.showGuide, this.check);
  final DrawingGuide guide;
  final int stage;
  final List<List<PracticeStroke>> strokes;
  final bool showGuide;
  final PracticeCheck? check;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i <= stage; i++) {
      final current = i == stage;
      if (showGuide || (!current && strokes[i].isEmpty)) {
        for (final shape in guide.steps[i].shapes) {
          if (stage == guide.steps.length - 1 &&
              shape.kind == GuideKind.guide) {
            continue;
          }
          pen
            ..color =
                current ? const Color(0xffacd9cf) : const Color(0xffaab6bf)
            ..strokeWidth = current ? 1.4 : .65;
          canvas.drawPath(shape.path, pen);
        }
      }
      if (stage == guide.steps.length - 1 &&
          guide.steps[i].shapes.every((s) => s.kind == GuideKind.guide)) {
        continue;
      }
      pen
        ..color = current ? studioInk : const Color(0xff647988)
        ..strokeWidth = 1;
      for (final stroke in strokes[i]) {
        if (stroke.length == 1) {
          canvas.drawCircle(stroke.first, .55, Paint()..color = pen.color);
        } else {
          canvas.drawPath(Path()..addPolygon(stroke, false), pen);
        }
      }
    }
    final hint = Paint()..color = const Color(0xffe96827);
    for (final point in check?.missed ?? const <Offset>[]) {
      canvas.drawCircle(point, .85, hint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PracticePainter oldDelegate) => true;
}
