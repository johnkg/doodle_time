import 'package:flutter/material.dart';

import 'guide_painter.dart';
import 'guides.dart';

/// Group consecutive tracing instructions so each stage illustrates the words
/// read aloud and the last stage matches the complete tracing guide.
DrawingGuide lineGuide(DrawingGuide guide) => _studies.putIfAbsent(guide, () {
      final steps = guide.steps;
      final stages = <GuideStep>[];
      for (var i = 0; i < 4; i++) {
        final group =
            steps.sublist(i * steps.length ~/ 4, (i + 1) * steps.length ~/ 4);
        stages.add(GuideStep(group.map((s) => s.text).join(' '),
            group.expand((s) => s.shapes).toList()));
      }
      return DrawingGuide(guide.name, guide.emoji, stages);
    });

final _studies = <DrawingGuide, DrawingGuide>{};

class StudyArt extends StatelessWidget {
  const StudyArt(this.guide, {super.key, this.stage = 3});
  final DrawingGuide guide;
  final int stage;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
        painter: GuidePreviewPainter(lineGuide(guide), stage),
        size: Size.infinite);
  }
}
