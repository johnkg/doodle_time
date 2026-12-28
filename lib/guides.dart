import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'shapes.dart';
part 'pencil_course.dart';
part 'designs.dart';

/// How a lesson shape is drawn in the reference picture.
enum GuideKind {
  /// A pencil outline: the real drawing.
  line,

  /// A small solid shape (eyes, buttons, nose).
  dot,

  /// A white highlight on top of a dot (the shine in an eye).
  shine,

  /// A light helper line (circle, cross) that is rubbed out in the last step.
  guide,

  /// Thin pencil strokes for fur and shadows.
  shade,
}

/// One shape of a "how to draw" lesson, in a 100 x 100 design space.
class GuideShape {
  GuideShape(this.path, {this.width, bool fill = false, GuideKind? kind})
      : kind = kind ?? (fill ? GuideKind.dot : GuideKind.line);
  final double? width;
  final Path path;
  final GuideKind kind;

  bool get fill => kind == GuideKind.dot || kind == GuideKind.shine;
}

class GuideStep {
  GuideStep(this.text, this.shapes);

  /// Short instruction a young child can follow (with an emoji hint).
  final String text;

  /// Shapes added in this step. Earlier steps stay visible in gray.
  final List<GuideShape> shapes;

  late final Rect bounds = shapes
      .map((s) => s.path.getBounds())
      .reduce((a, b) => a.expandToInclude(b));

  // Give long pencil marks proportionally more time, including a brief
  // lift between strokes. Compute only for the step being demonstrated.
  late final List<double> times = _strokeTimes();
  List<double> _strokeTimes() {
    final result = [0.0];
    for (final shape in shapes) {
      final length =
          shape.path.computeMetrics().fold<double>(0, (n, m) => n + m.length);
      result.add(result.last + length + 3);
    }
    return result;
  }
}

class DrawingGuide {
  DrawingGuide(this.name, this.emoji, List<GuideStep> steps,
      {this.level = 1, this.design})
      : _steps = steps;
  DrawingGuide.picture(this.name, this.emoji, this.level) : design = null;
  final int? design;
  final String name;
  final String emoji;
  List<GuideStep>? _steps;
  List<GuideStep> get steps => _steps ??= _pictureSteps(pictureName(this));

  // Reuse one path for a faint context layer during close-up demonstrations.
  late final Path outline = _outline();
  Path _outline() {
    final path = Path();
    for (final step in steps) {
      for (final shape in step.shapes) {
        if (shape.width != null) path.addPath(shape.path, Offset.zero);
      }
    }
    return path;
  }

  /// 1 = easy, 2 = medium, 3 = harder. Used to group the picker.
  final int level;
}

// Loaded alongside the coloring regions. Decode paths only for opened lessons.
late Map<String, dynamic> pictureLessons;

GuideStep _construction(List group) {
  final tokens = (group[1] as List).cast<String>();
  final oval = tokens.first == 'o' || tokens.first == 'a';
  final xy = tokens.skip(oval ? 1 : 0).map(double.parse).toList();
  final path = Path();
  if (oval) {
    final box = Rect.fromCenter(
        center: Offset(xy[0], xy[1]), width: xy[2] * 2, height: xy[3] * 2);
    if (tokens.first == 'a') {
      path.addArc(box, math.pi, math.pi);
    } else {
      path.addOval(box);
    }
  } else {
    path.addPolygon(
        [for (int j = 0; j < xy.length; j += 2) Offset(xy[j], xy[j + 1])],
        false);
  }
  return GuideStep(
      group[0] as String, [GuideShape(path, kind: GuideKind.guide)]);
}

List<GuideStep> _pictureSteps(String name) {
  final groups = pictureLessons[name] as List;
  final steps = <GuideStep>[];
  Rect? extent;
  for (final group in groups.skip(1)) {
    final shapes = <GuideShape>[];
    for (final stroke in group[1] as List) {
      final width = stroke[0] / 10.0 as double;
      final path = Path()..moveTo(stroke[1] / 10, stroke[2] / 10);
      for (int j = 3; j < stroke.length; j += 2) {
        path.lineTo(stroke[j] / 10, stroke[j + 1] / 10);
      }
      final box = path.getBounds();
      extent = extent?.expandToInclude(box) ?? box;
      shapes.add(GuideShape(path,
          width: width, kind: width <= .4 ? GuideKind.shade : GuideKind.line));
    }
    steps.add(GuideStep(group[0] as String, shapes));
  }
  final box = extent!;
  return [
    GuideStep('Mark the width and height with a light cross.', [
      _helpLine([box.centerLeft, box.centerRight]),
      _helpLine([box.topCenter, box.bottomCenter]),
    ]),
    _construction(groups.first as List),
    ...steps
  ];
}

/// Smooth curve through the points; [close] makes a closed shape.
GuideShape _smooth(List<Offset> pts, {bool close = false}) =>
    GuideShape(smoothPath(pts, close: close));
GuideShape _dot(double cx, double cy, double r) =>
    GuideShape(circlePath(cx, cy, r), fill: true);

Offset _on(double cx, double cy, double rx, double ry, double angle) =>
    Offset(cx + rx * math.cos(angle), cy + ry * math.sin(angle));
GuideShape _helpOval(double cx, double cy, double rx, double ry,
        {double angle = 0}) =>
    GuideShape(ellipsePath(cx, cy, rx, ry, angle: angle),
        kind: GuideKind.guide);

/// Helper line or curve through [pts].
GuideShape _helpLine(List<Offset> pts) =>
    GuideShape(smoothPath(pts), kind: GuideKind.guide);

GuideShape _shine(double cx, double cy, double r) =>
    GuideShape(circlePath(cx, cy, r), kind: GuideKind.shine);

GuideShape _fine(List<Offset> pts) =>
    GuideShape(smoothPath(pts), kind: GuideKind.shade);
GuideShape _hatch(Path area,
    {double angle = 1.0, double gap = 1.3, int seed = 1, bool cross = false}) {
  final out = _hatchPath(area, angle, gap, seed);
  if (cross) {
    out.addPath(
        _hatchPath(area, angle + 0.9, gap * 1.3, seed + 7), Offset.zero);
  }
  return GuideShape(out, kind: GuideKind.shade);
}

Path _hatchPath(Path area, double angle, double gap, int seed) {
  final b = area.getBounds();
  final c = b.center;
  final d = Offset(math.cos(angle), math.sin(angle));
  final n = Offset(-d.dy, d.dx);
  final reach = (b.width + b.height) / 2 + 1;
  final rnd = math.Random(seed);
  final out = Path();
  const dt = 0.3;
  for (double k = -reach; k <= reach; k += gap) {
    Offset? start, prev;
    for (double t = -reach; t <= reach + dt; t += dt) {
      final p = c + n * k + d * t;
      final inside = t <= reach && area.contains(p);
      if (inside) {
        start ??= p;
        prev = p;
      } else if (start != null) {
        final a = start + d * (0.2 + rnd.nextDouble() * 0.7);
        final e = prev! - d * (0.2 + rnd.nextDouble() * 0.7);
        if ((e - a).distance > 0.5 &&
            (e - start).distance > (a - start).distance) {
          out
            ..moveTo(a.dx, a.dy)
            ..lineTo(e.dx, e.dy);
        }
        start = null;
      }
    }
  }
  return out;
}

final _wildlife = [
  DrawingGuide.picture('Tiger cub', '✏️', 3),
  DrawingGuide.picture('Squirrel', '✏️', 2),
  DrawingGuide.picture('Stag', '✏️', 3),
  DrawingGuide.picture('Flamingo', '✏️', 2),
  DrawingGuide.picture('Toucan', '✏️', 2),
  DrawingGuide.picture('Bear', '✏️', 2),
  DrawingGuide.picture('Koala', '✏️', 2),
  DrawingGuide.picture('Dragonfly', '✏️', 2),
  DrawingGuide.picture('Kingfisher', '✏️', 3),
];
final _botanical = [
  DrawingGuide.picture('Daffodil', '✏️', 2),
  DrawingGuide.picture('Water lily', '✏️', 2),
  DrawingGuide.picture('Orchid', '✏️', 2),
  DrawingGuide.picture('Magnolia', '✏️', 3),
  DrawingGuide.picture('Poppy', '✏️', 2),
  DrawingGuide.picture('Cactus pot', '✏️', 1),
  DrawingGuide.picture('Cherries', '✏️', 1),
  DrawingGuide.picture('Lemon', '✏️', 1),
  DrawingGuide.picture('Pine cone', '✏️', 2),
];
final _landscapes = [
  DrawingGuide.picture('Beach parasol', '✏️', 2),
  DrawingGuide.picture('Forest cabin', '✏️', 3),
  DrawingGuide.picture('City skyline', '✏️', 3),
  DrawingGuide.picture('Stone bridge', '✏️', 3),
  DrawingGuide.picture('Windmill', '✏️', 3),
  DrawingGuide.picture('Cliff falls', '✏️', 3),
  DrawingGuide.picture('Palm island', '✏️', 2),
  DrawingGuide.picture('Snow village', '✏️', 3),
  DrawingGuide.picture('Fuji garden', '✏️', 3),
];
final _portraits = [
  DrawingGuide.picture('Side braid', '✏️', 3),
  DrawingGuide.picture('Spectacles', '✏️', 3),
  DrawingGuide.picture('High bun', '✏️', 3),
  DrawingGuide.picture('Curls', '✏️', 3),
  DrawingGuide.picture('Sun hat', '✏️', 3),
  DrawingGuide.picture('Ball cap', '✏️', 3),
  DrawingGuide.picture('Short bob', '✏️', 3),
  DrawingGuide.picture('Profile', '✏️', 3),
  DrawingGuide.picture('Wavy hair', '✏️', 3),
];
final _objects = [
  DrawingGuide.picture('Camera', '✏️', 2),
  DrawingGuide.picture('Teapot', '✏️', 2),
  DrawingGuide.picture('Guitar', '✏️', 2),
  DrawingGuide.picture('Tall ship', '✏️', 3),
  DrawingGuide.picture('Biplane', '✏️', 2),
  DrawingGuide.picture('Bicycle', '✏️', 3),
  DrawingGuide.picture('Violin', '✏️', 3),
  DrawingGuide.picture('Hiking boot', '✏️', 2),
  DrawingGuide.picture('Lantern', '✏️', 2),
];

final sceneryCourse = [
  DrawingGuide.picture('Ocean sunset', '☀️', 1),
  DrawingGuide.picture('Peaks', '✏️', 2),
  DrawingGuide.picture('Evening sail', '⛵', 2),
  DrawingGuide.picture('Desert sunset', '☀️', 2),
  DrawingGuide.picture('Country road', '🌳', 2),
  DrawingGuide.picture('Moonlit lake', '🌳', 2),
  DrawingGuide.picture('Lighthouse', '🏠', 3),
  DrawingGuide.picture('Palm beach', '🌳', 3),
  DrawingGuide.picture('Waterfall', '🌳', 3),
  ..._landscapes,
];

/// Preserve the daily drawing order and saved progress across lesson updates.
final List<DrawingGuide> drawingGuides = [
  DrawingGuide.picture('Sun', '☀️', 1),
  DrawingGuide.picture('Apple', '🍎', 1),
  DrawingGuide.picture('Moon', '🌙', 1),
  DrawingGuide.picture('House', '🏠', 1),
  DrawingGuide.picture('Tree', '🌳', 1),
  DrawingGuide.picture('Mushroom', '🍄', 1),
  DrawingGuide.picture('Robot', '🤖', 1),
  DrawingGuide.picture('Sailboat', '⛵', 1),
  DrawingGuide.picture('Fish', '🐟', 2),
  DrawingGuide.picture('Flower', '🌻', 2),
  DrawingGuide.picture('Ice cream', '🍦', 2),
  DrawingGuide.picture('Car', '🚗', 2),
  DrawingGuide.picture('Train', '🚂', 2),
  DrawingGuide.picture('Rocket', '🚀', 2),
  DrawingGuide.picture('Octopus', '🐙', 2),
  DrawingGuide.picture('Butterfly', '🦋', 3),
  DrawingGuide.picture('Bird', '🐦', 3),
  DrawingGuide.picture('Turtle', '🐢', 3),
  DrawingGuide.picture('Cat', '🐱', 3),
  DrawingGuide.picture('Bunny', '🐰', 3),
  DrawingGuide.picture('Dog', '🐶', 3),
  DrawingGuide.picture('Lion', '🦁', 3),
  DrawingGuide.picture('Penguin', '🐧', 3),
  DrawingGuide.picture('Giraffe', '🦒', 3),
  DrawingGuide.picture('Snowman', '⛄', 3),
  ...pencilCourse,
  DrawingGuide.picture('Maple leaf', '🌳', 3),
  DrawingGuide.picture('Kite', '✏️', 3),
  DrawingGuide.picture('Whale', '🐟', 3),
  ...sceneryCourse.take(9),
  DrawingGuide.picture('Rainbow', '🌈', 1),
  DrawingGuide.picture('Strawberry', '🍎', 1),
  DrawingGuide.picture('Tulip', '🌸', 1),
  DrawingGuide.picture('Rose', '🌸', 2),
  DrawingGuide.picture('Hibiscus', '🌸', 2),
  DrawingGuide.picture('Pineapple', '🍎', 2),
  DrawingGuide.picture('Balloon', '✏️', 1),
  DrawingGuide.picture('Cake', '⭐', 1),
  DrawingGuide.picture('Castle', '🏠', 2),
  DrawingGuide.picture('Shell', '🌊', 1),
  DrawingGuide.picture('Jellyfish', '🐟', 2),
  DrawingGuide.picture('Seahorse', '🐟', 3),
  DrawingGuide.picture('Crab', '🐟', 3),
  DrawingGuide.picture('Dolphin', '🐟', 2),
  DrawingGuide.picture('Snail', '🌳', 2),
  DrawingGuide.picture('Bee', '🐝', 2),
  DrawingGuide.picture('Dinosaur', '🐾', 3),
  DrawingGuide.picture('Elephant', '🐾', 3),
  DrawingGuide.picture('Owl', '🐾', 3),
  DrawingGuide.picture('Red panda', '🐾', 3),
  DrawingGuide.picture('Horse', '🐾', 3),
  DrawingGuide.picture('Hummingbird', '🐾', 3),
  DrawingGuide.picture('Eagle', '🐾', 3),
  ..._wildlife,
  ..._botanical,
  ..._landscapes,
  ..._portraits,
  ..._objects,
  ...designGuides,
];

/// A themed chain of lessons. The first lesson is open; finishing one opens
/// the next (see `unlock.dart`).
class LessonTrack {
  LessonTrack(this.name, this.emoji, List<String> lessonNames)
      : guides = [
          for (final n in lessonNames)
            drawingGuides.firstWhere((g) => g.name == n),
        ];
  final String name;
  final String emoji;
  final List<DrawingGuide> guides;
}

/// Every lesson is in exactly one track, easiest first.
final List<LessonTrack> lessonTracks = [
  LessonTrack("Pencil studio", "✏️", pencilCourse.map((g) => g.name).toList()),
  LessonTrack('Nature', '🌳', [
    'Sun',
    'Moon',
    'Tree',
    'Mushroom',
    'Flower',
    'Snowman',
    'Maple leaf',
    'Rainbow',
    'Strawberry',
    'Tulip',
    'Rose',
    'Hibiscus',
    'Pineapple',
    ..._botanical.map((g) => g.name),
  ]),
  LessonTrack('Things', '🏠', [
    'Apple',
    'House',
    'Sailboat',
    'Ice cream',
    'Car',
    'Train',
    'Robot',
    'Rocket',
    'Kite',
    'Balloon',
    'Cake',
    'Castle',
    ..._objects.map((g) => g.name),
  ]),
  LessonTrack('Animals', '🐾', [
    'Fish',
    'Bird',
    'Turtle',
    'Octopus',
    'Butterfly',
    'Penguin',
    'Cat',
    'Bunny',
    'Dog',
    'Giraffe',
    'Lion',
    'Whale',
    'Shell',
    'Jellyfish',
    'Seahorse',
    'Crab',
    'Dolphin',
    'Snail',
    'Bee',
    'Dinosaur',
    'Elephant',
    'Owl',
    'Red panda',
    'Horse',
    'Hummingbird',
    'Eagle',
    ..._wildlife.map((g) => g.name),
  ]),
  LessonTrack('Scenery', '🌳', sceneryCourse.map((g) => g.name).toList()),
  LessonTrack('Portraits', '✏️', _portraits.map((g) => g.name).toList()),
  LessonTrack("Anime", "✏️", designNames.sublist(0, 3)),
  LessonTrack("Characters", "✏️", designNames.sublist(3, 6)),
  LessonTrack("Cute Objects", "✏️", designNames.sublist(6)),
];

String pictureName(DrawingGuide guide) =>
    guide.name == 'Sailboat' ? 'Boat' : guide.name;
final guidesByPicture = {
  for (final guide in drawingGuides) pictureName(guide): guide,
};
