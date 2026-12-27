import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'pages.dart';
import 'guides.dart';
import 'studio_style.dart';

class ColoringGallery extends StatefulWidget {
  const ColoringGallery(
      {super.key,
      required this.onGuide,
      required this.onSelected,
      this.includeBlank = false});
  final ValueChanged<ColoringPage?> onSelected;
  final ValueChanged<DrawingGuide> onGuide;
  final bool includeBlank;
  @override
  State<ColoringGallery> createState() => _ColoringGalleryState();
}

class _ColoringGalleryState extends State<ColoringGallery> {
  String category = 'All pictures';
  @override
  Widget build(BuildContext context) {
    final groups = <String, List<ColoringPage>>{'All pictures': coloringPages};
    for (final name in [
      'Scenery',
      'Portraits',
      'Animals',
      'Nature',
      'Things',
      'Pencil studio'
    ]) {
      final track = lessonTracks.firstWhere((t) => t.name == name);
      groups[name] = [
        for (final g in track.guides)
          if (savedColoringPages[pictureName(g)] case final page?) page
      ];
    }
    final pictures = groups[category]!;
    return Column(children: [
      Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final name in groups.keys)
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          label: Text(name == 'All pictures'
                              ? name
                              : '$name · ${groups[name]!.length}'),
                          selected: category == name,
                          onSelected: (_) => setState(() => category = name))),
              ]))),
      Expanded(
          child: GridView.builder(
              key: ValueKey(category),
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: pictures.length +
                  (widget.includeBlank && category == 'All pictures' ? 1 : 0),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 154,
                  childAspectRatio: 0.69,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12),
              itemBuilder: (_, index) {
                final page = index == pictures.length ? null : pictures[index];
                return _PageChoice(
                    page: page,
                    label: page?.name ?? 'Blank',
                    onGuide: page == null
                        ? null
                        : () => widget.onGuide(guidesByPicture[page.name]!),
                    onTap: () {
                      widget.onSelected(page);
                    });
              }))
    ]);
  }
}

class ColoringPreview extends StatelessWidget {
  const ColoringPreview(this.tile, {super.key});
  final ColoringTile tile;
  @override
  Widget build(BuildContext context) => ColoringSheet(
      tile: tile,
      builder: (image) => FittedBox(
          child: SizedBox.square(
              dimension: tile.side,
              child: Stack(children: [
                Positioned.fromRect(
                    rect: tile.placement,
                    child: ClipRect(
                        child: Stack(children: [
                      Positioned(
                          left: -tile.source.left,
                          top: -tile.source.top,
                          child: RawImage(
                              image: image,
                              filterQuality: FilterQuality.medium))
                    ])))
              ]))));
}

class _PageChoice extends StatelessWidget {
  const _PageChoice({
    required this.page,
    required this.label,
    required this.onTap,
    required this.onGuide,
  });

  final ColoringPage? page;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onGuide;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xffdae5e3), width: 1),
    );
    final tile = page?.tile;
    return Material(
        color: Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          Expanded(
              child: InkWell(
                  onTap: onTap,
                  child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(children: [
                        Expanded(
                            child: tile == null
                                ? const Icon(Icons.note_add_outlined,
                                    size: 42, color: studioAccent)
                                : ColoringPreview(tile)),
                        const SizedBox(height: 4),
                        FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: studioInk,
                                    fontSize: 15))),
                      ])))),
          if (onGuide != null)
            Material(
                color: const Color(0xffe4f3ef),
                child: InkWell(
                    onTap: onGuide,
                    child: Semantics(
                        button: true,
                        label: 'Guide for $label',
                        excludeSemantics: true,
                        child: SizedBox(
                            height: 40,
                            child: Center(
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                              Icons.play_circle_outline_rounded,
                                              size: 18,
                                              color: studioAccent),
                                          const SizedBox(width: 4),
                                          const Text('Guide',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: studioAccent))
                                        ]))))))),
        ]));
  }
}

/// Share a decoded sheet between grid cells and the active canvas.
class ColoringSheet extends StatelessWidget {
  const ColoringSheet({super.key, required this.tile, required this.builder});
  final ColoringTile tile;
  final Widget Function(ui.Image) builder;
  @override
  Widget build(BuildContext context) => FutureBuilder<ui.Image>(
      future: tile.load(),
      builder: (_, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Icon(Icons.broken_image_outlined));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.expand();
        }
        return builder(snapshot.requireData);
      });
}
