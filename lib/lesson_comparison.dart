import 'package:flutter/material.dart';
import 'guides.dart';
import 'lesson_practice.dart';
import 'line_study.dart';
import 'studio_style.dart';

/// Compare only the current stage, in the same coordinates as practice.
class LessonComparison extends StatefulWidget {
  const LessonComparison(this.guide, this.step, this.strokes, {super.key});
  final DrawingGuide guide;
  final int step;
  final List<List<PracticeStroke>> strokes;
  @override
  State<LessonComparison> createState() => _LessonComparisonState();
}

class _LessonComparisonState extends State<LessonComparison> {
  double split = .5;
  bool overlay = false;

  @override
  Widget build(BuildContext context) {
    final mine = CustomPaint(
      painter: PracticePainter(
          widget.guide, widget.step, widget.strokes, false, null,
          artistOnly: true),
      size: Size.infinite,
    );
    final model = StudyArt(widget.guide, stage: widget.step);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Slide')),
          ButtonSegment(value: true, label: Text('Overlay')),
        ],
        selected: {overlay},
        onSelectionChanged: (v) => setState(() => overlay = v.single),
      ),
      const SizedBox(height: 12),
      AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(builder: (_, box) {
            void move(Offset p) =>
                setState(() => split = (p.dx / box.maxWidth).clamp(0, 1));
            return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) => move(d.localPosition),
                onTapDown: (d) => move(d.localPosition),
                child: Stack(fit: StackFit.expand, children: [
                  if (overlay) ...[
                    Opacity(
                        opacity: 1 - split,
                        child: ColorFiltered(
                            colorFilter: const ColorFilter.mode(
                                studioAccent, BlendMode.srcIn),
                            child: model)),
                    mine,
                  ] else ...[
                    model,
                    Align(
                        alignment: Alignment.centerLeft,
                        child: ClipRect(
                            child: Align(
                                alignment: Alignment.centerLeft,
                                widthFactor: split,
                                child: ColoredBox(
                                    color: Colors.white, child: mine)))),
                    Positioned(
                        top: 0,
                        bottom: 0,
                        left: split * box.maxWidth - 1,
                        width: 2,
                        child: const ColoredBox(color: studioAccent))
                  ],
                ]));
          })),
      Slider(
          value: split,
          activeColor: studioAccent,
          semanticFormatterCallback: (v) => overlay
              ? 'Guide ${((1 - v) * 100).round()}%'
              : 'My lines ${(v * 100).round()}%',
          onChanged: (v) => setState(() => split = v)),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(overlay ? 'More guide' : 'My lines', style: studioLabel),
        Text(overlay ? 'Less guide' : 'Example', style: studioLabel),
      ]),
    ]);
  }
}
