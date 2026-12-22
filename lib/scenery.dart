part of 'guides.dart';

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

/// The same order is used in the learning path and the scenery gallery.
final sceneryCourse = [
  _oceanSunset(),
  _peaksStudy(),
  _eveningSail(),
  _desertSunset(),
  _countryRoad(),
  _moonlitLake(),
  _lighthouse(),
  _palmBeach(),
  _waterfall(),
];

GuideShape _horizon(double y, [double left = 6, double right = 94]) =>
    _line([Offset(left, y), Offset(right, y)]);

List<GuideShape> _reflection(double x, double y, {int count = 8}) => [
      for (int i = 0; i < count; i++)
        _fine([
          Offset(x - 9 + i % 4, y + i * 3),
          Offset(x + 6 + (i * 3) % 5, y + i * 3)
        ]),
    ];

GuideShape _skyCloud(double x, double y) => _smooth([
      Offset(x - 14, y),
      Offset(x - 8, y - 1),
      Offset(x - 4, y - 4),
      Offset(x, y - 4),
      Offset(x + 4, y - 7),
      Offset(x + 8, y - 5),
      Offset(x + 11, y - 2),
      Offset(x + 16, y),
      Offset(x + 3, y + 1),
    ], close: true);

DrawingGuide _oceanSunset() => DrawingGuide('Ocean sunset', '☀️', [
      GuideStep(
          'Mark the horizon halfway down. Place a light circle on the line.', [
        _helpLine(const [Offset(6, 51), Offset(94, 51)]),
        _helpCircle(60, 51, 15),
      ]),
      GuideStep(
          'Trace the top half of the sun. Draw a straight line underneath it.',
          [
            _arc(60, 51, 15, math.pi, math.pi),
            _horizon(51, 18),
          ]),
      GuideStep(
          'Build a rocky shore on the left. Put a long cloud high above it.', [
        _line(const [
          Offset(6, 45),
          Offset(14, 46),
          Offset(18, 51),
          Offset(22, 57),
          Offset(30, 61),
          Offset(35, 67),
          Offset(6, 67)
        ]),
        _smooth(const [
          Offset(6, 58),
          Offset(13, 54),
          Offset(21, 62),
          Offset(30, 61)
        ]),
        _line(const [
          Offset(7, 72),
          Offset(19, 71),
          Offset(29, 78),
          Offset(37, 79),
          Offset(43, 88),
          Offset(7, 88)
        ]),
        _skyCloud(31, 25),
        ..._gull(78, 24),
        ..._gull(86, 29),
      ]),
      GuideStep(
          'Leave a bright path beneath the sun. Add short flat ripples along it.',
          [
            ..._reflection(60, 55, count: 11),
            for (final y in [58.0, 65.0, 72.0, 83.0])
              _fine([Offset(76, y), Offset(90, y)]),
            _fine(const [Offset(27, 55), Offset(45, 55)]),
            _fine(const [Offset(36, 70), Offset(49, 70)]),
          ]),
    ]);

DrawingGuide _eveningSail() => DrawingGuide(
    'Evening sail',
    '⛵',
    [
      GuideStep(
          'Mark the mast just left of center and draw a light waterline.', [
        _helpLine(const [Offset(35, 15), Offset(35, 72)]),
        _helpLine(const [Offset(6, 63), Offset(94, 63)]),
      ]),
      GuideStep(
          'Draw a narrow hull. Lift the bow a little higher than the stern.', [
        _line(const [
          Offset(10, 72),
          Offset(59, 70),
          Offset(52, 77),
          Offset(15, 78)
        ], close: true),
        _line(const [Offset(35, 15), Offset(35, 71)]),
        _rect(23, 68, 32, 71),
      ]),
      GuideStep(
          'Bow two triangular sails away from the mast. Leave a thin strip of light between them.',
          [
            GuideShape(Path()
              ..moveTo(33, 22)
              ..quadraticBezierTo(19, 47, 13, 64)
              ..lineTo(33, 65)
              ..close()),
            GuideShape(Path()
              ..moveTo(37, 18)
              ..quadraticBezierTo(52, 41, 59, 67)
              ..lineTo(37, 65)
              ..close()),
            _arc(77, 63, 11, math.pi, math.pi),
            _horizon(63, 59, 94),
            _horizon(63, 6, 13),
          ]),
      GuideStep(
          'Draw broken reflections behind the boat and a seam across each sail.',
          [
            _fine(const [Offset(21, 44), Offset(33, 46)]),
            _fine(const [Offset(37, 45), Offset(51, 48)]),
            ..._reflection(77, 66),
            ..._reflection(30, 81, count: 4),
            _skyCloud(68, 25),
          ]),
    ],
    level: 2);

DrawingGuide _desertSunset() => DrawingGuide(
    'Desert sunset',
    '☀️',
    [
      GuideStep(
          'Plan the horizon. Mark where a tall cactus will stand on the right.',
          [
            _helpLine(const [Offset(6, 55), Offset(94, 55)]),
            _helpLine(const [Offset(78, 19), Offset(78, 88)]),
          ]),
      GuideStep(
          'Give the distant cliffs flat tops and steep sides. Set the sun in the gap.',
          [
            _line(const [
              Offset(5, 57),
              Offset(13, 50),
              Offset(16, 30),
              Offset(32, 30),
              Offset(36, 49),
              Offset(46, 55),
              Offset(68, 55)
            ]),
            _arc(56, 55, 10, math.pi, math.pi),
            _skyCloud(38, 18),
            _line(const [
              Offset(6, 65),
              Offset(26, 63),
              Offset(31, 57),
              Offset(41, 57),
              Offset(44, 61),
              Offset(57, 64)
            ]),
          ]),
      GuideStep('Round the cactus top. Bend both arms up like elbows.', [
        GuideShape(Path()
          ..moveTo(75, 87)
          ..lineTo(75, 63)
          ..quadraticBezierTo(64, 63, 64, 43)
          ..quadraticBezierTo(67, 38, 69, 43)
          ..quadraticBezierTo(69, 57, 75, 57)
          ..lineTo(75, 24)
          ..quadraticBezierTo(78, 15, 81, 24)
          ..lineTo(81, 49)
          ..quadraticBezierTo(88, 49, 88, 37)
          ..quadraticBezierTo(91, 31, 93, 37)
          ..quadraticBezierTo(93, 54, 81, 55)
          ..lineTo(81, 87)),
        _smooth(const [
          Offset(6, 85),
          Offset(29, 79),
          Offset(52, 82),
          Offset(78, 87),
          Offset(94, 84)
        ]),
      ]),
      GuideStep(
          'Draw long ribs on the cactus. Add cracks to the cliff face and low hills in front.',
          [
            _fine(const [Offset(78, 24), Offset(78, 85)]),
            _fine(const [Offset(20, 32), Offset(17, 48), Offset(10, 55)]),
            _fine(const [Offset(28, 33), Offset(30, 48), Offset(36, 55)]),
            _smooth(const [
              Offset(7, 71),
              Offset(37, 74),
              Offset(63, 67),
              Offset(75, 69)
            ]),
          ]),
    ],
    level: 2);

DrawingGuide _countryRoad() => DrawingGuide(
    'Country road',
    '🌳',
    [
      GuideStep(
          'Pick a point on a distant hill. Lightly curve a path from the point toward you.',
          [
            _helpCircle(65, 50, 2),
            _helpLine(const [
              Offset(65, 50),
              Offset(70, 57),
              Offset(46, 70),
              Offset(60, 92)
            ]),
          ]),
      GuideStep(
          'Draw two bends. Keep the edges close at the hill and spread them apart at the bottom.',
          [
            GuideShape(Path()
              ..moveTo(65, 50)
              ..cubicTo(88, 62, 10, 57, 40, 92)),
            GuideShape(Path()
              ..moveTo(65, 50)
              ..cubicTo(95, 62, 23, 59, 80, 92)),
            _smooth(const [
              Offset(6, 49),
              Offset(36, 45),
              Offset(65, 50),
              Offset(94, 45)
            ]),
          ]),
      GuideStep(
          'Add rolling hills and a low sun. Fit a farmhouse above the road.', [
        _smooth(const [
          Offset(6, 32),
          Offset(26, 24),
          Offset(61, 34),
          Offset(94, 22)
        ]),
        _arc(61, 33, 10, math.pi, math.pi),
        _line(const [
          Offset(17, 47),
          Offset(17, 38),
          Offset(26, 30),
          Offset(35, 38),
          Offset(35, 45)
        ]),
        _line(const [
          Offset(26, 30),
          Offset(41, 30),
          Offset(50, 38),
          Offset(35, 38)
        ]),
        _line(const [Offset(47, 38), Offset(47, 46)]),
        _rect(23, 39, 28, 46),
      ]),
      GuideStep(
          'Curve rows of crops toward the road. Make fence posts taller as they get closer.',
          [
            for (int i = 0; i < 4; i++)
              _fine([
                Offset(6, 55.0 + 7 * i),
                Offset(18, 53.0 + 5 * i),
                Offset(40, 51.0 + 3 * i)
              ]),
            for (int i = 0; i < 4; i++)
              _line([
                Offset(66.0 + 8 * i, 68.0 + 3 * i),
                Offset(66.0 + 8 * i, 63.0 + i)
              ]),
            _line(const [Offset(66, 65), Offset(90, 69)]),
            _skyCloud(27, 15),
          ]),
    ],
    level: 2);

DrawingGuide _moonlitLake() => DrawingGuide(
    'Moonlit lake',
    '🌳',
    [
      GuideStep(
          'Mark the lake shore. Line up the moon with its reflection below.', [
        _helpLine(const [Offset(7, 61), Offset(94, 61)]),
        _helpLine(const [Offset(57, 10), Offset(57, 91)]),
      ]),
      GuideStep('Draw a full moon over two layers of jagged mountain ridges.', [
        _circle(57, 21, 10),
        _line(const [
          Offset(6, 46),
          Offset(29, 31),
          Offset(43, 41),
          Offset(48, 38),
          Offset(57, 44),
          Offset(76, 28),
          Offset(94, 45)
        ]),
        _line(const [
          Offset(6, 57),
          Offset(38, 44),
          Offset(60, 56),
          Offset(83, 39),
          Offset(94, 47)
        ]),
        _horizon(61, 31),
      ]),
      GuideStep(
          'Place tall pines on the near bank. Make the lower branches wider.', [
        _smooth(const [
          Offset(6, 65),
          Offset(23, 60),
          Offset(39, 64),
          Offset(25, 68),
          Offset(6, 69)
        ]),
        for (final (x, y) in [(15.0, 20.0), (26.0, 37.0)]) ...[
          _line([Offset(x, y), Offset(x, 62)]),
          for (int i = 1; i <= 6; i++)
            _line([
              Offset(x - i * 1.4, y + (60 - y) * i / 6),
              Offset(x, y + (60 - y) * i / 6 - 4),
              Offset(x + i * 1.4, y + (60 - y) * i / 6)
            ]),
        ],
      ]),
      GuideStep(
          'Break the reflection into ripples. Scatter a few stars in the open sky.',
          [
            ..._reflection(57, 66, count: 9),
            for (final (x, y) in [
              (29.0, 14.0),
              (38.0, 23.0),
              (77.0, 12.0),
              (87.0, 20.0)
            ])
              _star(x, y, 1.8),
            _fine(const [Offset(12, 75), Offset(36, 75)]),
            _fine(const [Offset(69, 78), Offset(90, 78)]),
          ]),
    ],
    level: 2);

DrawingGuide _lighthouse() => DrawingGuide(
    'Lighthouse',
    '🏠',
    [
      GuideStep(
          'Mark the sea level. Draw a light vertical line for the lighthouse.',
          [
            _helpLine(const [Offset(6, 58), Offset(94, 58)]),
            _helpLine(const [Offset(68, 9), Offset(68, 55)]),
          ]),
      GuideStep(
          'Build a rocky headland with a flat ledge. Draw a tower that narrows toward the top.',
          [
            _line(const [
              Offset(6, 58),
              Offset(45, 58),
              Offset(57, 52),
              Offset(79, 52),
              Offset(87, 58),
              Offset(94, 55)
            ]),
            _line(const [
              Offset(45, 58),
              Offset(33, 72),
              Offset(40, 71),
              Offset(54, 77),
              Offset(69, 73),
              Offset(79, 76),
              Offset(94, 68)
            ]),
            _line(const [
              Offset(58, 52),
              Offset(62, 24),
              Offset(74, 24),
              Offset(78, 52)
            ]),
          ]),
      GuideStep(
          'Cap the tower with a lantern and roof. Bend two stripes around the tower.',
          [
            _rect(59, 21, 77, 24),
            _rect(63, 13, 73, 21),
            _line(const [Offset(61, 13), Offset(68, 8), Offset(75, 13)],
                close: true),
            _line(const [Offset(68, 13), Offset(68, 21)]),
            for (final y in [31.0, 40.0])
              _smooth([
                Offset(62 - (y - 24) / 7, y),
                Offset(68, y - 1),
                Offset(74 + (y - 24) / 7, y)
              ]),
            _rect(66, 44, 70, 52),
          ]),
      GuideStep('Add a setting sun. Sweep curling waves beneath the rocks.', [
        _arc(23, 58, 10, math.pi, math.pi),
        _skyCloud(32, 26),
        for (final y in [80.0, 88.0])
          _fine([
            Offset(6, y),
            Offset(24, y - 4),
            Offset(37, y + 1),
            Offset(62, y - 1),
            Offset(87, y)
          ]),
        ..._reflection(21, 62, count: 4),
        _fine(const [Offset(41, 70), Offset(54, 61), Offset(62, 60)]),
      ]),
    ],
    level: 3);

DrawingGuide _palmBeach() => DrawingGuide(
    'Palm beach',
    '🌳',
    [
      GuideStep(
          'Mark the horizon. Sketch a leaning trunk pointing toward the center of the sky.',
          [
            _helpLine(const [Offset(6, 56), Offset(94, 56)]),
            _helpLine(const [Offset(12, 84), Offset(21, 53), Offset(36, 28)]),
          ]),
      GuideStep(
          'Add a low sun. Sweep a long S curve from the sea to the sand.', [
        _horizon(56, 23),
        _arc(73, 56, 13, math.pi, math.pi),
        GuideShape(Path()
          ..moveTo(23, 59)
          ..cubicTo(93, 64, 7, 67, 92, 89)),
        _smooth(const [Offset(6, 82), Offset(22, 84), Offset(44, 90)]),
      ]),
      GuideStep(
          'Taper the trunk toward the top. Fan the palm leaves out in different directions.',
          [
            _smooth(const [Offset(9, 82), Offset(21, 49), Offset(36, 28)]),
            _smooth(const [Offset(16, 83), Offset(25, 50), Offset(36, 28)]),
            for (final (x, y) in [
              (6.0, 42.0),
              (10.0, 23.0),
              (21.0, 12.0),
              (48.0, 9.0),
              (69.0, 25.0),
              (61.0, 44.0),
              (42.0, 51.0)
            ])
              GuideShape(Path()
                ..moveTo(36, 28)
                ..quadraticBezierTo((36 + x) / 2, y - 9, x, y)
                ..quadraticBezierTo((36 + x) / 2, y + 1, 36, 28)),
          ]),
      GuideStep(
          'Add rings to the trunk and glittering streaks below the sun.', [
        for (int i = 0; i < 5; i++)
          _fine([
            Offset(11.0 + i * 2, 76.0 - i * 6),
            Offset(17.0 + i * 2, 78.0 - i * 6)
          ]),
        ..._reflection(73, 60, count: 7),
        ..._gull(80, 18),
        ..._gull(87, 23),
      ]),
    ],
    level: 3);

DrawingGuide _waterfall() => DrawingGuide(
    'Waterfall',
    '🌳',
    [
      GuideStep(
          'Draw two light lines to mark the top of the falls and the pool below.',
          [
            _helpLine(const [Offset(8, 27), Offset(91, 27)]),
            _helpLine(const [Offset(6, 76), Offset(94, 76)]),
          ]),
      GuideStep(
          'Stack rocks on both sides. Leave an opening for the falling water.',
          [
            _line(const [
              Offset(6, 21),
              Offset(24, 17),
              Offset(38, 27),
              Offset(40, 44),
              Offset(31, 48),
              Offset(34, 61),
              Offset(27, 70),
              Offset(12, 76),
              Offset(6, 73)
            ]),
            _line(const [
              Offset(94, 15),
              Offset(79, 19),
              Offset(65, 27),
              Offset(63, 53),
              Offset(72, 50),
              Offset(69, 62),
              Offset(79, 72),
              Offset(94, 74)
            ]),
            _line(const [Offset(6, 40), Offset(22, 35), Offset(31, 48)]),
            _line(const [Offset(72, 50), Offset(83, 34), Offset(94, 33)]),
          ]),
      GuideStep(
          'Curve the falls over the edge. Draw a row of small foam clouds at the bottom.',
          [
            _smooth(const [Offset(38, 27), Offset(51, 25), Offset(65, 27)]),
            _smooth(const [Offset(42, 26), Offset(44, 36), Offset(37, 69)]),
            _smooth(const [Offset(61, 26), Offset(59, 38), Offset(64, 69)]),
            GuideShape(Path()
              ..moveTo(25, 76)
              ..quadraticBezierTo(28, 66, 39, 70)
              ..quadraticBezierTo(46, 61, 53, 69)
              ..quadraticBezierTo(63, 65, 67, 71)
              ..quadraticBezierTo(76, 69, 79, 76)
              ..close()),
          ]),
      GuideStep(
          'Pull long strokes down the waterfall. Use short flat lines in the pool.',
          [
            for (final x in [46.0, 50.0, 54.0, 58.0])
              _fine([Offset(x, 28), Offset(x + 1, 36), Offset(x - 2, 60)]),
            ..._reflection(49, 79, count: 5),
            _fine(const [Offset(12, 82), Offset(33, 82)]),
            _fine(const [Offset(64, 86), Offset(90, 86)]),
          ]),
    ],
    level: 3);
