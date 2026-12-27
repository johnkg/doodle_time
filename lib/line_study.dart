import 'package:flutter/material.dart';

import 'guide_painter.dart';
import 'guides.dart';

class StudyArt extends StatelessWidget {
  const StudyArt(this.guide, {super.key, this.stage});
  final DrawingGuide guide;
  final int? stage;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
        painter: GuidePreviewPainter(guide, stage ?? guide.steps.length - 1),
        size: Size.infinite);
  }
}
