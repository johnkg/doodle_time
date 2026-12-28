import 'dart:math' as math;
import 'dart:ui';
import 'stroke_centers.dart';

enum PatternType { aligned, shifted, smaller, larger, unfinished, uneven }

typedef Vector = List<double>;

double squaredError(Vector a, Vector b) {
  double total = 0;
  for (int i = 0; i < a.length; i++) {
    final d = a[i] - b[i];
    total += d * d;
  }
  return total;
}

Rect boundsOf(List<Offset> points) =>
    (Path()..addPolygon(points, false)).getBounds();

/// Symmetric point-cloud distances before and after aligning centers.
/// Cap each cloud so inference cost stays bounded on detailed illustrations.
Vector features(List<Offset> target, List<Offset> drawn) {
  final a = boundsOf(target), b = boundsOf(drawn);
  final scale = math.max(a.longestSide, 12.0);
  final shift = a.center - b.center;
  List<Offset> reduce(List<Offset> points) {
    if (points.length <= 48) return points;
    return [
      for (int i = 0; i < 48; i++)
        points[(i * (points.length - 1) / 47).round()]
    ];
  }

  final x = reduce(target), y = reduce(drawn);
  double distance(List<Offset> p, List<Offset> q) {
    double sum = 0;
    for (final u in p) {
      double best = double.infinity;
      for (final v in q) {
        best = math.min(best, (u - v).distanceSquared);
      }
      sum += math.sqrt(best);
    }
    return sum / p.length;
  }

  final moved = y.map((p) => p + shift).toList();
  final forward = distance(x, y), reverse = distance(y, x);
  return [
    b.width - a.width,
    b.height - a.height,
    b.longestSide - a.longestSide,
    shift.distance,
    forward * 2,
    reverse * 2,
    (forward - reverse) * 2,
    distance(x, moved) * 2,
    distance(moved, x) * 2
  ].map((v) => (v / scale).clamp(-1.0, 1.0)).toList();
}

/// Nearest class prototypes learned from perturbed lesson strokes.
/// Abstain when a sample is distant from training data or ambiguous.
PatternType? classify(Vector input,
    {List<List<Vector>> model = strokeCenters}) {
  final scores = <PatternType, double>{};
  for (final type in PatternType.values) {
    scores[type] =
        model[type.index].map((c) => squaredError(input, c)).reduce(math.min);
  }
  final order = scores.keys.toList()
    ..sort((a, b) => scores[a]!.compareTo(scores[b]!));
  final first = scores[order.first]!;
  return first > .25 || first >= .86 * scores[order[1]]! ? null : order.first;
}
