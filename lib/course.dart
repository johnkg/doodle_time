import 'package:flutter/material.dart';
import 'coach.dart';
import 'guided_lesson.dart';
import 'guides.dart';
import 'line_study.dart';
import 'studio_style.dart';
import 'techniques.dart';

/// A unit introduces one skill, applies it to a choice of drawings, then
/// asks for an independent attempt on a different subject.
class CourseUnit {
  CourseUnit(this.title, this.focus, String exercise, List<String> names)
      : drill = techniques
            .expand((t) => t.exercises)
            .firstWhere((g) => g.name == exercise),
        pictures = [
          for (final n in names) drawingGuides.firstWhere((g) => g.name == n)
        ];
  final String title, focus;
  final DrawingGuide drill;
  final List<DrawingGuide> pictures;
  DrawingGuide get finalPiece => pictures.last;
  Iterable<DrawingGuide> get practice => pictures.take(pictures.length - 1);
  int get needed => practice.length >= 4 ? 2 : 1;
  int practiced(Set<String> done) =>
      practice.where((g) => done.contains(g.name)).length;
  int stage(Set<String> done, Set<String> learned) {
    if (!learned.contains(drill.name)) return 0;
    if (practiced(done) < needed) return 1;
    if (!done.contains(finalPiece.name)) return 2;
    return 3;
  }
}

// Names keep the curriculum independent of the gallery and daily rotation.
final curriculum = <String, List<CourseUnit>>{
  'Pencil studio': [
    CourseUnit(
        'Light and form',
        'Keep the highlight clear. Build darker values on the side facing away from the light.',
        'Value scale',
        ['Sphere', 'Pear']),
    CourseUnit(
        'Small textures',
        'Group short lines by direction, leaving spaces for highlights.',
        'Feather barbs',
        ['Eye', 'Fox'])
  ],
  'Nature': [
    CourseUnit(
        'Curves in the sky',
        'Compare the arcs on either side of the center line.',
        'Equal halves',
        ['Sun', 'Moon', 'Rainbow', 'Snowman']),
    CourseUnit(
        'Branching shapes',
        'Let the smaller lines follow the main stem before branching out.',
        'Wood grain',
        ['Tree', 'Maple leaf', 'Mushroom', 'Cactus pot']),
    CourseUnit(
        'Petals in pairs',
        'Compare opposing petals before filling the gaps.',
        'Matching circles',
        ['Flower', 'Tulip', 'Daffodil', 'Hibiscus', 'Orchid']),
    CourseUnit(
        'Overlapping layers',
        'Let the nearer petal hide the edge behind it.',
        'Layered scales',
        ['Poppy', 'Water lily', 'Magnolia', 'Rose']),
    CourseUnit(
        'Fruit and seeds',
        'Keep the texture lighter on the sunlit side.',
        'Crosshatching',
        ['Cherries', 'Lemon', 'Strawberry', 'Pineapple', 'Pine cone'])
  ],
  'Things': [
    CourseUnit(
        'Round objects',
        'Follow the curve of the object with the shadow.',
        'Cylinder light',
        ['Apple', 'Ice cream', 'Balloon', 'Cake']),
    CourseUnit(
        'Built from boxes',
        'Keep vertical lines upright and let the sides recede.',
        'Box in space',
        ['House', 'Camera', 'Robot', 'Lantern', 'Castle']),
    CourseUnit(
        'In motion',
        'Compare the near and far ends before drawing the details.',
        'Converging road',
        ['Car', 'Train', 'Rocket', 'Biplane']),
    CourseUnit(
        'Balanced outlines',
        'Compare widths above and below the widest point.',
        'Bottle ratios',
        ['Guitar', 'Teapot', 'Hiking boot', 'Violin']),
    CourseUnit(
        'Supports and spokes',
        'Use a light center line to space the smaller parts.',
        'Equal halves',
        ['Kite', 'Sailboat', 'Bicycle', 'Tall ship'])
  ],
  'Animals': [
    CourseUnit(
        'Underwater shapes',
        'Compare the widest part of the body with the size of its fins or legs.',
        'Bottle ratios',
        ['Fish', 'Turtle', 'Octopus', 'Whale', 'Dolphin']),
    CourseUnit(
        'Wings and feathers',
        'Group the fine lines along each wing instead of spacing them at random.',
        'Feather barbs',
        ['Bird', 'Penguin', 'Hummingbird', 'Eagle', 'Kingfisher']),
    CourseUnit(
        'Animal faces',
        'Place the eyes on the same tilted line before drawing fur.',
        'Face landmarks',
        ['Cat', 'Bunny', 'Dog', 'Lion', 'Owl', 'Red panda', 'Tiger cub']),
    CourseUnit(
        'Armour and shells',
        'Fit each smaller pattern to the curved surface beneath it.',
        'Layered scales',
        ['Shell', 'Jellyfish', 'Snail', 'Crab', 'Seahorse', 'Dinosaur']),
    CourseUnit(
        'Paired shapes',
        'Compare the two sides of the body, even when one side is turned away.',
        'Matching circles',
        ['Butterfly', 'Bee', 'Dragonfly', 'Toucan', 'Koala']),
    CourseUnit(
        'Weight and balance',
        'Find the foot carrying the weight. Draw the body above that point.',
        'Walking pose', [
      'Giraffe',
      'Elephant',
      'Horse',
      'Bear',
      'Squirrel',
      'Stag',
      'Flamingo'
    ])
  ],
  'Scenery': [
    CourseUnit(
        'Light on water',
        'Separate the near shore, the water and the sky with different values.',
        'Value scale', [
      'Ocean sunset',
      'Evening sail',
      'Moonlit lake',
      'Palm beach',
      'Palm island'
    ]),
    CourseUnit(
        'Distance',
        'Narrow paths and smaller distant shapes lead the eye into the scene.',
        'Converging road', [
      'Peaks',
      'Desert sunset',
      'Country road',
      'Waterfall',
      'Cliff falls',
      'Fuji garden'
    ]),
    CourseUnit(
        'Buildings in space',
        'Align roof edges and windows with the direction of the walls.',
        'Box in space',
        ['Lighthouse', 'Forest cabin', 'City skyline', 'Snow village']),
    CourseUnit(
        'Repeated structures',
        'Reduce gaps and widths as repeated shapes move away from you.',
        'Fence posts',
        ['Beach parasol', 'Windmill', 'Stone bridge'])
  ],
  'Portraits': [
    CourseUnit(
        'Face placement',
        'Place the eyes, nose and lips on light guide lines before adding details.',
        'Face landmarks',
        ['Spectacles', 'Short bob', 'Profile']),
    CourseUnit(
        'Hair in sections',
        'Draw groups of strands that curve around the head.',
        'Wood grain',
        ['Side braid', 'High bun', 'Curls', 'Wavy hair']),
    CourseUnit(
        'Shadows under brims',
        'Use a darker band where the hat shades the forehead.',
        'Crosshatching',
        ['Ball cap', 'Sun hat'])
  ],
  'Anime': [
    CourseUnit(
        'Expressive eyes',
        'Keep the eyes on a common line and leave light in each pupil.',
        'Face landmarks',
        designNames.sublist(0, 3))
  ],
  'Characters': [
    CourseUnit(
        'Readable silhouettes',
        'Check the size of the head against the body before adding accessories.',
        'Bottle ratios',
        designNames.sublist(3, 6))
  ],
  'Cute Objects': [
    CourseUnit(
        'Faces on forms',
        'Center the expression on the object and check both sides.',
        'Equal halves',
        designNames.sublist(6))
  ],
};

int currentUnit(List<CourseUnit> units, Set<String> done) {
  final i =
      units.indexWhere((u) => u.stage(done, CoachHistory.local.completed) < 3);
  return i < 0 ? units.length - 1 : i;
}

typedef StudyAction = Future<void> Function(DrawingGuide guide,
    {bool independent});

class PathCourse extends StatefulWidget {
  const PathCourse(this.track, this.progress, this.study, {super.key});
  final LessonTrack track;
  final Set<String> Function() progress;
  final StudyAction study;
  @override
  State<PathCourse> createState() => _PathCourseState();
}

class _PathCourseState extends State<PathCourse> {
  late final units = curriculum[widget.track.name]!;
  late int index = currentUnit(units, widget.progress());
  CourseUnit get unit => units[index];
  final scroll = ScrollController();
  final sections = List.generate(3, (_) => GlobalKey());
  int get progress =>
      unit.stage(widget.progress(), CoachHistory.local.completed);
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void select(int i) {
    setState(() => index = i);
    scroll.jumpTo(0);
  }

  Future<void> launch(DrawingGuide g) async {
    final before = progress;
    if (g == unit.drill) {
      await Navigator.push<bool>(context,
          MaterialPageRoute(builder: (_) => LineStudy(g, allowTrace: false)));
    } else {
      await widget.study(g, independent: g == unit.finalPiece);
    }
    if (!mounted) return;
    setState(() {});
    final after = progress;
    if (after <= before) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      if (after == 3) {
        scroll.jumpTo(0);
        return;
      }
      final section = sections[after].currentContext;
      if (section != null) Scrollable.ensureVisible(section, alignment: 0.1);
    });
  }

  Widget card(int n, String title, String detail, List<DrawingGuide> options,
      int stage) {
    final active = n == stage, locked = n > stage;
    return Container(
        key: sections[n],
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: active ? studioAccent : Colors.transparent, width: 1.6)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                radius: 15,
                backgroundColor: locked ? studioPaper : studioAccent,
                child: locked
                    ? const Icon(Icons.lock_outline, size: 17)
                    : n < stage
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : Text('${n + 1}',
                            style: const TextStyle(color: Colors.white))),
            const SizedBox(width: 10),
            Text(title, style: studioTitle.copyWith(fontSize: 20))
          ]),
          const SizedBox(height: 8),
          Text(detail, style: const TextStyle(color: studioInk, height: 1.4)),
          for (final g in options)
            Material(
                type: MaterialType.transparency,
                child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SizedBox.square(dimension: 54, child: StudyArt(g)),
                    title: Text(g.name),
                    enabled: !locked,
                    trailing: Icon(
                        (n == 0
                                    ? CoachHistory.local.completed
                                    : widget.progress())
                                .contains(g.name)
                            ? Icons.check_circle
                            : locked
                                ? Icons.lock_outline
                                : Icons.play_circle_outline,
                        color: locked ? Colors.grey : studioAccent),
                    onTap: locked ? null : () => launch(g)))
        ]));
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.progress();
    final stage = unit.stage(done, CoachHistory.local.completed);
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: Text('${widget.track.name} course')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: ListView(
                        controller: scroll,
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text('UNIT ${index + 1} OF ${units.length}',
                              style: studioLabel),
                          DropdownButton<int>(
                              value: index,
                              isExpanded: true,
                              items: [
                                for (final (i, u) in units.indexed)
                                  DropdownMenuItem(
                                      value: i,
                                      child: Text(u.title,
                                          style: studioTitle.copyWith(
                                              fontSize: 20)))
                              ],
                              onChanged: (i) {
                                if (i != null) select(i);
                              }),
                          Text(unit.focus,
                              style:
                                  const TextStyle(height: 1.45, fontSize: 16)),
                          const SizedBox(height: 16),
                          if (stage == 3)
                            ListTile(
                                tileColor: const Color(0xffd4eee6),
                                title: const Text('Unit complete'),
                                trailing: index < units.length - 1
                                    ? TextButton(
                                        onPressed: () => select(index + 1),
                                        child: const Text('Next unit'))
                                    : const Icon(Icons.verified,
                                        color: studioAccent)),
                          card(
                              0,
                              'Learn',
                              'Watch the pencil, then try this three-step exercise.',
                              [unit.drill],
                              stage),
                          card(
                              1,
                              'Practice',
                              stage == 0
                                  ? 'Finish Learn to open guided practice.'
                                  : 'Choose ${unit.needed == 1 ? "one drawing" : "two different drawings"}. ${unit.practiced(done)} of ${unit.practice.length} completed.',
                              unit.practice.toList(),
                              stage),
                          card(
                              2,
                              'Master',
                              stage < 2
                                  ? 'Complete the practice goal to open this drawing.'
                                  : 'Try a new subject without tracing. Show the guide if you get stuck. Finish with a self-check.',
                              [unit.finalPiece],
                              stage),
                          if (index < units.length - 1)
                            OutlinedButton(
                                onPressed: () => select(index + 1),
                                child: Text('Next · ${units[index + 1].title}'))
                        ])))));
  }
}
