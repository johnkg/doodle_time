part of 'guides.dart';

/// Each study reuses the previous skill in a more complex subject.
final pencilCourse = [
  _sphereStudy(),
  DrawingGuide.picture('Pear', '✏️', 1),
  _eyeStudy(),
  DrawingGuide.picture('Fox', '✏️', 3),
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
  "Rain scout": "Does the fringe sweep away from the eyes?",
  "Sky pilot": "Are both lenses the same size?",
  "Moon guardian": "Is the crescent centered above the face?",
  "Pocket droid": "Do the boots sit on one line?",
  "Forest sprite": "Do the spots fit the cap?",
  "Star wizard": "Does the brim curve above the eyes?",
  "Cocoa cup": "Is there space inside the handle?",
  "Berry cake": "Do the folds follow the sides?",
  "Lucky plant": "Do all three leaves meet?",
  'Tiger cub': 'Do the stripes curve around the body?',
  'Squirrel': 'Do the paws reach in opposite directions?',
  'Stag': 'Are the antlers balanced over the face?',
  'Flamingo': 'Does one foot lift clear of the ground?',
  'Toucan': 'Is the bill longer than the head?',
  'Bear': 'Do the feet support the wide body?',
  'Koala': 'Are both ears wider than the nose?',
  'Dragonfly': 'Do opposite wings meet at the same height?',
  'Kingfisher': 'Does the beak follow the dive?',
  'Daffodil': 'Can you see the trumpet in front of the petals?',
  'Water lily': 'Does the pad appear flat on the water?',
  'Orchid': 'Do the petal veins converge at the center?',
  'Magnolia': 'Which petals overlap the stem?',
  'Poppy': 'Do both stems bend naturally?',
  'Cactus pot': 'Is the pot wider at the rim?',
  'Cherries': 'Are the cherries hanging from one stem?',
  'Lemon': 'Are the wedges inside the rind?',
  'Pine cone': 'Do the rows overlap like roof tiles?',
  'Beach parasol': 'Does the pole reach the center of the canopy?',
  'Forest cabin': 'Do the log rows stay parallel?',
  'City skyline': 'Do the reflections sit below their buildings?',
  'Stone bridge': 'Does the arch leave space for the stream?',
  'Windmill': 'Do the sails meet at one axle?',
  'Cliff falls': 'Does the falling water meet the pool?',
  'Palm island': 'Do the palms lean in different directions?',
  'Snow village': 'Does the road narrow toward the cottages?',
  'Fuji garden': 'Do the roofs get wider toward the ground?',
  'Side braid': 'Do the two eyes sit level?',
  'Spectacles': 'Does the bridge join both lenses?',
  'High bun': 'Does the nose extend beyond the lips?',
  'Curls': 'Do the curls follow the shape of the head?',
  'Sun hat': 'Does the hat sit at a gentle angle?',
  'Ball cap': 'Does the curved visor follow the brows?',
  'Short bob': 'Do the hair ends follow the jaw?',
  'Profile': 'Can you follow the forehead to the nose?',
  'Wavy hair': 'Does the smile tilt with the eyes?',
  'Camera': 'Do the lens rings share one center?',
  'Teapot': 'Is the handle opposite the spout?',
  'Guitar': 'Do the strings line up with the neck?',
  'Tall ship': 'Which way is the wind blowing?',
  'Biplane': 'Are both wings angled the same way?',
  'Bicycle': 'Are the wheels the same size?',
  'Violin': 'Is the bridge centered between the strings?',
  'Hiking boot': 'Does the heel sit level with the toe?',
  'Lantern': 'Is the glass centered between the guards?',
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
    GuideStep('Connect the side marks with a round arch over the top.',
        [GuideShape(Path()..addArc(ball.getBounds(), math.pi, math.pi))]),
    GuideStep('Curve below the cross to close the circle.',
        [GuideShape(Path()..addArc(ball.getBounds(), 0, math.pi))]),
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
    ]),
    GuideStep('Deepen the shadow where the sphere touches the ground.', [
      _hatch(_unlit(ellipsePath(51, 75, 19, 3), ball), angle: -0.1, gap: 0.6),
    ]),
  ]);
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
        GuideStep('Lift a crease just above the upper lid.', [
          _smooth(const [
            Offset(14, 41),
            Offset(35, 23),
            Offset(58, 22),
            Offset(83, 36),
          ]),
        ]),
        GuideStep('Shade just beneath the upper lid.', [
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
