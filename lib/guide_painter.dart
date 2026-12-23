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
    Offset? cursor;
    for (final kind in _layers) {
      if (kind == GuideKind.guide && finished) continue;
      for (int i = 0; i <= last; i++) {
        // The finished picture is all pencil, like the last panel of a
        // drawing book page.
        final paint =
            _paint(kind, i == last && (!finished || (pencil && progress < 1)));
        final shapes = guide.steps[i].shapes;
        for (final (index, shape) in shapes.indexed) {
          if (shape.kind != kind) continue;
          final fraction = i == last ? progress * shapes.length - index : 1.0;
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
              for (final (j, metric) in metrics.indexed) {
                final t = (fraction * metrics.length - j).clamp(0.0, 1.0);
                if (t == 0) break;
                canvas.drawPath(
                  metric.extractPath(0, metric.length * t),
                  paint,
                );
                if (t < 1) {
                  final tip = metric.getTangentForOffset(metric.length * t);
                  if (tip != null) {
                    cursor = tip.position;
                    canvas.drawCircle(
                      tip.position,
                      1.55,
                      Paint()..color = _current,
                    );
                  }
                }
              }
            }
          }
        }
      }
    }
    if (pencil && cursor != null && progress < 1) {
      canvas.save();
      canvas.translate(cursor.dx, cursor.dy);
      canvas.rotate(cursor.dx > 79 ? -.67 : .67);
      if (cursor.dy < 18) canvas.rotate(math.pi);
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
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GuidePreviewPainter old) =>
      old.pencil != pencil ||
      old.guide != guide ||
      old.step != step ||
      old.progress != progress;
}
