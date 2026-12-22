import 'package:flutter/material.dart';
import 'guides.dart';

// The white gaps between rows vary across the illustrated sheets.
const _sheets = [
  (
    'stages',
    ['Sphere', 'Pear', 'Peaks', 'Eye', 'Fox'],
    [0, 300, 606, 879, 1097, 1402],
    [0, 285, 560, 832, 1122]
  ),
  (
    'graphite/nature',
    ['Sun', 'Moon', 'Tree', 'Mushroom', 'Flower'],
    [0, 290, 555, 828, 1112, 1402],
    [0, 282, 562, 839, 1122]
  ),
  (
    'graphite/everyday',
    ['Snowman', 'Apple', 'House', 'Sailboat', 'Ice cream'],
    [0, 311, 579, 874, 1145, 1402],
    [0, 285, 552, 823, 1122]
  ),
  (
    'graphite/machines',
    ['Car', 'Train', 'Robot', 'Rocket', 'Fish'],
    [0, 262, 560, 850, 1174, 1402],
    [0, 280, 558, 838, 1122]
  ),
  (
    'graphite/wildlife',
    ['Bird', 'Turtle', 'Octopus', 'Butterfly', 'Penguin'],
    [0, 301, 555, 852, 1071, 1402],
    [0, 274, 548, 829, 1122]
  ),
  (
    'graphite/portraits',
    ['Cat', 'Bunny', 'Dog', 'Giraffe', 'Lion'],
    [0, 268, 563, 848, 1120, 1402],
    [0, 277, 548, 824, 1122]
  ),
];

class StudyArt extends StatelessWidget {
  const StudyArt(this.guide, {super.key, this.stage = 3});
  final DrawingGuide guide;
  final int stage;
  @override
  Widget build(BuildContext context) {
    final (asset, names, rows, cols) =
        _sheets.firstWhere((s) => s.$2.contains(guide.name));
    final row = names.indexOf(guide.name);
    final tile = Rect.fromLTRB(cols[stage].toDouble(), rows[row].toDouble(),
        cols[stage + 1].toDouble(), rows[row + 1].toDouble());
    return FittedBox(
        fit: BoxFit.contain,
        child: SizedBox.fromSize(
            size: tile.size,
            child: Stack(children: [
              Positioned(
                  left: -tile.left,
                  top: -tile.top,
                  width: 1122,
                  height: 1402,
                  child: Image.asset('assets/$asset.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: '${guide.name}, stage ${stage + 1}')),
            ])));
  }
}

// Each study ends with a question the learner can check against the drawing.
const graphiteLessons = {
  'Sun': [
    'Draw a straight horizon across a faint circle. Mark a path of light below it.',
    'Keep the arc above the horizon. Draw little zigzags on either side of the reflection.',
    'Shade around the sun with the side of your pencil. Leave a white strip across the water.',
    'Deepen the clouds and waves. Lift out thin lines along their tops with an eraser.',
    'Does the path of light lead back to the sun?'
  ],
  'Moon': [
    'Sketch a circle. Start a second curve just inside it, joining the two tips.',
    'Keep the two arcs that form the crescent. Erase the spare lines.',
    'Shade lightly and scatter round craters of different sizes.',
    'Darken the outer edge. Leave a thin bright rim on one side of each crater.',
    'Do the crater rims catch light on the same side?'
  ],
  'Tree': [
    'Sketch a trunk that forks upward. Overlap loose ovals for the leafy crown.',
    'Draw smaller branches and a bumpy outline. Leave gaps between the leaves.',
    'Make clusters of short marks. Shade under each cluster and along the trunk.',
    'Darken the forks. Follow the twists of the bark with long pencil strokes.',
    'Can you see sky between the branches?'
  ],
  'Mushroom': [
    'Draw a shallow oval with a dome above it. Flare the stalk at its base.',
    'Add uneven spots and a frill. Fan thin lines from the stalk to the rim.',
    'Shade around the spots. Make the underside darker than the top.',
    'Deepen the spaces between the gills. Add blades of grass around the stalk.',
    'Do the pale spots stand out from the cap?'
  ],
  'Flower': [
    'Draw a circle with pointed petals around it. Add a stem and two leaves.',
    'Slip more petals behind the first ones. Fill the center with tiny seeds.',
    'Shade from the base of each petal toward its tip. Follow the leaf veins.',
    'Darken the seed head and the overlaps. Leave bright edges on the petals.',
    'Which petals look closest to you?'
  ],
  'Snowman': [
    'Stack three shrinking circles. Add a tall hat and two twig arms.',
    'Shape a scarf around the neck. Add a carrot nose, eyes and buttons.',
    'Shade along one side of each snowball. Leave the centers pale.',
    'Press harder under the brim and scarf. Leave patches of snow on the hat.',
    'Does the hat cast a shadow on the face?'
  ],
  'Apple': [
    'Sketch a round fruit with a center line. Tilt a leaf beside the stem.',
    'Make a dip at the top and two soft bumps at the bottom. Add leaf veins.',
    'Curve your strokes around the apple. Save a white patch near the top left.',
    'Deepen the hollow around the stem and the shadow under the fruit. Lift out little specks.',
    'Where is the brightest spot on the skin?'
  ],
  'House': [
    'Draw a box with a peaked roof. Mark the door, windows and chimney.',
    'Add a porch roof, window frames and bushes. Keep the walls upright.',
    'Draw rows of roof tiles and stones. Shade under the roof and inside the windows.',
    'Deepen the doorway. Add climbing leaves, a path and soft chimney smoke.',
    'Do both windows sit at the same height?'
  ],
  'Sailboat': [
    'Place a tall mast above a shallow hull. Sketch a triangle on each side.',
    'Bow the sails slightly. Draw the cabin and a wavy waterline.',
    'Shade along the folds of the sails. Use flat strokes for the waves.',
    'Darken the hull and mast. Leave white foam where the bow meets the water.',
    'Can you see the wind filling the sails?'
  ],
  'Ice cream': [
    'Balance a round scoop on a long upside-down triangle.',
    'Draw a melting edge. Cross diagonal lines to make waffle diamonds.',
    'Shade inside the diamonds and under the drips. Keep the top bright.',
    'Deepen the little hollows in the scoop. Leave the waffle ridges pale.',
    'Does the scoop cast a shadow on the cone?'
  ],
  'Car': [
    'Sketch a low box with a smaller cabin above it. Mark wheels and round headlights.',
    'Round the corners. Add windows, doors and horizontal grille lines.',
    'Shade the tires and windows. Leave light bands along the hood.',
    'Darken the body around the reflections. Add a shadow beneath the wheels.',
    'Do the highlights follow the curves of the car?'
  ],
  'Train': [
    'Start with a circle and extend a tube behind it. Add a cab and wheels.',
    'Outline the chimney, headlamp and wheel rods. Draw rails beneath the wheels.',
    'Shade the boiler with curved strokes. Darken the gaps under the cab.',
    'Add bright metal edges and deep shadows. Build smoke from overlapping soft shapes.',
    'Do the rails get closer together in the distance?'
  ],
  'Robot': [
    'Stack two boxes on a center line. Add round shoulders, short legs and an antenna.',
    'Round the corners. Add matching eyes, claw hands and a chest dial.',
    'Shade along the edges of each metal part. Keep the middle lighter.',
    'Add tiny screw heads and dark seams. Leave narrow white streaks on the metal.',
    'Are the two hands at the same height?'
  ],
  'Rocket': [
    'Draw a tall tube with a pointed nose. Mark the fins and a round window.',
    'Curve the fins outward. Outline the engine and clouds below it.',
    'Shade the sides of the rocket. Keep a bright stripe down the body.',
    'Darken the window and fins. Shade around a white jet of flame.',
    'Does the flame look brighter than the smoke?'
  ],
  'Fish': [
    'Draw a sideways oval. Mark a small head and a wide, forked tail.',
    'Shape the mouth and gill. Draw fine rays spreading through the fins.',
    'Overlap small arcs like roof tiles. Shade the belly lightly.',
    'Deepen the shadows between scales and along the fins. Save a glint in the eye.',
    'Do the scales curve around the body?'
  ],
  'Bird': [
    'Balance a round head on a tilted oval. Mark a tail and two feet on a twig.',
    'Add a short beak and a folded wing. Curve the toes around the branch.',
    'Layer long feathers on the wing. Use softer strokes on the breast.',
    'Darken the eye, tail and branch. Leave light stripes across the wing.',
    'Do the claws wrap around the twig?'
  ],
  'Turtle': [
    'Tilt an oval for the shell. Add a smaller head and long paddle shapes.',
    'Divide the shell into plates. Outline the flippers and a small eye.',
    'Shade each plate toward its edges. Add a pattern of spots on the flippers.',
    'Deepen the shadow under the shell. Leave light seams between the plates.',
    'Does the shell look higher in the middle?'
  ],
  'Octopus': [
    'Start with an egg shape. Sweep eight curving arms away from its base.',
    'Taper each arm to a curl. Draw the eye and rows of small suckers.',
    'Shade the outer curves. Keep the rings of the suckers pale.',
    'Darken the overlaps and add tiny dots to the head. Keep a glint in the eye.',
    'Can you follow each arm to its tip?'
  ],
  'Butterfly': [
    'Draw a narrow body. Mirror two large upper wings and two smaller lower wings.',
    'Add antennae. Branch thin veins across the wings and mark spots near the edges.',
    'Shade from the body outward, keeping the middle of each wing light.',
    'Darken the borders around the white spots. Match the patterns on both sides.',
    'Do the left and right wings balance?'
  ],
  'Penguin': [
    'Stand a tall oval above two feet. Add a small head and pointed beak.',
    'Draw the curve of the white belly. Outline a long flipper on each side.',
    'Shade the head and back with short strokes. Leave the chest almost white.',
    'Darken the flipper and feet. Use pale curved strokes to round the belly.',
    'Can you see the flipper against the back?'
  ],
  'Cat': [
    'Draw a round head with triangular ears. Add a seated body, paws and curling tail.',
    'Align the eyes and center the little nose. Use tufts to outline the cheeks.',
    'Shade the sides of the face and legs. Keep the muzzle and chest light.',
    'Add stripes with short strokes. Leave sparks in the eyes and fine white whiskers.',
    'Does the fur change direction around the nose?'
  ],
  'Bunny': [
    'Draw two tall ears above a round head. Add an oval body and two large back feet.',
    'Outline the inner ears and soft cheeks. Draw a tiny nose and paired front paws.',
    'Shade inside the ears and under the chin. Keep the muzzle pale.',
    'Deepen the eyes. Use short strokes down the chest and fine whiskers on each side.',
    'Are the ears longer than the face?'
  ],
  'Dog': [
    'Sketch a round head between two floppy ears. Place two front paws below the chest.',
    'Draw the eyes, broad nose and curved mouth. Add fluffy edges to the legs.',
    'Shade the ears and sides of the face. Save a pale stripe down the forehead.',
    'Darken the nose and pupils. Layer wavy strokes under the chin and between the paws.',
    'Do the ears hang naturally beside the cheeks?'
  ],
  'Giraffe': [
    'Connect a wide forehead to a smaller muzzle. Add a long neck, ears and two little horns.',
    'Shape the eyes, nostrils and ear folds. Map irregular patches along the neck.',
    'Shade inside the ears and under the jaw. Fill the patches with a middle tone.',
    'Darken the eyes and nostrils. Leave pale lines between the patches.',
    'Does the narrow muzzle sit below the middle of the forehead?'
  ],
  'Lion': [
    'Draw a wide circle with a center line. Mark round ears, a muzzle and a large mane.',
    'Place the eyes on one line. Outline the nose, mouth and pointed locks of hair.',
    'Shade around the eyes and cheeks. Sweep strokes away from the face into the mane.',
    'Layer dark strands beneath light ones. Keep the chin and whiskers white.',
    'Can you see the light muzzle against the mane?'
  ],
};
