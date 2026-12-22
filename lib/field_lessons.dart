part of 'guides.dart';

DrawingGuide _mapleLeaf() {
  const base = Offset(49, 74);
  const tips = [
    Offset(6, 46),
    Offset(14, 23),
    Offset(53, 5),
    Offset(89, 25),
    Offset(95, 51)
  ];
  return DrawingGuide('Maple leaf', '🌳', [
    GuideStep(
        'Mark five points like the fingers of a hand. Draw faint rays from the base.',
        [
          for (final tip in tips) _helpLine([base, tip]),
        ]),
    GuideStep(
        'Start at the tallest tip. Zigzag down each side, leaving deep dips between the lobes.',
        [
          _line([
            tips[2],
            const Offset(57, 18),
            const Offset(63, 15),
            const Offset(61, 25),
            const Offset(66, 23),
            const Offset(62, 41),
            const Offset(78, 28),
            const Offset(77, 34),
            tips[3],
            const Offset(85, 40),
            const Offset(90, 38),
            const Offset(80, 53),
            tips[4],
            const Offset(86, 58),
            const Offset(90, 61),
            const Offset(72, 65),
            const Offset(76, 70),
            const Offset(64, 69),
            const Offset(68, 79),
            base
          ]),
          _line([
            tips[2],
            const Offset(45, 17),
            const Offset(39, 13),
            const Offset(40, 25),
            const Offset(34, 22),
            const Offset(38, 40),
            const Offset(23, 28),
            const Offset(24, 33),
            tips[1],
            const Offset(16, 39),
            const Offset(10, 36),
            const Offset(20, 51),
            tips[0],
            const Offset(15, 55),
            const Offset(10, 59),
            const Offset(26, 64),
            const Offset(21, 69),
            const Offset(35, 68),
            const Offset(29, 78),
            base
          ]),
        ]),
    GuideStep(
        'Curve the stem down. Sweep a vein from the stem to each point.', [
      _smooth([
        base,
        const Offset(47, 85),
        const Offset(40, 95),
        const Offset(45, 92),
        const Offset(50, 83),
        const Offset(51, 75)
      ]),
      for (final tip in tips)
        _smooth([
          base,
          Offset((base.dx + tip.dx) / 2, (base.dy + tip.dy) / 2 + 2),
          tip
        ]),
    ]),
    GuideStep(
        'Branch smaller veins off the main ones. Use lighter pressure toward the tips.',
        [
          for (final y in [30.0, 42.0, 54.0])
            _fine([Offset(40, y - 9), Offset(51, y), Offset(61, y - 7)]),
          _fine(const [Offset(22, 43), Offset(31, 52), Offset(32, 43)]),
          _fine(const [Offset(67, 44), Offset(69, 54), Offset(80, 47)]),
        ]),
  ]);
}

DrawingGuide _kiteStudy() {
  const top = Offset(36, 6),
      left = Offset(7, 35),
      right = Offset(75, 23),
      tail = Offset(48, 70);
  return DrawingGuide('Kite', '✏️', [
    GuideStep(
        'Lean a long line to the right. Cross it one third of the way down.', [
      _helpLine([top, tail]),
      _helpLine([left, right]),
    ]),
    GuideStep(
        'Join the four tips. Make the two lower edges longer than the top ones.',
        [
          _line([top, right, tail, left], close: true),
        ]),
    GuideStep(
        'Trace the sticks. Add a smaller diamond of fabric around their crossing.',
        [
          _line([top, tail]),
          _smooth([left, const Offset(40, 28), right]),
          _line(const [
            Offset(38, 15),
            Offset(61, 24),
            Offset(44, 47),
            Offset(20, 32)
          ], close: true),
          _circle(48, 71, 1.6),
        ]),
    GuideStep(
        'Sweep a flowing ribbon from the knot. Follow its curves with a second line.',
        [
          _smooth(const [
            Offset(48, 72),
            Offset(56, 82),
            Offset(77, 81),
            Offset(94, 91)
          ]),
          _smooth(const [
            Offset(47, 72),
            Offset(54, 86),
            Offset(77, 85),
            Offset(94, 91)
          ]),
          _fine(const [Offset(12, 36), Offset(46, 65)]),
          _fine(const [Offset(71, 26), Offset(49, 65)]),
        ]),
  ]);
}

DrawingGuide _whaleStudy() => DrawingGuide('Whale', '🐟', [
      GuideStep(
          'Tilt an oval up toward the right. Extend its lower end toward the tail.',
          [
            _helpOval(58, 44, 36, 14, angle: -.65),
            _helpLine(const [Offset(21, 78), Offset(39, 58), Offset(87, 23)]),
          ]),
      GuideStep(
          'Sweep from the tail along the back. Round the nose and leave space below for the long fin.',
          [
            GuideShape(Path()
              ..moveTo(22, 76)
              ..quadraticBezierTo(27, 62, 37, 52)
              ..lineTo(33, 53)
              ..quadraticBezierTo(34, 50, 42, 48)
              ..cubicTo(55, 34, 78, 17, 91, 17)
              ..quadraticBezierTo(99, 20, 88, 32)
              ..quadraticBezierTo(77, 47, 61, 54)),
            _smooth(const [Offset(46, 61), Offset(34, 66), Offset(24, 78)]),
            _smooth(const [
              Offset(22, 76),
              Offset(10, 80),
              Offset(4, 90),
              Offset(20, 85),
              Offset(29, 95),
              Offset(28, 84),
              Offset(24, 78)
            ]),
          ]),
      GuideStep(
          'Taper the near flipper to a point. Draw the far flipper behind the belly. Add a tiny eye.',
          [
            GuideShape(Path()
              ..moveTo(62, 45)
              ..cubicTo(55, 45, 48, 62, 35, 76)
              ..cubicTo(47, 75, 62, 59, 65, 48)
              ..quadraticBezierTo(66, 45, 62, 45)),
            _smooth(const [
              Offset(70, 49),
              Offset(73, 60),
              Offset(73, 71),
              Offset(77, 62),
              Offset(76, 44)
            ]),
            _dot(68, 34, 1.1),
            _shine(68.3, 33.7, .3),
            _smooth(const [
              Offset(53, 45),
              Offset(64, 38),
              Offset(74, 34),
              Offset(93, 21)
            ]),
          ]),
      GuideStep(
          'Follow the curve of the throat with light parallel lines. Add short folds to the tail.',
          [
            for (final d in [0.0, 2.3, 4.6])
              _fine([
                Offset(65, 43 + d),
                Offset(76, 36 + d),
                Offset(91, 24 + d * .5)
              ]),
            _fine(const [Offset(26, 70), Offset(36, 61), Offset(49, 56)]),
            _fine(const [Offset(9, 86), Offset(20, 81), Offset(23, 78)]),
            _fine(const [Offset(26, 90), Offset(24, 84), Offset(23, 80)]),
          ]),
    ]);
