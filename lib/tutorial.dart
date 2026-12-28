import 'package:flutter/material.dart';

import 'lesson_practice.dart';
import 'studio_style.dart';

/// Split the demonstration in pencil order, including long continuous curves.
/// A learner can draw several sections in one stroke or lift midway.
class Tutorial {
  Tutorial(this.target) {
    final n = target.samples.length;
    count = (n / 13).ceil().clamp(1, 6);
    update([]);
  }

  final PracticeCheck target;
  late final int count;
  int part = 0;
  List<Offset> remaining = [];
  bool get done => part == count;

  void update(List<PracticeStroke> marks) {
    final points = target.samples;
    final limit = target.tolerance * target.tolerance;
    bool reached(Offset p) {
      for (final line in marks) {
        if (line.isEmpty) continue;
        if ((line.first - p).distanceSquared <= limit) return true;
        for (int i = 1; i < line.length; i++) {
          if (PracticeCheck.distanceSquared(p, line[i - 1], line[i]) <= limit) {
            return true;
          }
        }
      }
      return false;
    }

    remaining = [];
    for (part = 0; part < count; part++) {
      final start = part * points.length ~/ count;
      final end = (part + 1) * points.length ~/ count;
      final gap = points.sublist(start, end).where((p) => !reached(p)).toList();
      if (gap.length > (end - start) * .15) {
        remaining = gap;
        break;
      }
    }
  }

  String get instruction {
    if (done) return 'You covered every section! Tap Check lines to review.';
    final p = remaining.first;
    final region = p.dy < 33
        ? 'top'
        : p.dy > 67
            ? 'bottom'
            : 'middle';
    final side = p.dx < 33
        ? ' left'
        : p.dx > 67
            ? ' right'
            : '';
    return 'Part ${part + 1} of $count · Start at the ring in the $region$side. Follow the teal dots, then lift your pencil.';
  }
}

class TutorialPainter extends CustomPainter {
  TutorialPainter(this.tutorial);
  final Tutorial tutorial;
  @override
  void paint(Canvas canvas, Size size) {
    final points = tutorial.remaining;
    if (points.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / 100);
    final pen = Paint()..color = studioAccent;
    for (final p in points) {
      canvas.drawCircle(p, .88, pen);
    }
    final start = points.first;
    canvas.drawCircle(start, 2.3, Paint()..color = Colors.white);
    canvas.drawCircle(
        start,
        2.3,
        pen
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7);
    canvas.drawCircle(start, .95, pen..style = PaintingStyle.fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(TutorialPainter old) => true;
}
