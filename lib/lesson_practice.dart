import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'guides.dart';
import 'studio_style.dart';

enum Issue { none, position, proportion, incomplete, accuracy }

/// Compare only the moving tip to the current step. A full coverage check
/// would incorrectly flag all the lines the learner has yet to reach.
class TipCue {
  const TipCue(this.tip, this.nearest, this.distance, this.tolerance);
  final Offset tip, nearest;
  final double distance, tolerance;
  bool get close => distance <= tolerance;
  String get message {
    if (close) return 'On track. Keep that line steady.';
    final d = nearest - tip;
    final way = d.dx.abs() > d.dy.abs()
        ? (d.dx > 0 ? 'right' : 'left')
        : (d.dy > 0 ? 'down' : 'up');
    return 'Move $way toward the orange ring.';
  }

  void paint(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65
      ..color = close ? studioAccent : const Color(0xffdd5d1e);
    if (!close) canvas.drawLine(tip, nearest, paint);
    canvas.drawCircle(close ? tip : nearest, 1.55, paint);
  }
}

typedef PracticeStroke = List<Offset>;

/// Path samples and strokes share the guide's 100 × 100 coordinate system.
/// Only compare the new marks, so earlier stages don't affect this hint.
class PracticeCheck {
  PracticeCheck(GuideStep step) : target = step.bounds {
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

  final Rect target;
  late final double tolerance = (target.longestSide * .055).clamp(1.8, 4);
  Issue issue = Issue.none;
  TipCue? cue(Offset tip) {
    if (samples.isEmpty) return null;
    Offset nearest = samples.first;
    double best = double.infinity;
    for (final sample in samples) {
      final d = (sample - tip).distanceSquared;
      if (d < best) {
        nearest = sample;
        best = d;
      }
    }
    return TipCue(
        tip, nearest, math.sqrt(best), math.sqrt(tolerance * tolerance + 2.25));
  }

  int coverage = 0;
  int accuracy = 0;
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

  // Sample by distance so a quick straight stroke counts as much as a slow
  // stroke with many pointer events. Include both endpoints of every mark.
  Iterable<Offset> resample(PracticeStroke stroke) sync* {
    yield stroke.first;
    for (var i = 1; i < stroke.length; i++) {
      final a = stroke[i - 1], b = stroke[i];
      final n = math.max(1, ((b - a).distance / 1.5).ceil());
      for (var j = 1; j <= n; j++) {
        yield Offset.lerp(a, b, j / n)!;
      }
    }
  }

  String evaluate(List<PracticeStroke> strokes) {
    issue = Issue.none;
    missed.clear();
    coverage = accuracy = 0;
    final lines = strokes.where((s) => s.isNotEmpty).toList();
    if (lines.isEmpty || samples.isEmpty) {
      issue = Issue.incomplete;
      return 'Try following the pale lines first.';
    }
    final limit = tolerance * tolerance;
    for (final point in samples) {
      final covered = lines.any((stroke) {
        if ((point - stroke.first).distanceSquared <= limit) return true;
        for (var i = 1; i < stroke.length; i++) {
          if (distanceSquared(point, stroke[i - 1], stroke[i]) <= limit) {
            return true;
          }
        }
        return false;
      });
      if (!covered) missed.add(point);
    }
    coverage = (100 * (1 - missed.length / samples.length)).round();
    final marks = lines.expand(resample).toList();
    final inside = marks
        .where(
            (p) => samples.any((t) => (p - t).distanceSquared <= limit + 2.25))
        .length;
    accuracy = (100 * inside / marks.length).round();
    final drawn = (Path()..addPolygon(marks, false)).getBounds();
    final delta = target.center - drawn.center;
    final w = drawn.width / math.max(target.width, 1);
    final h = drawn.height / math.max(target.height, 1);
    if (target.shortestSide > 8 && w > .3 && h > .3) {
      if (w > .76 &&
          h > .76 &&
          w < 1.24 &&
          h < 1.24 &&
          delta.distance > tolerance * 1.6 &&
          accuracy < 75) {
        final direction = delta.dx.abs() > delta.dy.abs()
            ? (delta.dx > 0 ? 'right' : 'left')
            : (delta.dy > 0 ? 'down' : 'up');
        issue = Issue.position;
        return 'The size looks close. Move the shape a little $direction.';
      }
      if (w > 1.27 && h > 1.27) {
        issue = Issue.proportion;
        return 'Try a smaller shape. Bring all four edges inward.';
      }
      if (w < .73 && h < .73) {
        issue = Issue.proportion;
        return 'Make the shape larger. Reach toward the orange dots.';
      }
      if (w / h > 1.35) {
        issue = Issue.proportion;
        return w > 1.22
            ? 'Narrow the shape. Bring the sides closer together.'
            : 'Stretch the shape a little taller.';
      }
      if (h / w > 1.35) {
        issue = Issue.proportion;
        return h > 1.22
            ? 'Shorten the shape from top to bottom.'
            : 'Widen the shape a little on both sides.';
      }
    }
    if (coverage < 80) {
      // Point to a real gap even when two opposite edges are missing.
      final gap = missed[missed.length ~/ 2];
      final area = gap.dy < 35
          ? 'near the top'
          : gap.dy > 65
              ? 'near the bottom'
              : gap.dx < 35
                  ? 'on the left'
                  : gap.dx > 65
                      ? 'on the right'
                      : 'in the middle';
      issue = Issue.incomplete;
      return 'Look $area. Follow the orange dots to add the missing lines.';
    }
    if (accuracy < 75) {
      issue = Issue.accuracy;
      return 'You found the outline. Use shorter strokes to stay closer to its curves.';
    }
    return 'You followed the main lines. Ready to move on?';
  }
}

class PracticePainter extends CustomPainter {
  PracticePainter(
      this.guide, this.stage, this.strokes, this.showGuide, this.check,
      {this.cue, this.artistOnly = false});
  final bool artistOnly;
  final TipCue? cue;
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
      if (showGuide || (!artistOnly && !current && strokes[i].isEmpty)) {
        for (final shape in guide.steps[i].shapes) {
          if (stage == guide.steps.length - 1 &&
              shape.kind == GuideKind.guide) {
            continue;
          }
          pen
            ..color =
                current ? const Color(0xffacd9cf) : const Color(0xffaab6bf)
            ..strokeWidth =
                current ? (shape.width ?? .9) + .34 : shape.width ?? .65;
          canvas.drawPath(shape.path, pen);
        }
      }
      if (stage == guide.steps.length - 1 &&
          guide.steps[i].shapes.every((s) => s.kind == GuideKind.guide)) {
        continue;
      }
      pen
        ..color = current ? studioInk : const Color(0xff647988)
        ..strokeWidth = .68;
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
      canvas.drawCircle(point, .56, hint);
    }
    cue?.paint(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PracticePainter oldDelegate) => true;
}

/// Draw above the tracing layer, outside the exported artwork.
class TraceCuePainter extends CustomPainter {
  TraceCuePainter(this.step, this.point);
  final GuideStep step;
  final Offset point;
  static final _checks = Expando<PracticeCheck>();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 100;
    if (scale <= 0) return;
    final origin =
        Offset((size.width - 100 * scale) / 2, (size.height - 100 * scale) / 2);
    final tip =
        (Offset(point.dx * size.width, point.dy * size.height) - origin) /
            scale;
    final cue = (_checks[step] ??= PracticeCheck(step)).cue(tip);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    cue?.paint(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(TraceCuePainter old) =>
      old.point != point || old.step != step;
}
