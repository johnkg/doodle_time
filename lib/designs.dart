part of 'guides.dart';

// Paths are in the same 100-unit paper coordinates as the pencil lessons.
GuideShape _ink(String data,
    {GuideKind kind = GuideKind.line, double width = .9}) {
  final path = Path();
  final words = data.split(' ');
  int i = 0;
  double n() => double.parse(words[i++]);
  while (i < words.length) {
    switch (words[i++]) {
      case 'M':
        path.moveTo(n(), n());
      case 'L':
        path.lineTo(n(), n());
      case 'Q':
        path.quadraticBezierTo(n(), n(), n(), n());
      case 'C':
        path.cubicTo(n(), n(), n(), n(), n(), n());
      case 'Z':
        path.close();
      default:
        throw FormatException(data);
    }
  }
  return GuideShape(path, kind: kind, width: width);
}

GuideShape _ellipse(double x, double y, double rx, double ry,
        {GuideKind kind = GuideKind.line}) =>
    GuideShape(
        Path()
          ..addOval(Rect.fromCenter(
              center: Offset(x, y), width: rx * 2, height: ry * 2)),
        kind: kind,
        width: .86);
GuideStep _part(String text, String paths) => GuideStep(text, [_ink(paths)]);
const designNames = [
  'Rain scout',
  'Sky pilot',
  'Moon guardian',
  'Pocket droid',
  'Forest sprite',
  'Star wizard',
  'Cocoa cup',
  'Berry cake',
  'Lucky plant'
];
final designGuides = [for (final name in designNames) designLesson(name, 0)];

DrawingGuide designLesson(String name, int style) {
  final index = designNames.indexOf(name);
  final anime = index < 3;
  final eyes = style % 3, mouth = (style ~/ 3) % 3, motif = style ~/ 9;
  final y = [46.0, 46.0, 46.0, 39.0, 52.0, 54.0, 56.0, 58.0, 67.0][index];
  final gap = anime ? 11.0 : 9.0;
  final steps = <GuideStep>[
    GuideStep('Sketch a light oval. Mark the eye line across it.', [
      _ellipse(50, y - 1, anime ? 22 : 19, anime ? 25 : 16,
          kind: GuideKind.guide),
      _ink('M 27 $y L 73 $y', kind: GuideKind.guide)
    ])
  ];
  if (anime) {
    steps.add(_part('Taper both cheeks toward a small pointed chin.',
        'M 29 39 Q 29 54 34 58 Q 40 64 50 69 Q 60 64 66 58 Q 71 54 71 39 M 29 47 C 22 39 24 55 31 55 M 71 47 C 78 39 76 55 69 55'));
    steps.add(switch (index) {
      0 => _part(
          'Sweep the fringe to one side. Turn the ends of the bob inward.',
          'M 26 44 C 17 0 82 1 74 44 M 27 42 Q 37 36 41 27 L 40 37 Q 50 34 56 22 Q 59 36 72 40 M 24 35 Q 23 58 20 68 L 28 65 L 27 70 L 39 65 M 75 35 Q 77 56 80 68 L 72 65 L 73 70 L 61 65'),
      1 => _part('Layer short pointed locks beneath the flight goggles.',
          'M 26 42 L 17 31 L 24 32 L 19 20 L 30 23 L 32 10 L 41 15 L 51 5 L 53 13 L 66 8 L 65 17 L 80 15 L 74 26 L 83 24 L 74 43 M 26 41 L 33 32 L 35 39 L 43 33 L 49 40 L 56 32 L 59 37 L 65 32 L 73 41'),
      _ => _part(
          'Part the hair at the center. Pull long curves behind the shoulders.',
          'M 26 43 C 14 0 85 0 74 43 M 26 43 Q 45 36 50 22 Q 55 36 74 43 M 24 30 C 14 47 26 65 13 88 L 24 82 M 76 30 C 86 47 74 65 87 88 L 76 82 M 28 54 Q 28 70 23 77 M 72 54 Q 72 70 77 77')
    });
    steps.add(_part('Drop two short neck lines. Spread the shoulders wide.',
        'M 42 65 L 42 72 Q 18 76 12 92 M 58 65 L 58 72 Q 82 76 88 92 M 47 52 L 46 54 L 49 55 M 34 38 Q 39 36 44 39 M 56 39 Q 61 36 66 38'));
    steps.add(switch (index) {
      0 => _part('Wrap a folded scarf below the chin. Add a small hair clip.',
          'M 32 75 Q 50 84 68 75 L 65 83 Q 50 93 35 83 Z M 37 80 Q 46 85 55 84 M 27 29 L 34 23 L 36 25 L 29 31 Z M 55 88 L 61 96 L 69 94 L 63 84'),
      1 => GuideStep('Draw two oval lenses and join them above the fringe.', [
          for (final x in [38.0, 62.0]) ...[
            _ellipse(x, 24, 10, 7),
            _ellipse(x, 24, 8, 5)
          ],
          _ink(
              'M 48 24 L 52 24 M 28 24 L 23 25 M 72 24 L 77 25 M 41 72 L 50 83 L 59 72 M 32 76 L 36 88 L 50 83 L 64 88 L 68 76 M 50 83 L 50 96')
        ]),
      _ => _part('Set a crescent in the hair. Echo its curve in the collar.',
          'M 54 11 C 42 7 41 25 55 20 Q 45 20 54 11 Z M 34 74 Q 41 85 50 86 Q 59 85 66 74 M 28 78 Q 50 99 72 78 M 50 86 L 54 91 L 50 96 L 46 91 Z')
    });
  } else {
    steps.addAll(switch (index) {
      3 => [
          _part('Round the four corners of a wide metal head.',
              'M 31 22 L 69 22 Q 77 22 77 30 L 77 49 Q 77 56 69 56 L 31 56 Q 23 56 23 49 L 23 30 Q 23 22 31 22 Z'),
          GuideStep('Add an antenna, hinges and the glass face panel.', [
            _ellipse(50, 10, 4, 4),
            _ink(
                'M 50 14 L 50 22 M 23 33 L 18 33 L 18 47 L 23 47 M 77 33 L 82 33 L 82 47 L 77 47 M 32 28 L 68 28 Q 72 28 72 34 L 72 46 Q 72 52 68 52 L 32 52 Q 28 52 28 46 L 28 34 Q 28 28 32 28 Z')
          ]),
          _part('Build a shorter body with two hinged arms.',
              'M 34 56 L 31 80 L 69 80 L 66 56 M 33 61 Q 18 60 20 75 L 27 75 Q 26 68 32 68 M 67 61 Q 82 60 80 75 L 73 75 Q 74 68 68 68'),
          _part('Add boots and three cooling vents.',
              'M 37 80 L 37 85 Q 30 85 30 91 L 47 91 L 47 80 M 63 80 L 63 85 Q 70 85 70 91 L 53 91 L 53 80 M 40 63 L 60 63 M 40 67 L 60 67 M 40 71 L 60 71')
        ],
      4 => [
          _part('Shape the lower face like a soft seed.',
              'M 27 43 C 19 81 81 81 73 43'),
          _part('Arch a mushroom cap above the face.',
              'M 11 42 C 16 0 84 0 89 42 Q 50 36 11 42 Z M 11 42 Q 15 48 26 48 M 89 42 Q 85 48 74 48'),
          GuideStep('Scatter spots along the curve of the cap.', [
            _ellipse(30, 29, 6, 4),
            _ellipse(50, 20, 8, 5),
            _ellipse(70, 29, 6, 4),
            _ellipse(46, 33, 3, 2)
          ]),
          _part('Add a leafy collar and tiny walking feet.',
              'M 35 68 Q 28 85 45 76 L 50 85 L 55 76 Q 72 85 65 68 M 40 79 Q 27 94 45 91 L 48 82 M 60 79 Q 73 94 55 91 L 52 82')
        ],
      5 => [
          _part('Draw a round face with two pointed ears.',
              'M 29 45 C 21 80 79 80 71 45 M 28 50 L 17 46 Q 20 58 29 58 M 72 50 L 83 46 Q 80 58 71 58'),
          _part('Bend a tall hat until its tip curls over.',
              'M 24 38 Q 29 16 48 9 Q 67 3 76 18 Q 65 13 61 21 L 75 38 M 24 38 C 3 41 14 48 29 45 Q 50 40 71 45 C 86 48 97 41 75 38 Q 50 33 24 38'),
          _part('Band the hat and set a diamond on it.',
              'M 27 30 Q 50 25 69 30 M 50 24 L 56 31 L 50 39 L 44 31 Z'),
          _part('Flare a cape behind the collar and fasten it.',
              'M 36 70 Q 23 75 18 94 Q 50 85 82 94 Q 77 75 64 70 M 33 72 L 44 83 L 50 75 L 56 83 L 67 72 M 50 75 L 50 89')
        ],
      6 => [
          GuideStep('Draw the rim as a wide, shallow oval.',
              [_ellipse(45, 35, 29, 8), _ellipse(45, 35, 25, 5)]),
          _part('Taper the cup into a rounded base.',
              'M 16 35 Q 18 75 32 77 Q 45 81 59 77 Q 72 75 74 35'),
          _part('Loop the handle twice, leaving room for a finger.',
              'M 74 43 C 98 30 97 68 68 68 M 73 49 C 90 39 89 61 70 62'),
          _part('Curl the steam and draw a saucer under the cup.',
              'M 34 25 C 44 20 22 16 35 9 M 48 24 C 60 15 36 16 50 6 M 60 24 Q 55 20 62 16 M 26 72 C 0 74 6 87 46 87 C 82 87 90 74 65 72')
        ],
      7 => [
          _part('Build a fluted paper wrapper with a curved bottom.',
              'M 19 47 L 29 82 Q 50 88 71 82 L 81 47 M 26 52 L 34 80 M 74 52 L 66 80'),
          _part('Scallop the frosting across the top edge.',
              'M 19 47 Q 8 35 31 31 Q 50 26 69 31 Q 92 35 81 47 Q 73 54 65 46 Q 58 54 50 46 Q 42 54 35 46 Q 27 54 19 47 Z'),
          _part('Stack a second swirl and crown it with a berry.',
              'M 30 31 Q 19 16 44 20 M 56 20 Q 81 16 70 31 M 50 25 Q 29 5 50 10 Q 71 5 50 25 Z M 50 10 L 54 5'),
          _part('Dash sprinkles and pleats along the edges.',
              'M 24 38 L 29 40 M 39 35 L 36 38 M 46 39 L 51 37 M 59 34 L 62 38 M 73 41 L 76 37 M 41 74 L 42 83 M 59 74 L 58 83')
        ],
      _ => [
          _part('Draw a wide flowerpot with a raised lip.',
              'M 20 42 L 80 42 L 80 51 L 20 51 Z M 24 51 L 30 85 Q 50 91 70 85 L 76 51'),
          _part('Grow two leaves outward from the center.',
              'M 50 42 Q 19 45 13 15 Q 42 12 50 42 Q 58 12 87 15 Q 81 45 50 42'),
          _part('Lift a pointed leaf above the other two.',
              'M 40 23 Q 41 13 50 4 Q 59 13 60 23 M 50 42 L 50 14'),
          _part('Draw leaf veins and two bands across the pot.',
              'M 24 23 L 50 42 L 76 23 M 32 29 L 32 23 M 68 29 L 68 23 M 25 55 L 75 55 M 30 81 L 70 81')
        ]
    });
  }
  steps.add(GuideStep(
      [
        'Place two bright eyes along the guide.',
        'Close one eye with a soft arch.',
        'Draw two peaceful curved eyelids.'
      ][eyes],
      [
        for (final x in [50 - gap, 50 + gap])
          if (eyes == 2 || eyes == 1 && x > 50)
            _ink('M ${x - 4} $y Q $x ${y - 4} ${x + 4} $y')
          else ...[
            if (anime)
              _ink('M ${x - 6} ${y - 3} Q $x ${y - 8} ${x + 6} ${y - 3}',
                  width: 1.45),
            _ellipse(x, y, anime ? 3.4 : 2.2, anime ? 5 : 3),
            _ellipse(x, y + 1, anime ? 1.9 : 1.1, anime ? 2.9 : 1.6,
                kind: GuideKind.dot),
            _ellipse(x - .7, y - .4, .64, .64, kind: GuideKind.shine)
          ]
      ]));
  final m = y + (anime ? 14 : 7);
  steps.add(GuideStep(
      [
        'Turn the corners up for a smile.',
        'Draw a small oval for a surprised mouth.',
        'Open a wide grin with a curved lower lip.'
      ][mouth],
      [
        if (mouth == 1)
          _ellipse(50, m, 1.9, 2.6)
        else
          _ink(
              'M 46 $m Q 50 ${m + 4} 54 $m${mouth == 2 ? " Q 50 ${m + 9} 46 $m" : ""}')
      ]));
  steps.add(GuideStep(
      'Add ${[
        "sparkles",
        "hearts",
        "a tiny moon",
        "a little planet",
        "a flower"
      ][motif]} and feather light shadows on the cheeks.',
      [
        switch (motif) {
          0 => _ink(
              'M 10 24 L 11 29 L 15 30 L 11 31 L 10 36 L 9 31 L 5 30 L 9 29 Z M 83 9 L 83 15 M 80 12 L 86 12'),
          1 => _ink(
              'M 11 21 C 0 14 7 9 11 14 C 15 9 22 14 11 21 Z M 88 30 C 80 25 85 21 88 24 C 91 21 96 25 88 30 Z'),
          2 => _ink('M 15 8 C 0 6 0 27 18 22 Q 7 17 15 8 Z'),
          3 => _ellipse(12, 13, 7, 7),
          _ => _ink(
              'M 12 10 C 6 1 1 14 8 14 C 0 22 14 26 13 18 C 21 25 25 11 17 13 C 23 5 12 3 12 10 Z')
        },
        if (motif == 3) _ink('M 6 14 C 0 20 2 23 15 17 C 24 12 22 8 19 10'),
        for (final x in [50 - gap - 4, 50 + gap + 3])
          for (int j = 0; j < 3; j++)
            _ink('M ${x + j * 1.55} ${y + 5} L ${x - 1 + j * 1.55} ${y + 7}',
                kind: GuideKind.shade, width: .47)
      ]));
  return DrawingGuide(name, '✏️', steps, level: index % 3 + 1, design: style);
}
