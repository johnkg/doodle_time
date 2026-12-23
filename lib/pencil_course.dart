part of 'guides.dart';

/// Each study reuses the previous skill in a more complex subject.
final pencilCourse = [
  _sphereStudy(),
  _pearStudy(),
  _eyeStudy(),
  _foxStudy(),
];

const studioSkills = {
  'Ocean sunset': 'Horizon and reflection',
  'Palm beach': 'Sloping trunks',
  'Lighthouse': 'Tapered towers',
  'Country road': 'Perspective',
  'Waterfall': 'Flowing water',
  'Moonlit lake': 'Light on water',
  'Desert sunset': 'Overlapping layers',
  'Evening sail': 'Wind and movement',
  'Sphere': 'Light and shadow',
  'Pear': 'Curved outlines',
  'Peaks': 'Near and far',
  'Eye': 'Highlights and texture',
  'Fox': 'Symmetry and fur',
};

const studioChecks = {
  'Rainbow': 'Do the gaps between the arches stay even?',
  'Strawberry': 'Do the seeds follow the curve of the fruit?',
  'Tulip': 'Where does the front petal cross the back petals?',
  'Rose': 'Can you follow the spiral out into the larger petals?',
  'Hibiscus': 'Do the five petals meet at the same point?',
  'Pineapple': 'Do the diagonal lines form diamonds across the fruit?',
  'Balloon': 'Do the seams curve toward the basket at the bottom?',
  'Cake': 'Are the tiers centered over one another?',
  'Castle': 'Are the two outer towers the same height?',
  'Shell': 'Do the ribs spread out from the narrow hinge?',
  'Jellyfish': 'Can you see the tentacles curling below the bell?',
  'Seahorse': 'Does the tail get thinner as it curls inward?',
  'Crab': 'How do the curves of the claws mirror each other?',
  'Dolphin': 'Does the arch of the back flow into the tail?',
  'Snail': 'Does the spiral widen as it approaches the rim?',
  'Bee': 'Do the stripes wrap around the rounded body?',
  'Dinosaur': 'Can you follow a smooth line from neck to tail?',
  'Elephant': 'Does the trunk narrow as it curls up?',
  'Owl': 'Are the rings around each eye centered?',
  'Red panda': 'Can you see the tail curl in front of the paws?',
  'Horse': 'Which legs reach forward and which stretch back?',
  'Hummingbird': 'Is the bill finer than the tips of the wings?',
  'Eagle': 'How do the longest feathers spread at each wingtip?',
  'Sun': 'Are the rays spaced evenly around the circle?',
  'Moon': 'Do the two curves meet at sharp tips?',
  'Tree': 'Does the trunk support the widest part of the crown?',
  'Mushroom': 'Does the cap extend past the stem on both sides?',
  'Flower': 'How evenly do the petals surround the center?',
  'Snowman': 'Is the smallest snowball balanced on top?',
  'Maple leaf': 'Can you trace each vein toward a point on the leaf?',
  'Apple': 'Does the stem start in the dip at the top?',
  'House': 'Does the roof reach both sides of the house?',
  'Sailboat': 'Where do the sails meet the mast?',
  'Ice cream': 'Does the scoop overlap the rim of the cone?',
  'Car': 'Do both wheels touch the same ground line?',
  'Train': 'Are the wheels lined up along the base?',
  'Robot': 'Do both arms start at the same height?',
  'Rocket': 'Are the fins balanced on either side?',
  'Kite': 'Do the crossbars meet inside the kite?',
  'Fish': 'Where does the body narrow into the tail?',
  'Bird': 'Does the beak point in the direction of the gaze?',
  'Turtle': 'Which parts extend beyond the shell?',
  'Octopus': 'Can you follow each arm from its base to its tip?',
  'Butterfly': 'Do the wings mirror each other across the body?',
  'Penguin': 'Does the belly curve follow the outer body?',
  'Cat': 'Are the ears balanced above the eyes?',
  'Bunny': 'How tall are the ears compared with the head?',
  'Dog': 'Is the nose centered between the eyes?',
  'Giraffe': 'Does the neck taper toward the head?',
  'Lion': 'Does the mane frame the whole face?',
  'Whale': 'Where does the back curve down toward the tail?',

  'Ocean sunset': 'Does the sunlight make a path across the sea?',
  'Palm beach': 'Do the palm leaves fan out from one point?',
  'Lighthouse': 'Is the tower wider at the bottom?',
  'Country road': 'Does your road get narrower in the distance?',
  'Waterfall': 'Do the falling lines end at the pool?',
  'Moonlit lake': 'Is the reflection directly below the moon?',
  'Desert sunset': 'Does the cactus stand in front of the cliffs?',
  'Evening sail': 'Do the sails curve away from the mast?',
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
