part of 'guides.dart';

/// Each study reuses the previous skill in a more complex subject.
final pencilCourse = [
  _sphereStudy(),
  _pearStudy(),
  _peaksStudy(),
  _eyeStudy(),
  _foxStudy(),
];

const studioSkills = {
  'Sphere': 'Light and shadow',
  'Pear': 'Curved outlines',
  'Peaks': 'Near and far',
  'Eye': 'Highlights and texture',
  'Fox': 'Symmetry and fur',
};

const studioChecks = {
  'Sphere': 'Is the shadow opposite the bright spot?',
  'Pear': 'Can you follow the outline in one smooth sweep?',
  'Peaks': 'Which looks closer, the trees or the peaks?',
  'Eye': 'Did you leave a white sparkle in the pupil?',
  'Fox': 'Are both eyes the same distance from the nose?',
};

Path _unlit(Path shape, Path light) =>
    Path.combine(PathOperation.difference, shape, light);

DrawingGuide _sphereStudy() {
  final ball = circlePath(43, 46, 30);
  return DrawingGuide('Sphere', '✏️', [
    GuideStep('Mark the middle with a light cross.', [
      _helpLine(const [Offset(13, 46), Offset(73, 46)]),
      _helpLine(const [Offset(43, 16), Offset(43, 76)]),
    ]),
    GuideStep('Join the four tips with a circle.', [GuideShape(ball)]),
    GuideStep('Light comes from the left. Mark a bright spot.', [
      _helpOval(30, 32, 6, 4, angle: -0.7),
    ]),
    GuideStep('Shade a wide crescent on the right.', [
      _hatch(_unlit(ball, circlePath(30, 32, 31)), gap: 2),
    ]),
    GuideStep('Cross the lines near the bottom.', [
      _hatch(_unlit(ball, circlePath(30, 32, 40)), angle: 2.1, gap: 1),
    ]),
    GuideStep('Erase the guides. Add a flat shadow.', [
      _hatch(_unlit(ellipsePath(60, 76, 34, 5), ball), angle: 0.05, gap: 0.8),
      _hatch(_unlit(ellipsePath(51, 75, 19, 3), ball), angle: -0.1, gap: 0.6),
    ]),
  ]);
}

DrawingGuide _pearStudy() {
  final fruit = smoothPath(const [
    Offset(50, 23),
    Offset(60, 28),
    Offset(66, 44),
    Offset(77, 65),
    Offset(70, 81),
    Offset(49, 86),
    Offset(29, 81),
    Offset(23, 65),
    Offset(35, 42),
    Offset(40, 28),
  ], close: true);
  return DrawingGuide(
      'Pear',
      '✏️',
      [
        GuideStep(
            'Sketch a wide oval for the base.', [_helpOval(50, 65, 27, 21)]),
        GuideStep(
            'Balance a small circle above it.', [_helpCircle(50, 35, 12)]),
        GuideStep('Wrap one smooth outline around both.', [GuideShape(fruit)]),
        GuideStep('Bend a short stem to the right.', [
          _smooth(const [
            Offset(49, 23),
            Offset(52, 13),
            Offset(59, 7),
            Offset(61, 9),
            Offset(55, 15),
            Offset(52, 23),
          ]),
        ]),
        GuideStep('Join two curves to make a pointed leaf.', [
          _leaf(const Offset(52, 15), const Offset(20, 9), 11),
          ..._veins(const Offset(52, 15), const Offset(20, 9), 11),
        ]),
        GuideStep('Shade the right edge. Leave the left bright.', [
          _hatch(_unlit(fruit, ellipsePath(37, 44, 24, 35)), gap: 1.6),
          _hatch(_unlit(fruit, ellipsePath(38, 44, 30, 38)), angle: 2.4),
        ]),
        GuideStep('Erase the guides. Add flecks and a shadow.', [
          for (int i = 0; i < 25; i++)
            _dot(43 + (i * 13 % 19).toDouble(), 42 + (i * 7 % 33).toDouble(),
                0.38),
          _hatch(_unlit(ellipsePath(59, 85, 32, 4), fruit),
              angle: 0.03, gap: 0.8),
        ]),
      ],
      level: 1);
}

DrawingGuide _peaksStudy() {
  const ridge = [
    Offset(6, 60),
    Offset(26, 32),
    Offset(34, 42),
    Offset(53, 15),
    Offset(68, 37),
    Offset(74, 30),
    Offset(94, 60),
  ];
  return DrawingGuide(
      'Peaks',
      '✏️',
      [
        GuideStep('Draw a light line where the lake begins.', [
          _helpLine(const [Offset(6, 60), Offset(94, 60)]),
        ]),
        GuideStep(
            'Zigzag up and down. Make the middle peak tall.', [_line(ridge)]),
        GuideStep('Split each peak with a rocky edge.', [
          for (final p in [ridge[1], ridge[3], ridge[5]])
            _line([
              p,
              p + const Offset(-2, 9),
              p + const Offset(2, 14),
              Offset(p.dx - 5, 60),
            ]),
        ]),
        GuideStep('Shade only the right slopes.', [
          for (int i = 1; i < 6; i += 2)
            _hatch(
              polyPath([
                ridge[i],
                ridge[i + 1],
                Offset(ridge[i].dx + 6, 60),
                Offset(ridge[i].dx - 5, 60),
                ridge[i] + const Offset(2, 14),
                ridge[i] + const Offset(-2, 9),
              ]),
              angle: 0.85,
              gap: 1.5,
            ),
        ]),
        GuideStep('Trace the shore. Add a sun in the gap.', [
          _line(const [Offset(6, 60), Offset(94, 60)]),
          _circle(32, 21, 7),
          ..._gull(74, 17),
          ..._gull(81, 13),
        ]),
        GuideStep('Draw short flat ripples under the sun.', [
          for (int i = 0; i < 13; i++)
            _fine([
              Offset(23 + (i * 5 % 10).toDouble(), 63.0 + i * 2.0),
              Offset(37 + (i * 7 % 9).toDouble(), 63.0 + i * 2.0),
            ]),
        ]),
        GuideStep('Add dark pine trees close to you.', [
          for (final (x, h) in [(65.0, 26.0), (77.0, 42.0), (89.0, 21.0)]) ...[
            _line([Offset(x, 92 - h), Offset(x, 92)]),
            for (int i = 1; i <= 11; i++)
              for (final sign in [-1, 1])
                _line([
                  Offset(x, 92 - h + i * h / 16),
                  Offset(x + sign * i * 0.65, 92 - h + i * h / 16 + 5),
                ]),
          ],
        ]),
      ],
      level: 2);
}

DrawingGuide _eyeStudy() {
  final lid = Path()
    ..moveTo(9, 55)
    ..cubicTo(27, 25, 66, 24, 91, 49)
    ..cubicTo(69, 73, 32, 73, 9, 55)
    ..close();
  final upper = lid.computeMetrics().first;
  GuideShape lash(int i) {
    final p = upper.getTangentForOffset(i * 4.7)!.position;
    return GuideShape(
        Path()
          ..moveTo(p.dx, p.dy)
          ..relativeQuadraticBezierTo(0, -3, i * 0.46 - 4, -4.0 - i % 3),
        kind: GuideKind.shade);
  }

  final iris = Path.combine(
    PathOperation.intersect,
    lid,
    circlePath(51, 48, 18),
  );
  return DrawingGuide(
      'Eye',
      '✏️',
      [
        GuideStep('Tilt a light line between the corners.', [
          _helpLine(const [Offset(9, 55), Offset(91, 49)]),
        ]),
        GuideStep(
            'Arch the top lid. Flatten the lower curve.', [GuideShape(lid)]),
        GuideStep('Tuck a circle under the upper lid.', [GuideShape(iris)]),
        GuideStep('Fill the pupil. Leave a window of light.', [
          _dot(51, 48, 9),
          _shine(46, 43, 4),
          _shine(55, 52, 1.5),
        ]),
        GuideStep('Flick lines out from the pupil like rays.', [
          for (int i = 0; i < 78; i++)
            _fine([
              _on(51, 48, 9, 9, i * 0.081),
              _on(51, 48, 17.0 - i % 4, 14.0 - i % 3, i * 0.081),
            ]),
        ]),
        GuideStep('Draw a crease. Shade under the lid.', [
          _smooth(const [
            Offset(14, 41),
            Offset(35, 23),
            Offset(58, 22),
            Offset(83, 36),
          ]),
          _hatch(
            Path.combine(
                PathOperation.intersect, lid, rectPath(15, 29, 86, 41)),
            gap: 0.95,
          ),
        ]),
        GuideStep('Erase the guide. Curl lashes up and out.', [
          for (int i = 2; i <= 18; i++) lash(i),
          _fine(const [Offset(30, 68), Offset(51, 72), Offset(72, 67)]),
        ]),
      ],
      level: 3);
}

DrawingGuide _foxStudy() {
  List<Offset> mirror(List<Offset> points, int side) => [
        for (final p in points) Offset(50 + side * (p.dx - 50), p.dy),
      ];
  const sides = [1, -1];
  const cheek = [
    Offset(50, 27),
    Offset(68, 30),
    Offset(80, 42),
    Offset(89, 58),
    Offset(74, 66),
    Offset(50, 88),
  ];
  return DrawingGuide(
      'Fox',
      '✏️',
      [
        GuideStep('Sketch a circle. Split it down the middle.', [
          _helpCircle(50, 55, 30),
          _helpLine(const [Offset(50, 21), Offset(50, 89)]),
          _helpLine(const [Offset(20, 51), Offset(80, 51)]),
        ]),
        GuideStep('Match two broad cheeks at a pointed chin.', [
          for (final s in sides) _smooth(mirror(cheek, s)),
        ]),
        GuideStep('Add tall ears. Nest a triangle in each.', [
          for (final s in sides) ...[
            _smooth(
              mirror(const [
                Offset(65, 29),
                Offset(83, 9),
                Offset(85, 25),
                Offset(81, 44),
              ], s),
            ),
            _hatch(
              polyPath(
                mirror(
                    const [Offset(70, 31), Offset(81, 17), Offset(80, 39)], s),
              ),
              cross: true,
            ),
          ],
        ]),
        GuideStep('Set two almond eyes on the crossbar.', [
          for (final s in sides) ...[
            _leaf(Offset(50.0 + s * 10, 54), Offset(50.0 + s * 22, 49), 8),
            _dot(50.0 + s * 16, 51.5, 2.3),
            _shine(49.0 + s * 16, 50.5, 0.9),
          ],
        ]),
        GuideStep('Curve each cheek inward to meet the nose.', [
          for (final s in sides)
            _smooth(
              mirror(const [
                Offset(87, 55),
                Offset(68, 58),
                Offset(59, 65),
                Offset(54, 76),
              ], s),
            ),
          GuideShape(
            smoothPath(const [
              Offset(44, 75),
              Offset(50, 74),
              Offset(56, 75),
              Offset(50, 81),
            ], close: true),
            fill: true,
          ),
          _shine(48, 76, 1),
        ]),
        GuideStep('Stroke short fur away from the center.', [
          for (final s in sides) ...[
            for (int i = 0; i < 7; i++)
              _fine(
                mirror([
                  Offset(54.0 + i * 2, 32.0 + i % 3),
                  Offset(59.0 + i * 2, 40.0 + i % 4),
                ], s),
              ),
            _hatch(
              polyPath(
                mirror(const [
                  Offset(73, 42),
                  Offset(85, 54),
                  Offset(67, 57),
                  Offset(60, 62),
                ], s),
              ),
              angle: s * 0.8,
              gap: 1.1,
            ),
          ],
        ]),
        GuideStep('Erase the cross. Sweep long whiskers out.', [
          for (final s in sides)
            for (int i = 0; i < 3; i++)
              _fine(
                mirror([
                  Offset(57, 72.0 + i * 2),
                  Offset(67, 71.0 + i * 3),
                  Offset(79, 72.0 + i * 5),
                ], s),
              ),
        ]),
      ],
      level: 3);
}
