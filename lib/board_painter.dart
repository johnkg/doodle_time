import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'drawing_controller.dart';
import 'emoji_font.dart';
import 'models.dart';
import 'pages.dart';

/// Paints, bottom to top: white paper, color fills, strokes + stamps
/// (in their own layer so the eraser only removes strokes), page outlines.
class BoardPainter extends CustomPainter {
  BoardPainter(this.c, {this.sheet, this.playback}) : super(repaint: c);

  final DrawingController c;
  final ui.Image? sheet;
  final double? playback;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = Colors.white);

    final position = (playback ?? 1) * c.ops.length;
    final limit = position.floor();
    final ops = c.ops.take(limit);
    StrokeOp? partial;
    if (limit < c.ops.length && position > limit && c.ops[limit] is StrokeOp) {
      final stroke = c.ops[limit] as StrokeOp;
      partial = StrokeOp.fromJson(stroke.toJson());
      partial.points.length =
          ((position - limit) * stroke.points.length).ceil();
    }
    final page = c.page;
    List<Path> paths = const [];
    if (page != null) {
      final m = pageMatrix(size);
      if (page.tile == null) {
        paths = [for (final r in page.regions) r.path.transform(m.storage)];
      }
      final fills = <int, Color>{};
      for (final op in ops) {
        if (op is FillOp) fills[op.region] = op.color;
      }
      if (page.tile != null) {
        canvas.save();
        canvas.transform(m.storage);
        for (final fill in fills.entries) {
          if (fill.key >= 0 && fill.key < page.regions.length) {
            canvas.drawPath(
                page.regions[fill.key].path, Paint()..color = fill.value);
          }
        }
        canvas.restore();
      }
      for (int i = 0; i < paths.length; i++) {
        canvas.drawPath(
          paths[i],
          Paint()
            ..style = PaintingStyle.fill
            ..color = fills[i] ?? Colors.white,
        );
      }
    }

    canvas.saveLayer(rect, Paint());
    final marks = <DrawOp>[
      ...ops,
      if (partial != null) partial,
      if (playback == null && c.live != null) c.live!
    ];
    // A blending stump samples the existing pencil layer. Snapshot only
    // when a blend exists. Keep fills and printed outlines sharp.
    final blend = marks.any((m) => m is StrokeOp && m.medium == 'blend');
    var recorder = ui.PictureRecorder();
    var layer = blend ? Canvas(recorder, rect) : canvas;
    for (final op in marks) {
      if (op is StrokeOp && op.medium == 'blend') {
        final previous = recorder.endRecording();
        recorder = ui.PictureRecorder();
        layer = Canvas(recorder, rect);
        layer.drawPicture(previous);
        final radius = op.width * _scale(op, size) / 2;
        final mask = Path();
        Offset? last;
        for (final point in op.points) {
          final p = Offset(point.dx * size.width, point.dy * size.height);
          final start = last ?? p;
          final count = math.max(1, ((p - start).distance / radius).ceil());
          for (int i = 1; i <= count; i++) {
            mask.addOval(Rect.fromCircle(
                center: Offset.lerp(start, p, i / count)!, radius: radius));
          }
          last = p;
        }
        layer.save();
        layer.clipPath(mask);
        layer.drawPaint(Paint()..blendMode = BlendMode.clear);
        layer.saveLayer(
            rect,
            Paint()
              ..imageFilter = ui.ImageFilter.blur(
                  sigmaX: radius * .32, sigmaY: radius * .32));
        layer.drawPicture(previous);
        layer.restore();
        layer.restore();
        previous.dispose();
      } else if (op is StrokeOp) {
        _drawStroke(layer, size, op);
        // Reflect the same operation for live ink, history, replay and export.
        if (op.mirrored) {
          layer.save();
          layer.translate(size.width, 0);
          layer.scale(-1, 1);
          _drawStroke(layer, size, op);
          layer.restore();
        }
      } else if (op is StampOp) {
        _drawStamp(layer, size, op);
      }
    }
    if (blend) {
      final picture = recorder.endRecording();
      canvas.drawPicture(picture);
      picture.dispose();
    }
    canvas.restore();

    if (page?.tile != null) {
      if (sheet != null) {
        final tile = page!.tile!;
        final scale = size.shortestSide / tile.side;
        final offset =
            rect.center - Offset(size.shortestSide, size.shortestSide) / 2;
        canvas.drawImageRect(
            sheet!,
            tile.source,
            Rect.fromPoints(tile.placement.topLeft * scale,
                    tile.placement.bottomRight * scale)
                .shift(offset),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..blendMode = BlendMode.multiply);
      }
      return;
    }
    if (page != null) {
      final outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF212121);
      final detail = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF424242);
      final m = pageMatrix(size);
      final covers = _coversFor(page, size, paths);
      for (int i = 0; i < paths.length; i++) {
        canvas.save();
        final cover = covers[i];
        if (cover != null) {
          // Hide the part of this outline that later regions sit on top of.
          // Even-odd rect + cover = everything except the cover.
          canvas.clipPath(Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect)
            ..addPath(cover, Offset.zero));
        }
        canvas.drawPath(paths[i], outline);
        final details = page.regions[i].details;
        if (details.isNotEmpty) {
          // Also clipped to the region, so detail lines can overshoot its edge.
          canvas.clipPath(paths[i]);
          for (final d in details) {
            canvas.drawPath(d.transform(m.storage), detail);
          }
        }
        canvas.restore();
      }
    }
  }

  // Per region: union of all regions drawn after it (null for the top one).
  // Path unions are slow, so keep the last result; it only changes with page or size.
  static ColoringPage? _coverPage;
  static Size? _coverSize;
  static List<Path?> _covers = const [];

  static List<Path?> _coversFor(
      ColoringPage page, Size size, List<Path> paths) {
    if (page == _coverPage && size == _coverSize) return _covers;
    final covers = List<Path?>.filled(paths.length, null);
    Path? above;
    for (int i = paths.length - 1; i >= 0; i--) {
      covers[i] = above;
      above = above == null
          ? paths[i]
          : Path.combine(PathOperation.union, above, paths[i]);
    }
    _coverPage = page;
    _coverSize = size;
    return _covers = covers;
  }

  double _scale(StrokeOp stroke, Size size) =>
      stroke.paperWidth == null ? 1 : size.shortestSide / stroke.paperWidth!;

  void _drawStroke(Canvas canvas, Size size, StrokeOp s) {
    final pts = [
      for (final p in s.points) Offset(p.dx * size.width, p.dy * size.height),
    ];
    final width = s.width * _scale(s, size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = s.color;
    final shade = s.medium == 'shade';
    final lift = s.medium == 'lift';
    final graphite = s.medium == 'pencil';
    if (shade || lift || graphite || s.pressure.any((f) => f != 1)) {
      final grain = math.Random(17);
      for (int i = 0; i < pts.length; i++) {
        final a = pts[math.max(0, i - 1)], b = pts[i];
        final force = i < s.pressure.length ? s.pressure[i] : 1.0;
        final w = width * (.3 + .7 * force);
        paint
          ..strokeWidth = w
          ..color = s.color.withValues(
              alpha: shade
                  ? .10
                  : lift
                      ? .5
                      : graphite
                          ? .27 + .42 * force
                          : 1);
        if (lift || s.erase) paint.blendMode = BlendMode.dstOut;
        if (shade || lift) {
          paint.maskFilter = MaskFilter.blur(BlurStyle.normal, w * .23);
        }
        if (s.rainbow && !lift && !s.erase && !shade) {
          paint.color = _rainbowColor(i);
        }
        if (i == 0) {
          canvas.drawCircle(a, w / 2, paint..style = PaintingStyle.fill);
          paint.style = PaintingStyle.stroke;
        } else {
          canvas.drawLine(a, b, paint);
        }
        if (shade || graphite) {
          final dust = Paint()
            ..color = s.color.withValues(alpha: shade ? .09 : .32);
          final n = ((b - a).distance * w * .7).ceil().clamp(1, 240);
          for (var k = 0; k < n; k++) {
            final delta =
                Offset(grain.nextDouble() - .5, grain.nextDouble() - .5);
            if (delta.distanceSquared < .25) {
              canvas.drawCircle(
                  Offset.lerp(a, b, grain.nextDouble())! + delta * w * 1.3,
                  .38,
                  dust);
            }
          }
        }
      }
      return;
    }
    if (s.erase) {
      paint.blendMode = BlendMode.clear;
    } else {
      paint.color = s.color;
    }

    // A single tap leaves a dot.
    if (pts.length == 1) {
      final dot = Paint()..style = PaintingStyle.fill;
      if (s.erase) {
        dot.blendMode = BlendMode.clear;
      } else {
        dot.color = s.rainbow ? _rainbowColor(0) : s.color;
      }
      canvas.drawCircle(pts.first, width / 2, dot);
      return;
    }

    if (s.rainbow && !s.erase) {
      for (int i = 1; i < pts.length; i++) {
        paint.color = _rainbowColor(i);
        canvas.drawLine(pts[i - 1], pts[i], paint);
      }
      return;
    }

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length - 1; i++) {
      final mid = (pts[i] + pts[i + 1]) / 2;
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    canvas.drawPath(path, paint);
  }

  Color _rainbowColor(int i) =>
      HSVColor.fromAHSV(1, (i * 9 % 360).toDouble(), 0.85, 1).toColor();

  void _drawStamp(Canvas canvas, Size size, StampOp s) {
    final tp = TextPainter(
      text: TextSpan(
        text: s.emoji,
        // Not under the app theme, so name the emoji font here too.
        style: TextStyle(
            fontSize: s.size *
                (s.paperWidth == null ? 1 : size.shortestSide / s.paperWidth!),
            fontFamilyFallback: kEmojiFallback),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final center = Offset(s.center.dx * size.width, s.center.dy * size.height);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
