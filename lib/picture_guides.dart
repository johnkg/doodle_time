part of 'guides.dart';

// Alternating x and y coordinates in the guide's 100-unit drawing square.
List<Offset> _points(List<double> xy) {
  assert(xy.length.isEven);
  return [for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1])];
}

GuideShape _curve(List<double> xy) => _smooth(_points(xy));
GuideShape _loop(List<double> xy) => _smooth(_points(xy), close: true);
GuideShape _edge(List<double> xy) => _line(_points(xy));
GuideShape _detail(List<double> xy) => _fine(_points(xy));
GuideShape _axis(List<double> xy) => _helpLine(_points(xy));
List<GuideShape> _pair(GuideShape s) => [s, _flip(s)];

final _naturePictures = [
  DrawingGuide('Rainbow', '🌈', [
    GuideStep('Draw a light baseline. Mark the center and two ends.', [
      _axis([8, 68, 92, 68]),
      _axis([50, 25, 50, 68])
    ]),
    GuideStep(
        'Swing a long arch from left to right. Nest a smaller arch inside it.',
        [
          for (final r in [42.0, 17.0]) _arc(50, 68, r, math.pi, math.pi),
        ]),
    GuideStep(
        'Fill the gap with four evenly spaced bands. Keep the same center.', [
      for (int i = 1; i < 5; i++) _arc(50, 68, 17 + i * 5.0, math.pi, math.pi),
    ]),
    GuideStep(
        'Round a cloud around each end. Add soft folds beneath the bumps.', [
      ..._pair(_loop([
        8,
        68,
        13,
        65,
        19,
        67,
        25,
        64,
        33,
        68,
        38,
        74,
        34,
        80,
        27,
        80,
        21,
        84,
        14,
        81,
        6,
        80,
        4,
        73
      ])),
      ..._pair(_detail([11, 76, 17, 78, 22, 76])),
    ]),
  ]),
  DrawingGuide('Strawberry', '🍎', [
    GuideStep(
        'Place a wide oval high on the page. Mark the tip below its center.', [
      _helpOval(49, 41, 32, 20),
      _axis([49, 20, 49, 91])
    ]),
    GuideStep('Round the shoulders and taper both sides toward a soft point.', [
      _curve([
        30,
        26,
        17,
        39,
        21,
        60,
        36,
        82,
        49,
        91,
        64,
        81,
        80,
        55,
        80,
        36,
        67,
        25
      ])
    ]),
    GuideStep(
        'Overlap the fruit with a star of leaves and curve a short stem up.', [
      _edge([
        47,
        18,
        34,
        12,
        37,
        20,
        20,
        24,
        36,
        28,
        28,
        38,
        47,
        30,
        49,
        39,
        57,
        29,
        71,
        35,
        65,
        26,
        77,
        24,
        57,
        19,
        62,
        14,
        51,
        18
      ]),
      _curve([47, 18, 52, 8, 63, 5, 65, 8, 56, 11, 51, 18]),
    ]),
    GuideStep(
        'Stagger rows of tiny seeds. Shorten each row as you approach the tip.',
        [
          for (int j = 0; j < 5; j++)
            for (int i = 0; i < 7 - j; i++)
              _oval(22 + 4.5 * j + 9.0 * i, 44 + 9.0 * j + (i % 2) * 2, 1, 1.8),
          _detail([22, 37, 20, 46, 23, 54]),
        ]),
  ]),
  DrawingGuide('Tulip', '🌸', [
    GuideStep(
        'Sketch an upright cup. Let the stem lean gently toward the flower.', [
      _helpOval(48, 28, 21, 23),
      _axis([49, 51, 44, 71, 46, 94])
    ]),
    GuideStep(
        'Draw two overlapping petals. Start both at the base of the cup.', [
      _curve([48, 52, 32, 46, 25, 30, 28, 10, 39, 14, 46, 22]),
      _curve([48, 52, 42, 38, 46, 22, 62, 9, 70, 19, 65, 41, 55, 50, 48, 52]),
      _curve([35, 13, 45, 6, 55, 12]),
      _curve([44, 42, 57, 26, 69, 20]),
    ]),
    GuideStep(
        'Draw a narrow stem. Sweep two pointed leaves out from its base.', [
      _pairStem(46),
      _pairStem(50),
      _curve([44, 92, 27, 78, 14, 51, 33, 63, 43, 83]),
      _curve([49, 87, 61, 68, 86, 56, 70, 81, 49, 94]),
    ]),
    GuideStep(
        'Follow the curves with fine veins from the base toward each tip.', [
      _detail([44, 89, 29, 70, 18, 56]),
      _detail([51, 89, 65, 73, 81, 60]),
      _detail([42, 48, 32, 30, 31, 15]),
      _detail([50, 48, 56, 36, 66, 24]),
    ]),
  ]),
  DrawingGuide(
      'Rose',
      '🌸',
      [
        GuideStep(
            'Mark the flower with an oval. Place a small circle just above its center.',
            [_helpOval(50, 34, 34, 27), _helpCircle(49, 27, 10)]),
        GuideStep(
            'Curl a spiral in the middle. Wrap it with two overlapping petals.',
            [
              _curve([
                49,
                27,
                53,
                26,
                51,
                23,
                43,
                24,
                42,
                29,
                51,
                33,
                60,
                30,
                59,
                21,
                48,
                18,
                37,
                22,
                33,
                32,
                39,
                39
              ]),
              _curve([35, 36, 48, 42, 63, 36, 70, 22, 62, 15, 50, 18]),
              _curve([33, 31, 24, 17, 36, 11, 53, 12, 61, 15]),
            ]),
        GuideStep(
            'Broaden the outer petals. Fold the front petal across the base.', [
          _curve([25, 18, 14, 24, 17, 39, 30, 46, 43, 43, 51, 42]),
          _curve([68, 20, 81, 21, 87, 36, 78, 45, 66, 46]),
          _loop([21, 43, 38, 48, 58, 40, 76, 43, 68, 56, 48, 62, 30, 57]),
        ]),
        GuideStep(
            'Add a curved stem, two pointed leaves and light creases on the petals.',
            [
              _curve([50, 62, 47, 78, 45, 96]),
              _curve([54, 62, 51, 78, 49, 96]),
              _leaf(const Offset(46, 84), const Offset(12, 68), 17),
              _leaf(const Offset(50, 88), const Offset(83, 66), 18),
              _detail([15, 69, 30, 75, 46, 84]),
              _detail([81, 68, 66, 77, 50, 88]),
              _detail([29, 49, 43, 53, 64, 45]),
            ]),
      ],
      level: 2),
  DrawingGuide(
      'Hibiscus',
      '🌸',
      [
        GuideStep(
            'Mark a center and five rays. Leave space below for leaves.', [
          _helpCircle(49, 43, 37),
          for (int i = 0; i < 5; i++)
            _helpLine([
              const Offset(49, 43),
              const Offset(49, 43) +
                  Offset.fromDirection(i * 2 * math.pi / 5 - .65, 34)
            ])
        ]),
        GuideStep(
            'Fan five petals out from the center. Give each rim a gentle wave.',
            [
              for (int i = 0; i < 5; i++) _hibiscusPetal(i),
            ]),
        GuideStep(
            'Curve the pollen stalk up to the right. Cluster little dots at its tip.',
            [
              _curve([49, 43, 59, 32, 73, 16]),
              _curve([52, 43, 62, 32, 75, 17]),
              for (int i = 0; i < 6; i++)
                _circle(65 + i * 2.0, 21 - i * 1.7 + (i % 2) * 5, 1.6),
            ]),
        GuideStep(
            'Tuck two leaves under the petals. Add fine veins radiating from the throat.',
            [
              _curve([34, 66, 19, 70, 9, 90, 30, 83, 42, 76]),
              _curve([57, 76, 72, 82, 85, 91, 81, 74, 69, 66]),
              for (int i = 0; i < 5; i++)
                _fine([
                  const Offset(49, 43),
                  const Offset(49, 43) +
                      Offset.fromDirection(i * 2 * math.pi / 5 - .35, 23)
                ]),
            ]),
      ],
      level: 2),
  DrawingGuide(
      'Pineapple',
      '🍎',
      [
        GuideStep(
            'Block in an oval fruit with a tall triangle above it for the crown.',
            [
              _helpOval(50, 64, 25, 31),
              _axis([28, 42, 50, 5, 72, 42])
            ]),
        GuideStep(
            'Round the base and shoulders. Draw pointed leaves bending away from the center.',
            [
              _loop([
                49,
                36,
                69,
                44,
                75,
                69,
                68,
                88,
                49,
                94,
                30,
                87,
                25,
                64,
                33,
                44
              ]),
              ..._pair(_curve([
                50,
                36,
                36,
                26,
                21,
                27,
                33,
                21,
                41,
                24,
                32,
                12,
                45,
                20,
                50,
                36
              ])),
              _curve([44, 20, 48, 6, 55, 19]),
            ]),
        GuideStep(
            'Cross two sets of slanted lines to make a diamond pattern.', [
          for (int i = 1; i < 5; i++) ..._pair(_fruitChord(i)),
        ]),
        GuideStep(
            'Add a small raised scale inside each diamond and veins in the leaves.',
            [
              for (final y in [48.0, 64.0, 80.0])
                for (final x in [38.0, 54.0])
                  _detail([x, y, x + 4, y - 3, x + 8, y]),
              ..._pair(_detail([30, 24, 41, 28, 48, 35])),
            ]),
      ],
      level: 2),
];

GuideShape _pairStem(double x) => _curve([x, 52, x - 3, 74, x - 1, 94]);
GuideShape _hibiscusPetal(int i) {
  const c = Offset(49, 43);
  final angle = i * math.pi * 2 / 5 - .35;
  Offset p(double a, double r) => c + Offset.fromDirection(angle + a, r);
  return _smooth([
    c,
    p(-.57, 23),
    p(-.42, 34),
    p(-.16, 36),
    p(.04, 34),
    p(.33, 37),
    p(.54, 30),
    p(.57, 22),
    c
  ]);
}

GuideShape _fruitChord(int i) {
  final d = (i - 2.5) * .38;
  final a = math.acos(d);
  Offset p(double t) => Offset(50 + 24 * math.cos(t), 65 + 28 * math.sin(t));
  return _line([p(a - .8), p(-a - .8)]);
}

final _thingsPictures = [
  DrawingGuide('Balloon', '✏️', [
    GuideStep('Sketch a circle and a short center line for the basket.', [
      _helpCircle(50, 36, 32),
      _axis([50, 62, 50, 94])
    ]),
    GuideStep(
        'Sweep both sides down to a narrow mouth. Join them with a collar.', [
      _curve([
        42,
        72,
        32,
        60,
        18,
        39,
        21,
        20,
        34,
        9,
        50,
        6,
        66,
        9,
        79,
        20,
        82,
        39,
        68,
        60,
        58,
        72
      ]),
      _round(41, 71, 59, 75, 1),
    ]),
    GuideStep(
        'Bend each panel from the crown to the collar. Keep the middle seam straight.',
        [
          _edge([50, 6, 50, 71]),
          for (final x in [26.0, 37.0])
            ..._pair(_curve(
                [50, 6, x + 5, 14, x, 33, x + 5, 54, 50 - (50 - x) * .27, 71])),
        ]),
    GuideStep(
        'Hang the basket from two ropes. Draw a woven band along the rim.', [
      ..._pair(_edge([43, 75, 45, 83])),
      _round(43, 83, 57, 94, 2),
      _detail([43, 86, 57, 86]),
      for (double x = 46; x <= 54; x += 4) _detail([x, 86, x, 93]),
    ]),
  ]),
  DrawingGuide('Cake', '⭐', [
    GuideStep('Stack three light ovals. Make each one wider than the last.', [
      for (int i = 0; i < 3; i++) _helpOval(50, 32 + i * 20.0, 24 + i * 7.0, 5),
    ]),
    GuideStep(
        'Drop straight sides from each rim and curve the base to match.', [
      _oval(50, 32, 24, 5),
      for (int i = 0; i < 3; i++) ...[
        if (i > 0)
          ..._pair(_curve([
            19 - i * 7.0 + 7,
            32 + i * 20.0,
            22 - i * 7.0 + 7,
            29 + i * 20.0,
            26 - (i - 1) * 7.0,
            28 + i * 20.0
          ])),
        _cakeTier(24 + i * 7.0, 32 + i * 20.0),
      ],
    ]),
    GuideStep('Stand three candles on top and pinch the flames to a point.', [
      for (final x in [37.0, 50.0, 63.0]) ...[
        _rect(x - 1.8, 17, x + 1.8, 32),
        _leaf(Offset(x, 17), Offset(x, 7), 5),
      ],
    ]),
    GuideStep(
        'Drape scalloped frosting across each tier. Add stripes on the candles.',
        [
          for (int i = 0; i < 3; i++)
            _fine([
              for (int k = 0; k <= 12; k++)
                Offset(50 + (k - 6) * (24 + i * 7) / 6,
                    37 + i * 20.0 + (k % 2) * 3)
            ]),
          for (final x in [37.0, 50.0, 63.0])
            for (final y in [22.0, 27.0]) _detail([x - 1.8, y, x + 1.8, y - 2]),
        ]),
  ]),
  DrawingGuide(
      'Castle',
      '🏠',
      [
        GuideStep(
            'Mark the middle tower and two shorter towers on a common baseline.',
            [
              _axis([7, 89, 93, 89]),
              _axis([50, 8, 50, 88]),
              ..._pair(_axis([18, 32, 18, 88])),
            ]),
        GuideStep(
            'Use long upright walls and pointed roofs. Make the tallest roof first.',
            [
              _edge([36, 61, 36, 29, 64, 29, 64, 61]),
              _edge([33, 29, 50, 11, 67, 29, 33, 29]),
              ..._pair(_rect(9, 48, 27, 89)),
              ..._pair(_edge([6, 48, 18, 31, 30, 48, 6, 48])),
            ]),
        GuideStep(
            'Join the towers with a stepped wall. Arch the doorway above the path.',
            [
              _edge([27, 89, 73, 89]),
              _edge([
                27,
                61,
                33,
                61,
                33,
                56,
                40,
                56,
                40,
                61,
                47,
                61,
                47,
                56,
                54,
                56,
                54,
                61,
                61,
                61,
                61,
                56,
                68,
                56,
                68,
                61,
                73,
                61
              ]),
              _edge([41, 89, 41, 77]),
              _arc(50, 77, 9, math.pi, math.pi),
              _edge([59, 77, 59, 89]),
            ]),
        GuideStep(
            'Add a flag and narrow windows. Divide the gate into planks.', [
          _edge([50, 11, 50, 4, 64, 7, 50, 10]),
          ..._pair(_rect(16, 56, 20, 65)),
          ..._pair(_rect(41, 37, 45, 46)),
          for (final x in [45.0, 50.0, 55.0]) _detail([x, 70, x, 89]),
          for (final y in [72.0, 79.0]) ..._pair(_detail([10, y, 26, y])),
        ]),
      ],
      level: 2),
];

GuideShape _cakeTier(double r, double y) => _curve([
      50 - r,
      y,
      50 - r,
      y + 13,
      50 - r * .7,
      y + 17,
      50,
      y + 18,
      50 + r * .7,
      y + 17,
      50 + r,
      y + 13,
      50 + r,
      y
    ]);

final _waterPictures = [
  DrawingGuide('Shell', '🌊', [
    GuideStep(
        'Mark a hinge near the bottom. Fan five light spokes up from it.', [
      for (int i = -2; i <= 2; i++)
        _helpLine(
            [const Offset(50, 86), Offset(50 + i * 21.0, 12 + i * i * 10.0)])
    ]),
    GuideStep('Draw a scalloped rim. Make the center arch the highest.', [
      _curve([
        7,
        56,
        6,
        44,
        13,
        39,
        14,
        29,
        23,
        25,
        29,
        16,
        40,
        15,
        50,
        10,
        60,
        15,
        71,
        16,
        77,
        25,
        86,
        29,
        87,
        39,
        94,
        44,
        93,
        56
      ]),
      ..._pair(_curve([7, 56, 12, 65, 30, 71, 46, 86, 50, 88])),
    ]),
    GuideStep('Pull ribs from each dip in the rim to the same hinge.', [
      for (final (x, y) in [(13.0, 39.0), (23.0, 25.0), (40.0, 15.0)])
        ..._pair(_curve([x, y, (x + 50) / 2, 56, 50, 87])),
    ]),
    GuideStep(
        'Tuck a small flap under each side. Add thin growth lines beside the ribs.',
        [
          ..._pair(_curve([26, 70, 27, 84, 46, 86])),
          ..._pair(_detail([31, 22, 41, 55, 48, 77])),
          ..._pair(_detail([10, 50, 25, 58, 40, 75])),
        ]),
  ]),
  DrawingGuide(
      'Jellyfish',
      '🐟',
      [
        GuideStep(
            'Tilt a wide oval. Sketch a flowing line down from its center.', [
          _helpOval(51, 30, 32, 20, angle: .18),
          _axis([51, 33, 38, 60, 47, 94])
        ]),
        GuideStep(
            'Arch the bell over the oval. Give its lower edge a wavy skirt.', [
          _curve([17, 31, 25, 17, 45, 9, 68, 14, 82, 29, 83, 44]),
          _curve([
            17,
            31,
            23,
            37,
            31,
            33,
            40,
            39,
            48,
            36,
            55,
            42,
            65,
            40,
            75,
            46,
            83,
            44
          ]),
        ]),
        GuideStep(
            'Let the three ribbon arms drift in the same current. Vary their lengths.',
            [
              for (final x in [34.0, 51.0, 68.0])
                _curve([
                  x,
                  x * .2 + 29,
                  x - 3,
                  48,
                  x - 12,
                  63,
                  x - 6,
                  76,
                  x - 10,
                  92 - (x - 51).abs() * .5,
                  x - 1,
                  78,
                  x - 5,
                  64,
                  x + 2,
                  49,
                  x + 5,
                  x * .2 + 30
                ]),
            ]),
        GuideStep(
            'Pull thin feelers beyond the ribbons. Curve seams across the bell.',
            [
              _detail([25, 36, 20, 49, 8, 66, 15, 89]),
              _detail([74, 46, 78, 61, 91, 75, 86, 89]),
              _detail([45, 10, 34, 20, 31, 33]),
              _detail([47, 10, 60, 21, 65, 40]),
            ]),
      ],
      level: 2),
  DrawingGuide(
      'Seahorse',
      '🐟',
      [
        GuideStep(
            'Start with a small tilted head and a long S curve for the spine.',
            [
              _helpOval(48, 22, 14, 12),
              _axis([52, 17, 62, 34, 47, 56, 63, 79, 49, 91])
            ]),
        GuideStep(
            'Extend a tube for the snout. Sweep the throat into a round belly.',
            [
              _curve([
                57,
                15,
                47,
                9,
                37,
                16,
                33,
                24,
                18,
                32,
                20,
                36,
                36,
                31,
                46,
                30,
                37,
                48,
                36,
                60,
                48,
                71,
                53,
                77
              ]),
              _dot(42, 20, 1.9),
              _shine(42, 19.5, .6),
            ]),
        GuideStep(
            'Arch the back. Coil the tail inward, then trace the inside of the curl.',
            [
              _curve([
                57,
                15,
                65,
                26,
                64,
                37,
                59,
                54,
                66,
                72,
                63,
                86,
                50,
                93,
                37,
                87,
                35,
                78,
                42,
                73,
                48,
                77,
                46,
                82
              ]),
              _curve([46, 82, 43, 79, 41, 83, 49, 87, 55, 83, 53, 77]),
            ]),
        GuideStep(
            'Add a fan fin, a ridged crest and curved bands around the belly.',
            [
              _curve([62, 43, 77, 38, 79, 51, 61, 58]),
              _edge([46, 10, 51, 5, 54, 12, 62, 8, 61, 20, 70, 17, 65, 27]),
              for (int i = 0; i < 5; i++)
                _detail([
                  38.0 + (i - 2) * (i - 2),
                  40 + i * 6.0,
                  49,
                  43 + i * 6.0,
                  60,
                  40 + i * 6.0
                ]),
              _detail([62, 49, 77, 44]),
              _detail([61, 53, 78, 49]),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Crab',
      '🐟',
      [
        GuideStep('Place a broad oval between two smaller claw ovals.', [
          _helpOval(50, 53, 27, 15),
          ..._pair(_helpOval(24, 21, 15, 7, angle: -.5))
        ]),
        GuideStep(
            'Taper the shell toward the bottom. Add eyes on short stalks.', [
          _loop([
            24,
            50,
            37,
            41,
            50,
            38,
            63,
            41,
            76,
            50,
            64,
            62,
            55,
            68,
            45,
            68,
            36,
            62
          ]),
          ..._pair(_edge([43, 39, 40, 34])),
          ..._pair(_dot(40, 33, 1.8)),
        ]),
        GuideStep(
            'Bend each arm up to an open pincer. Leave a gap between the tips.',
            [
              ..._pair(_curve([
                29,
                46,
                14,
                32,
                21,
                19,
                33,
                12,
                45,
                14,
                38,
                16,
                29,
                23,
                42,
                21,
                32,
                28,
                22,
                31,
                34,
                43
              ])),
            ]),
        GuideStep(
            'Draw four pairs of jointed legs. Add a crease at each claw.', [
          for (int i = 0; i < 4; i++)
            ..._pair(_curve([
              25 + i * 5.0,
              51 + i * 5.0,
              11 + i * 7.0,
              43 + i * 9.0,
              6 + i * 7.0,
              53 + i * 10.0,
              10 + i * 7.0,
              61 + i * 10.0,
              11 + i * 7.0,
              51 + i * 9.0,
              28 + i * 5.0,
              55 + i * 4.0
            ])),
          ..._pair(_detail([20, 21, 26, 24, 28, 30])),
          ..._pair(_detail([32, 51, 43, 53, 47, 60])),
        ]),
      ],
      level: 3),
];

final _wildlifePictures = [
  DrawingGuide(
      'Dolphin',
      '🐟',
      [
        GuideStep(
            'Sweep a light arch from the tail to the snout. Mark the chest with an oval.',
            [
              _axis([15, 79, 30, 38, 61, 21, 91, 35]),
              _helpOval(50, 38, 24, 13, angle: -.55)
            ]),
        GuideStep(
            'Round the forehead and taper the body to a narrow tail. Pinch the beak at the tip.',
            [
              _curve([
                13,
                76,
                21,
                52,
                41,
                31,
                61,
                21,
                78,
                22,
                86,
                29,
                95,
                35,
                84,
                36,
                73,
                34,
                62,
                41
              ]),
              _curve([48, 48, 34, 55, 23, 67, 17, 77]),
            ]),
        GuideStep(
            'Bend the dorsal fin back. Add a long flipper and two curved tail lobes.',
            [
              _curve([34, 37, 32, 25, 23, 20, 44, 20, 53, 24]),
              _curve([59, 36, 48, 44, 41, 57, 53, 52, 62, 41]),
              _curve([13, 76, 5, 83, 4, 92, 15, 84, 29, 90, 24, 81, 17, 77]),
            ]),
        GuideStep(
            'Place a small eye above the beak. Trace the lighter line along the belly.',
            [
              _dot(76, 28, 1.5),
              _shine(76, 28, .45),
              _detail([80, 32, 86, 33, 93, 35]),
              _detail([19, 67, 34, 49, 50, 41]),
              _detail([61, 35, 67, 31, 73, 29]),
            ]),
      ],
      level: 2),
  DrawingGuide(
      'Snail',
      '🌳',
      [
        GuideStep('Sketch a round shell above a long low baseline.', [
          _helpCircle(40, 49, 28),
          _axis([5, 80, 83, 80])
        ]),
        GuideStep(
            'Turn a small curl into a spiral. Let the last turn open on the right.',
            [
              _curve([
                21,
                48,
                25,
                48,
                24,
                44,
                19,
                43,
                16,
                50,
                20,
                56,
                30,
                56,
                35,
                44,
                27,
                36,
                16,
                37,
                11,
                52,
                19,
                66,
                35,
                67,
                42,
                51,
                35,
                31,
                19,
                31
              ]),
              _curve([11, 49, 18, 31, 36, 20, 57, 25, 68, 41, 73, 58, 35, 67]),
            ]),
        GuideStep(
            'Slip a long foot under the shell. Lift the head and add two feelers.',
            [
              _curve([
                17,
                64,
                5,
                75,
                13,
                79,
                65,
                79,
                83,
                68,
                89,
                55,
                84,
                48,
                78,
                55,
                71,
                59
              ]),
              _edge([80, 51, 87, 32]),
              _edge([88, 55, 95, 41]),
              _dot(87, 32, 1.7),
              _dot(95, 41, 1.7),
            ]),
        GuideStep(
            'Echo the shell spiral with curved ridges. Draw a thin fold along the foot.',
            [
              for (int i = 0; i < 4; i++)
                _detail([
                  41.0 + i,
                  40 + 6.0 * i,
                  51.0 + 2 * i,
                  31 + 7.0 * i,
                  62.0 + 2 * i,
                  31 + 7.0 * i
                ]),
              _detail([14, 75, 55, 75, 74, 69, 82, 60]),
            ]),
      ],
      level: 2),
  DrawingGuide(
      'Bee',
      '🐝',
      [
        GuideStep(
            'Line up a tilted oval, a circle and a smaller oval for the head.',
            [
              _helpOval(32, 63, 23, 11, angle: -.67),
              _helpCircle(54, 46, 13),
              _helpOval(72, 45, 7, 10, angle: -.3)
            ]),
        GuideStep(
            'Taper the striped abdomen to a point. Round the chest and head.', [
          _curve([40, 48, 25, 51, 13, 67, 10, 81, 27, 76, 43, 63, 49, 58]),
          _curve([41, 48, 48, 35, 61, 34, 67, 44, 65, 55, 53, 60, 40, 52]),
          _loop([66, 42, 71, 35, 79, 45, 77, 54, 68, 52]),
          _oval(73, 44, 2.5, 5, angle: -.3),
          for (int i = 0; i < 3; i++)
            _curve([
              17 + i * 7.0,
              61 - i * 5.0,
              22 + i * 7.0,
              70 - i * 5.0,
              27 + i * 7.0,
              76 - i * 5.0
            ]),
        ]),
        GuideStep(
            'Stretch two wings toward the left. Bend the antennae forward.', [
          _curve([51, 43, 28, 26, 5, 29, 15, 43, 31, 45, 51, 43]),
          _curve([24, 25, 15, 13, 29, 12, 43, 21, 53, 34]),
          _curve([78, 41, 85, 36, 94, 41]),
          _curve([78, 42, 87, 41, 92, 50]),
        ]),
        GuideStep(
            'Bend the legs at sharp angles. Carry thin veins into each wing.', [
          _edge([48, 56, 40, 66, 34, 80, 25, 90]),
          _edge([55, 60, 49, 76, 41, 86]),
          _edge([62, 57, 67, 68, 64, 76]),
          _detail([9, 30, 30, 34, 49, 43]),
          _detail([20, 14, 33, 19, 48, 33]),
        ]),
      ],
      level: 2),
  DrawingGuide(
      'Dinosaur',
      '🐾',
      [
        GuideStep(
            'Place an oval body low on the page. Sweep a long neck up to the left.',
            [
              _helpOval(44, 56, 23, 15),
              _axis([33, 53, 23, 34, 17, 11, 8, 10])
            ]),
        GuideStep(
            'Curve around the small head and down the back. Draw the tapering tail.',
            [
              _curve([
                26,
                55,
                20,
                41,
                16,
                20,
                13,
                15,
                5,
                14,
                10,
                8,
                17,
                9,
                23,
                20,
                32,
                38,
                54,
                43,
                76,
                60,
                91,
                65,
                96,
                71,
                80,
                67,
                63,
                65
              ]),
              _curve([27, 59, 36, 67, 54, 69]),
            ]),
        GuideStep('Give the dinosaur four sturdy legs with broad flat feet.', [
          _curve([32, 57, 34, 72, 31, 88, 40, 88, 40, 76, 42, 60]),
          _curve([55, 55, 54, 70, 62, 87, 72, 87, 64, 70, 63, 59]),
          _edge([26, 54, 20, 73, 13, 84, 22, 84, 32, 65]),
          _edge([45, 69, 46, 85, 53, 85, 52, 69]),
        ]),
        GuideStep(
            'Add a tiny eye and mouth. Follow the neck with one fine line and mark the toes.',
            [
              _dot(12, 11, 1),
              _detail([6, 14, 11, 13, 14, 14]),
              _detail([17, 14, 24, 36, 32, 48]),
              for (final x in [32.0, 35.0, 38.0, 63.0, 66.0, 69.0])
                _arc(x, 87, 1.3, math.pi, math.pi),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Elephant',
      '🐾',
      [
        GuideStep(
            'Place the large body oval behind the smaller head. Mark the lifted trunk.',
            [
              _helpOval(41, 53, 29, 22),
              _helpCircle(66, 32, 18),
              _axis([77, 42, 90, 30, 83, 10])
            ]),
        GuideStep(
            'Round the back. Draw the forehead into the trunk and return along its underside.',
            [
              _curve([14, 65, 14, 47, 23, 35, 42, 31]),
              _curve([
                48,
                21,
                61,
                14,
                74,
                19,
                80,
                32,
                85,
                26,
                81,
                10,
                87,
                8,
                94,
                28,
                89,
                40,
                77,
                44,
                68,
                51,
                58,
                48
              ]),
              _curve([28, 67, 41, 72, 56, 68]),
            ]),
        GuideStep(
            'Fold a large ear over the shoulder. Draw two near legs and two shorter far legs.',
            [
              _loop([59, 26, 43, 20, 29, 34, 39, 46, 53, 50, 59, 43]),
              _curve([14, 63, 11, 86, 24, 88, 30, 60]),
              _curve([54, 55, 51, 88, 65, 88, 66, 51]),
              _edge([32, 69, 31, 83, 42, 83, 42, 72]),
              _edge([67, 53, 76, 83, 68, 83, 65, 71]),
            ]),
        GuideStep(
            'Place the eye beside the ear. Draw the tusk, tail and short folds across the trunk.',
            [
              _dot(69, 31, 1.6),
              _curve([72, 41, 83, 50, 77, 42]),
              _curve([15, 45, 7, 63, 5, 73]),
              _detail([35, 32, 45, 25, 53, 30]),
              _detail([83, 19, 89, 17]),
              _detail([85, 25, 92, 23]),
              for (final x in [15.0, 20.0, 55.0, 60.0])
                _arc(x, 87, 2, math.pi, math.pi),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Owl',
      '🐾',
      [
        GuideStep(
            'Balance a round head on a leaning oval. Mark a branch below.', [
          _helpCircle(54, 27, 21),
          _helpOval(47, 57, 24, 28, angle: .35),
          _axis([6, 91, 91, 75])
        ]),
        GuideStep(
            'Round the crown. Curve down the breast and fold a wing against the side.',
            [
              _curve([
                34,
                36,
                35,
                17,
                51,
                7,
                71,
                13,
                77,
                29,
                69,
                41,
                49,
                46,
                34,
                36
              ]),
              _curve([68, 42, 67, 61, 58, 76, 38, 80, 28, 75]),
              _loop([33, 36, 21, 51, 12, 81, 33, 72, 48, 52, 47, 43]),
              _edge([18, 80, 14, 95, 29, 87, 33, 73]),
            ]),
        GuideStep(
            'Nest two pairs of circles inside the face. Point the beak down between them.',
            [
              for (final x in [46.0, 64.0]) ...[
                _circle(x, 26, 8),
                _circle(x, 26, 5),
                _dot(x, 26, 3),
                _shine(x + 1, 25, 1)
              ],
              _edge([52, 33, 55, 39, 58, 33]),
              _edge([7, 89, 89, 74, 93, 78, 7, 94]),
            ]),
        GuideStep(
            'Layer scalloped feathers and curl the claws over the branch.', [
          for (int i = 0; i < 3; i++)
            for (int j = 0; j < 3; j++)
              _arc(29.0 + i * 6 - j * 4, 48 + j * 8.0, 3, 0, math.pi),
          for (final x in [40.0, 44.0, 52.0, 56.0])
            _detail([x, 78, x + 1, 82, x, 86]),
          _detail([42, 15, 54, 18, 67, 15]),
        ]),
      ],
      level: 3),
];

final _portraitPictures = [
  DrawingGuide(
      'Red panda',
      '🐾',
      [
        GuideStep(
            'Place the round face above the right shoulder. Mark an oval rump and a wide tail.',
            [
              _helpOval(66, 24, 22, 17),
              _helpOval(41, 53, 29, 24),
              _axis([10, 64, 35, 83, 78, 84]),
            ]),
        GuideStep(
            'Round the cheeks and ears. Sweep the back down into the thick curled tail.',
            [
              _loop([
                44,
                27,
                52,
                14,
                67,
                11,
                84,
                16,
                89,
                30,
                80,
                39,
                63,
                42,
                48,
                37
              ]),
              _curve([46, 23, 44, 8, 51, 6, 59, 13]),
              _curve([72, 12, 83, 5, 90, 8, 87, 22]),
              _curve([
                44,
                29,
                22,
                37,
                10,
                57,
                12,
                75,
                29,
                89,
                66,
                94,
                81,
                88,
                80,
                78,
                51,
                74,
                28,
                69,
                14,
                61
              ]),
            ]),
        GuideStep(
            'Draw the seated haunch and two narrow front legs. Round the toes.',
            [
              _curve([26, 68, 24, 56, 35, 47, 48, 55, 49, 68, 55, 73]),
              _curve([49, 42, 53, 57, 59, 68, 55, 74, 69, 75, 63, 67, 63, 52]),
              _curve([79, 40, 73, 65, 77, 74, 68, 74]),
              _dot(58, 26, 1.9),
              _dot(76, 26, 1.9),
              _oval(67, 33, 3, 2),
            ]),
        GuideStep(
            'Follow the tail with curved stripes. Frame the eyes and taper the whiskers.',
            [
              for (int i = 0; i < 5; i++)
                _curve([
                  25 + i * 11.0,
                  68 + math.min(i * 2.0, 7),
                  21 + i * 11.0,
                  77 + i * 1.5,
                  25 + i * 11.0,
                  87 + math.min(i * 2.0, 6)
                ]),
              _detail([50, 33, 57, 22, 64, 29]),
              _detail([70, 29, 76, 22, 84, 33]),
              _detail([59, 34, 51, 35, 43, 40]),
              _detail([75, 34, 86, 35, 94, 39]),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Horse',
      '🐾',
      [
        GuideStep(
            'Place the shoulder and hip side by side. Angle a small oval above them for the head.',
            [
              _helpOval(49, 44, 26, 14),
              _helpOval(79, 22, 11, 6, angle: .84),
              _axis([70, 46, 77, 16]),
            ]),
        GuideStep(
            'Sweep from the rump to the ears. Taper the muzzle and arch the neck toward the chest.',
            [
              _curve([24, 54, 22, 40, 31, 32, 52, 32, 64, 28, 74, 16]),
              _edge([74, 16, 76, 8, 78, 14, 83, 9, 82, 17]),
              _curve([82, 17, 86, 22, 93, 32, 89, 36, 78, 29, 74, 25]),
              _curve([78, 29, 74, 40, 72, 51, 67, 55]),
              _curve([36, 51, 46, 56, 60, 57]),
              _dot(82, 22, 1.2),
              _dot(89, 32, 1),
            ]),
        GuideStep(
            'Bend the four legs at the joints. Lift one forefoot and flatten the other hooves.',
            [
              _edge([
                24,
                52,
                20,
                65,
                11,
                84,
                9,
                89,
                16,
                89,
                17,
                84,
                27,
                68,
                36,
                52
              ]),
              _edge([
                40,
                54,
                35,
                67,
                46,
                83,
                49,
                88,
                55,
                88,
                52,
                82,
                41,
                67,
                46,
                56
              ]),
              _edge([59, 49, 60, 59, 56, 79, 58, 89, 66, 89, 61, 81, 67, 53]),
              _edge([
                71,
                49,
                82,
                58,
                90,
                75,
                87,
                81,
                84,
                75,
                84,
                71,
                79,
                62,
                66,
                55
              ]),
            ]),
        GuideStep(
            'Pull long strands away from the neck and tail. Add short lines above the hooves.',
            [
              _curve([74, 14, 63, 13, 47, 22, 62, 20, 44, 29, 54, 32]),
              _curve([29, 33, 18, 32, 5, 45, 14, 43, 5, 64, 14, 59, 22, 39]),
              _detail([72, 16, 60, 24, 50, 28]),
              _detail([24, 35, 16, 42, 10, 57]),
              _detail([11, 84, 17, 85]),
              _detail([58, 85, 63, 84]),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Hummingbird',
      '🐾',
      [
        GuideStep(
            'Tilt a narrow oval up to a small head. Mark the wings with two long rays.',
            [
              _helpOval(50, 55, 22, 10, angle: -.77),
              _helpCircle(69, 35, 8),
              _axis([7, 15, 55, 43, 30, 7]),
            ]),
        GuideStep(
            'Draw the long beak and throat. Sweep the belly down to the pointed tail.',
            [
              _curve([
                54,
                43,
                65,
                30,
                72,
                29,
                78,
                32,
                95,
                33,
                78,
                35,
                71,
                42,
                64,
                57,
                51,
                66,
                32,
                73,
                37,
                58
              ]),
              _dot(70, 34, 1.5),
              _curve([35, 69, 18, 92, 28, 90, 39, 83, 45, 69]),
            ]),
        GuideStep(
            'Lift both wings above the shoulder. Let the nearer one spread like a fan.',
            [
              _curve([56, 48, 39, 30, 8, 14, 15, 35, 29, 54, 39, 56, 51, 47]),
              _curve([36, 28, 27, 8, 41, 14, 56, 42]),
            ]),
        GuideStep(
            'Fan the long feathers toward the wing tips. Add short arcs on the throat.',
            [
              for (int i = 0; i < 5; i++)
                _detail([
                  45,
                  40 + i * 1.5,
                  25 + i * 2.0,
                  29 + i * 5.0,
                  10 + i * 4.0,
                  21 + i * 7.0
                ]),
              _detail([31, 16, 42, 26, 51, 39]),
              _detail([23, 91, 36, 73]),
              for (int i = 0; i < 3; i++) _arc(58 + i * 4.0, 43, 2, 0, math.pi),
            ]),
      ],
      level: 3),
  DrawingGuide(
      'Eagle',
      '🐾',
      [
        GuideStep(
            'Mark a diagonal from wingtip to wingtip. Set the head above the tilted body.',
            [
              _axis([7, 7, 49, 52, 95, 84]),
              _helpOval(51, 59, 22, 10, angle: -.65),
              _helpOval(68, 47, 9, 6),
            ]),
        GuideStep(
            'Draw a hooked beak. Curve the breast back toward a broad, fanned tail.',
            [
              _curve([
                54,
                45,
                70,
                40,
                76,
                44,
                81,
                46,
                81,
                51,
                78,
                48,
                71,
                50,
                65,
                58,
                51,
                70,
                38,
                76
              ]),
              _dot(72, 44, 1.3),
              _edge([57, 51, 54, 57, 60, 54, 56, 60, 63, 57]),
              _curve([32, 63, 10, 72, 12, 81, 24, 91, 35, 88, 43, 74]),
            ]),
        GuideStep(
            'Stretch one wing high and one low. Curve the trailing edges back to the body.',
            [
              _curve([
                55,
                45,
                41,
                34,
                20,
                7,
                21,
                17,
                7,
                10,
                12,
                22,
                5,
                19,
                12,
                38,
                27,
                58,
                38,
                66,
                44,
                60
              ]),
              _curve([
                65,
                58,
                78,
                67,
                94,
                71,
                85,
                76,
                96,
                81,
                86,
                83,
                93,
                92,
                70,
                88,
                50,
                71
              ]),
            ]),
        GuideStep(
            'Group the flight feathers into long fans. Add smaller overlapping arcs at the shoulders.',
            [
              for (int i = 0; i < 6; i++)
                _detail([
                  26 + i * 3.0,
                  31 + i * 4.0,
                  16 + i * 3.0,
                  29 + i * 5.0,
                  8 + i * 4.0,
                  26 + i * 7.0
                ]),
              for (int i = 0; i < 5; i++)
                _detail([
                  58 + i * 4.0,
                  67 + i * 2.0,
                  60 + i * 5.0,
                  76 + i * 1.5,
                  63 + i * 6.0,
                  84 + i * 1.5
                ]),
              for (int i = 0; i < 4; i++)
                _detail(
                    [34 + i * 2.0, 68 + i * 1.5, 13 + i * 6.0, 78 + i * 4.0]),
              for (int i = 0; i < 5; i++)
                _arc(27 + i * 3.0, 28 + i * 5.0, 3, .5, 3),
            ]),
      ],
      level: 3),
];
