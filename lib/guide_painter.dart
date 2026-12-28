import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'guides.dart';

/// Reference picture for a lesson step, drawn like a pencil sketch: light
/// helper lines, dark outlines, thin strokes for fur and shadow. The new part
/// of this step is bright orange so a child sees exactly what to add. The
/// last step shows the finished sketch: helper lines rubbed out, all pencil.
class GuidePreviewPainter extends CustomPainter {
  GuidePreviewPainter(this.guide, this.step,
      {this.progress = 1, this.pencil = false});

  final double progress;
  final bool pencil;

  final DrawingGuide guide;
  final int step;

  static const Color _pencil = Color(0xFF293344);
  static const Color _helper = Color(0xFFAFC3D3);
  static const Color _current = Color(0xFFEE581E);

  // Back to front: helper lines under everything, shines on top of dots.
  static const _layers = [
    GuideKind.guide,
    GuideKind.shade,
    GuideKind.line,
    GuideKind.dot,
    GuideKind.shine,
  ];

  Paint _paint(GuideKind kind, bool isCurrent) {
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (kind) {
      case GuideKind.guide:
        return p
          ..style = PaintingStyle.stroke
          ..strokeWidth = isCurrent ? 1.3 : 0.8
          ..color = isCurrent ? _current.withValues(alpha: 0.75) : _helper;
      case GuideKind.shade:
        return p
          ..style = PaintingStyle.stroke
          ..strokeWidth = isCurrent ? 0.7 : 0.55
          ..color = (isCurrent ? _current : _pencil).withValues(alpha: 0.75);
      case GuideKind.line:
        return p
          ..style = PaintingStyle.stroke
          ..strokeWidth = isCurrent ? 2.2 : 1.2
          ..color = isCurrent ? _current : _pencil;
      case GuideKind.dot:
        return p
          ..style = PaintingStyle.fill
          ..color = isCurrent ? _current : _pencil;
      case GuideKind.shine:
        return p
          ..style = PaintingStyle.fill
          ..color = Colors.white;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    final last = math.min(step, guide.steps.length - 1);
    final finished = last == guide.steps.length - 1;
    if (pencil && !finished) {
      canvas.drawPath(
          guide.outline,
          Paint()
            ..color = const Color(0xffe5ebee)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .32);
    }
    Offset? cursor;
    double tilt = 0;
    for (final kind in _layers) {
      if (kind == GuideKind.guide && finished) continue;
      for (int i = 0; i <= last; i++) {
        // The finished picture is all pencil, like the last panel of a
        // drawing book page.
        final basePaint =
            _paint(kind, i == last && (!finished || (pencil && progress < 1)));
        final shapes = guide.steps[i].shapes;
        for (final (index, shape) in shapes.indexed) {
          if (shape.kind != kind) continue;
          final paint = basePaint;
          if (shape.width case final width?) {
            final active = i == last && (!finished || (pencil && progress < 1));
            paint.strokeWidth = active ? width + .42 : width;
            paint.color = active ? _current : _pencil;
          }
          double fraction = 1;
          if (i == last && progress < 1) {
            final times = guide.steps[i].times;
            final duration = times[index + 1] - times[index];
            fraction =
                (progress * times.last - times[index]) / (duration - 1.5);
            if (fraction > 0 && fraction < 1) {
              // Ease the tip on and off the paper, with a small lift between marks.
              fraction =
                  .72 * fraction + .28 * Curves.easeInOut.transform(fraction);
            }
          }
          if (fraction >= 1) {
            canvas.drawPath(shape.path, paint);
          } else if (fraction > 0) {
            if (shape.fill) {
              canvas.drawPath(
                shape.path,
                _paint(kind, true)
                  ..color = paint.color.withValues(alpha: fraction),
              );
            } else {
              final metrics = shape.path.computeMetrics().toList();
              final length = metrics.fold<double>(0, (n, m) => n + m.length);
              var remaining = fraction * length;
              for (final metric in metrics) {
                final t = (remaining / metric.length).clamp(0.0, 1.0);
                remaining -= metric.length;
                if (t == 0) break;
                canvas.drawPath(
                  metric.extractPath(0, metric.length * t),
                  paint,
                );
                if (t < 1) {
                  final tip = metric.getTangentForOffset(metric.length * t);
                  if (tip != null) {
                    cursor = tip.position;
                    tilt = tip.vector.dx * .08;
                    // Leave a short dark graphite point at the leading edge.
                    canvas.drawCircle(tip.position, paint.strokeWidth * .48,
                        Paint()..color = _pencil);
                  }
                }
              }
            }
          }
        }
      }
    }
    if (pencil && cursor != null && progress < 1) {
      paintPencil(canvas, cursor, tilt);
    }
    canvas.restore();
  }

  static void paintPencil(Canvas canvas, Offset cursor, double tilt) {
    canvas.save();
    canvas.translate(cursor.dx, cursor.dy);
    canvas.scale(cursor.dx > 79 ? -1 : 1, cursor.dy < 18 ? -1 : 1);
    canvas.rotate(.58 + tilt);
    final brush = Paint();
    final wood = Path()
      ..moveTo(0, 0)
      ..lineTo(-1.6, -5)
      ..lineTo(1.6, -5)
      ..close();
    canvas.drawPath(wood, brush..color = const Color(0xffe7bd91));
    canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(-.65, -2)
          ..lineTo(.65, -2)
          ..close(),
        brush..color = _pencil);
    canvas.drawRect(const Rect.fromLTRB(-1.6, -20, 1.6, -5),
        brush..color = const Color(0xff007869));
    canvas.drawRect(const Rect.fromLTRB(-1.25, -20, -.45, -5),
        brush..color = const Color(0xff46b7a8));
    canvas.drawRect(const Rect.fromLTRB(-1.6, -21.6, 1.6, -20),
        brush..color = const Color(0xffd5b26d));
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(-1.6, -24, 1.6, -21.6),
            const Radius.circular(.6)),
        brush..color = const Color(0xffde8768));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GuidePreviewPainter old) =>
      old.pencil != pencil ||
      old.guide != guide ||
      old.step != step ||
      old.progress != progress;
}
