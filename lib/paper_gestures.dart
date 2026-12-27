import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'drawing_controller.dart';
import 'models.dart';

/// A second contact switches the entire gesture to navigation. Defer
/// single-tap tools until release so pinching never fills or stamps the page.
class PaperGestures extends StatefulWidget {
  const PaperGestures(
      {super.key,
      required this.controller,
      required this.child,
      required this.onTapTool});
  final DrawingController controller;
  final Widget child;
  final VoidCallback onTapTool;
  @override
  State<PaperGestures> createState() => _PaperGesturesState();
}

class _PaperGesturesState extends State<PaperGestures> {
  final contacts = <int, Offset>{};
  Offset offset = Offset.zero;
  double zoom = 1;
  bool moving = false;
  DrawingController get c => widget.controller;
  Offset paper(Offset p) => (p - offset) / zoom;
  Offset get midpoint => (contacts.values.first + contacts.values.last) / 2;
  double get span => (contacts.values.first - contacts.values.last).distance;
  double force(PointerEvent e) {
    if (e.kind != PointerDeviceKind.stylus &&
        e.kind != PointerDeviceKind.invertedStylus) {
      return 1;
    }
    final range = e.pressureMax - e.pressureMin;
    return range <= 0
        ? 1
        : ((e.pressure - e.pressureMin) / range).clamp(.05, 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        final size = box.biggest;
        return Stack(fit: StackFit.expand, children: [
          Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                contacts[e.pointer] = e.localPosition;
                if (contacts.length > 1) {
                  moving = true;
                  c.cancelStroke();
                  return;
                }
                if (c.tool != Tool.fill && c.tool != Tool.stamp) {
                  c.pointerDown(paper(e.localPosition), size,
                      pressure: force(e));
                }
              },
              onPointerMove: (e) {
                if (!contacts.containsKey(e.pointer)) return;
                final old = paper(midpoint);
                final distance = span;
                contacts[e.pointer] = e.localPosition;
                if (contacts.length == 2 && distance > 0) {
                  setState(() {
                    zoom = (zoom * span / distance).clamp(1, 6);
                    final delta = midpoint - old * zoom;
                    offset = Offset(delta.dx.clamp(size.width * (1 - zoom), 0),
                        delta.dy.clamp(size.height * (1 - zoom), 0));
                  });
                } else if (!moving) {
                  c.pointerMove(paper(e.localPosition), size,
                      pressure: force(e));
                }
              },
              onPointerUp: (e) {
                if (contacts.remove(e.pointer) == null) return;
                if (!moving) {
                  if (c.tool == Tool.fill || c.tool == Tool.stamp) {
                    c.pointerDown(paper(e.localPosition), size);
                    widget.onTapTool();
                  } else {
                    c.pointerUp();
                  }
                }
                if (contacts.isEmpty) moving = false;
              },
              onPointerCancel: (e) {
                contacts.remove(e.pointer);
                moving = contacts.isNotEmpty;
                c.cancelStroke();
              },
              child: ClipRect(
                  child: Transform.translate(
                      offset: offset,
                      child: Transform.scale(
                          alignment: Alignment.topLeft,
                          scale: zoom,
                          child: widget.child)))),
          if (zoom > 1)
            Positioned(
                right: 6,
                bottom: 6,
                child: FilledButton.tonal(
                    onPressed: () => setState(() {
                          zoom = 1;
                          offset = Offset.zero;
                        }),
                    child: Text('${(zoom * 100).round()}% · Reset')))
        ]);
      });
}
