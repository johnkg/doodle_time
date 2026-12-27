import 'package:flutter/material.dart';
import 'guides.dart';

/// Standalone exercises use the same 100-unit paper and animated player as
/// the full illustrations. Their progress is separate from picture stickers.
class Technique {
  const Technique(this.title, this.icon, this.goal, this.exercises);
  final String title, goal;
  final IconData icon;
  final List<DrawingGuide> exercises;
}

GuideShape _line(List<double> xy, {bool light = false}) => GuideShape(
    Path()
      ..addPolygon(
          [for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1])],
          false),
    kind: light ? GuideKind.guide : GuideKind.line);
GuideShape _oval(double x, double y, double w, double h,
        {bool light = false}) =>
    GuideShape(
        Path()
          ..addOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h)),
        kind: light ? GuideKind.guide : GuideKind.line);
GuideShape _curve(double x, double y, double a, double b, double u, double v) =>
    GuideShape(Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(a, b, u, v));
GuideStep _step(String text, List<GuideShape> marks) => GuideStep(text, marks);
DrawingGuide _study(String name, List<GuideStep> steps) =>
    DrawingGuide(name, '✏️', steps);
final techniques = [
  Technique(
      'Proportions', Icons.straighten, 'Compare widths, heights and spacing.', [
    _study('Equal halves', [
      _step('Mark the width with one level stroke.', [
        _line([12, 50, 88, 50])
      ]),
      _step('Split it in half with a vertical line of the same length.', [
        _line([50, 12, 50, 88])
      ]),
      _step(
          'Join all four tips. The corners should be equally far from the center.',
          [
            _line([12, 50, 50, 12, 88, 50, 50, 88, 12, 50])
          ]),
    ]),
    _study('Matching circles', [
      _step('Draw a level line through both centers.', [
        _line([10, 50, 90, 50], light: true)
      ]),
      _step('Fit a circle on the left half.', [_oval(30, 50, 34, 34)]),
      _step(
          'Match the first circle on the right. Compare the top and bottom edges.',
          [_oval(70, 50, 34, 34)]),
    ]),
    _study('Bottle ratios', [
      _step(
          'Place a short neck above the wider body. Use the axis to center it.',
          [
            _line([50, 10, 50, 90], light: true),
            _line([42, 32, 42, 12, 58, 12, 58, 32])
          ]),
      _step('Slope the shoulders outward to twice the neck width.', [
        _line([42, 32, 34, 42, 34, 82]),
        _line([58, 32, 66, 42, 66, 82])
      ]),
      _step('Join the sides with a low curve and repeat the curve at the rim.',
          [_curve(34, 82, 50, 89, 66, 82), _curve(42, 16, 50, 19, 58, 16)]),
    ]),
  ]),
  Technique('Perspective', Icons.architecture,
      'Use a horizon and a vanishing point to show depth.', [
    _study('Converging road', [
      _step('Place a straight horizon a little above halfway.', [
        _line([9, 35, 91, 35])
      ]),
      _step('Bring the two edges of the road to one point on the horizon.', [
        _line([13, 88, 52, 35, 87, 88])
      ]),
      _step('Shorten the center dashes as they approach that point.', [
        _line([50, 86, 50.5, 68]),
        _line([51, 61, 51.4, 52]),
        _line([51.6, 47, 51.8, 43])
      ]),
    ]),
    _study('Box in space', [
      _step('Draw a square face with vertical sides.', [
        _line([15, 43, 52, 43, 52, 80, 15, 80, 15, 43])
      ]),
      _step('Aim three corners toward the same distant point.', [
        _line([15, 43, 90, 13], light: true),
        _line([52, 43, 90, 13], light: true),
        _line([52, 80, 90, 13], light: true)
      ]),
      _step('Stop partway along the rays. Close the top and right faces.', [
        _line([15, 43, 45, 31, 67.2, 31, 52, 43]),
        _line([67.2, 31, 67.2, 53.2, 52, 80])
      ]),
    ]),
    _study('Fence posts', [
      _step('Draw a tall near post and a shorter, distant post.', [
        _line([15, 18, 15, 85]),
        _line([85, 41, 85, 55])
      ]),
      _step('Connect the tops and bottoms with sloping rails.', [
        _line([15, 18, 85, 41]),
        _line([15, 85, 85, 55])
      ]),
      _step(
          'Fill the gaps with upright posts. Reduce the spacing as they recede.',
          [
            for (final x in [42.0, 61.0, 75.0])
              _line([x, 18 + (x - 15) * 23 / 70, x, 85 - (x - 15) * 30 / 70])
          ]),
    ]),
  ]),
  Technique('Shading', Icons.tonality,
      'Build light and shadow with the spacing of your strokes.', [
    _study('Value scale', [
      _step('Space three diagonal marks widely for a light tone.', [
        for (double x = 9; x <= 25; x += 8) _line([x, 66, x + 10, 34])
      ]),
      _step('Keep the angle but halve the gaps to make a midtone.', [
        for (double x = 38; x <= 54; x += 4) _line([x, 66, x + 10, 34])
      ]),
      _step('Bring the last strokes very close for the darkest tone.', [
        for (double x = 67; x <= 83; x += 2) _line([x, 66, x + 10, 34])
      ]),
    ]),
    _study('Crosshatching', [
      _step('Draw even slanting lines across the square.', [
        for (double x = 20; x <= 64; x += 7) _line([x, 74, x + 16, 26])
      ]),
      _step('Cross the first layer in the lower half only.', [
        for (double x = 29; x <= 71; x += 7) _line([x, 50, x - 9, 74])
      ]),
      _step('Add short vertical strokes at the base to deepen the shadow.', [
        for (double x = 21; x <= 63; x += 5) _line([x, 64, x, 74])
      ]),
    ]),
    _study('Cylinder light', [
      _step('Flatten a circle into the upper rim of a cylinder.',
          [_oval(48, 24, 46, 13)]),
      _step('Drop parallel sides. Curve the base like the front rim.', [
        _line([25, 24, 25, 74]),
        _line([71, 24, 71, 74]),
        _curve(25, 74, 48, 87, 71, 74)
      ]),
      _step(
          'Leave the left side light. Pack strokes closer together on the right.',
          [
            for (final x in [47.0, 56.0, 62.0, 66.0, 69.0])
              _line([x, 31, x, 75])
          ]),
    ]),
  ]),
  Technique('Anatomy', Icons.accessibility_new,
      'Build a figure from landmarks and simple joints.', [
    _study('Face landmarks', [
      _step(
          'Start with an upright oval. Leave room below the eyes for the jaw.',
          [_oval(50, 48, 56, 74)]),
      _step('Place two eyes halfway down. Leave one eye width between them.',
          [_oval(38, 48, 12, 5), _oval(62, 48, 12, 5)]),
      _step('Center the nose and fit the mouth between nose and chin.', [
        _line([50, 50, 47, 61, 52, 62]),
        _curve(41, 70, 50, 74, 59, 70)
      ]),
    ]),
    _study('Bending arm', [
      _step('Connect shoulder, elbow and wrist with two light lines.', [
        _line([22, 21, 34, 72, 79, 46], light: true)
      ]),
      _step('Mark each joint with a circle. Make the wrist smallest.',
          [_oval(22, 21, 18, 18), _oval(34, 72, 12, 12), _oval(79, 46, 8, 8)]),
      _step('Wrap two tapered shapes around the arm bones.', [
        _curve(13, 23, 14, 50, 28, 74),
        _curve(31, 20, 40, 44, 39, 65),
        _curve(39, 66, 48, 53, 77, 42),
        _curve(36, 78, 56, 72, 81, 50)
      ]),
    ]),
    _study('Walking pose', [
      _step('Lean the spine slightly forward beneath the head.', [
        _oval(56, 16, 12, 15),
        _line([54, 24, 48, 52])
      ]),
      _step(
          'Tilt the shoulders and hips in opposite directions. Swing the arms.',
          [
            _line([42, 27, 64, 31]),
            _line([40, 54, 56, 50]),
            _line([42, 27, 32, 42, 21, 46]),
            _line([64, 31, 70, 46, 81, 38])
          ]),
      _step('Reach the front heel forward. Bend the trailing knee.', [
        _line([56, 50, 66, 68, 74, 87, 83, 87]),
        _line([40, 54, 44, 71, 23, 81, 24, 88])
      ]),
    ]),
  ]),
  Technique('Texture', Icons.gesture,
      'Change direction and rhythm to suggest a surface.', [
    _study('Wood grain', [
      _step('Sweep two long, gently bending lines in the same direction.',
          [_curve(12, 30, 51, 18, 88, 30), _curve(12, 70, 52, 82, 88, 70)]),
      _step('Add an oval knot with a smaller ring inside.',
          [_oval(54, 49, 22, 13), _oval(54, 49, 10, 6)]),
      _step('Bend the grain around the knot without crossing it.',
          [_curve(12, 46, 55, 25, 88, 45), _curve(12, 54, 54, 75, 88, 54)]),
    ]),
    _study('Layered scales', [
      for (int row = 0; row < 3; row++)
        _step(
            [
              'Link four rounded arcs side by side.',
              'Offset the next row by half a scale.',
              'Repeat the first rhythm below the second row.'
            ][row],
            [
              for (double x = row == 1 ? 23 : 14; x < 80; x += 18)
                _curve(x, 28 + row * 13, x + 9, 54 + row * 13, x + 18,
                    28 + row * 13)
            ]),
    ]),
    _study('Feather barbs', [
      _step('Curve a single shaft from base to tip.',
          [_curve(30, 88, 53, 44, 64, 12)]),
      _step('Flick barbs away from the left edge. Shorten them near the tip.', [
        _curve(39, 70, 18, 60, 24, 38),
        _curve(46, 55, 29, 42, 39, 25),
        _curve(53, 40, 45, 28, 55, 17)
      ]),
      _step('Sweep the right barbs up in the same direction as the left.', [
        _curve(39, 70, 68, 70, 78, 49),
        _curve(46, 55, 69, 54, 76, 32),
        _curve(53, 40, 69, 37, 70, 19)
      ]),
    ]),
  ]),
];
