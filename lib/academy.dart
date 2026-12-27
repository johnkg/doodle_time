import 'package:flutter/material.dart';
import 'coach.dart';
import 'guided_lesson.dart';
import 'guides.dart';
import 'line_study.dart';
import 'studio_style.dart';
import 'techniques.dart';

class Academy extends StatefulWidget {
  const Academy({super.key});
  @override
  State<Academy> createState() => _AcademyState();
}

class _AcademyState extends State<Academy> {
  final history = CoachHistory.local;
  Future<void> open(DrawingGuide drill) async {
    await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => LineStudy(drill, allowTrace: false)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focus = history.weakest()?.skill;
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('Technique academy')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Text('Build a skill', style: studioTitle),
                      const SizedBox(height: 6),
                      const Text(
                          'Each exercise has three steps. Watch the pencil, then draw on screen or on paper.',
                          style: TextStyle(height: 1.4, color: studioInk)),
                      const SizedBox(height: 16),
                      for (final course in techniques)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                clipBehavior: Clip.antiAlias,
                                child: ExpansionTile(
                                    key: PageStorageKey(course.title),
                                    initiallyExpanded: course.title == focus,
                                    shape: const Border(),
                                    collapsedShape: const Border(),
                                    leading:
                                        Icon(course.icon, color: studioAccent),
                                    title: Text(course.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: studioInk)),
                                    subtitle: Text(
                                        '${course.exercises.where((e) => history.completed.contains(e.name)).length} of ${course.exercises.length} complete'),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              18, 4, 18, 10),
                                          child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(course.goal,
                                                  style: const TextStyle(
                                                      color: studioAccent,
                                                      fontWeight:
                                                          FontWeight.w600)))),
                                      for (final (i, exercise)
                                          in course.exercises.indexed)
                                        ListTile(
                                            onTap: () => open(exercise),
                                            leading: SizedBox.square(
                                                dimension: 52,
                                                child: StudyArt(exercise)),
                                            title: Text(
                                                '${i + 1}. ${exercise.name}'),
                                            subtitle:
                                                Text(exercise.steps.first.text),
                                            trailing: Icon(
                                                history.completed
                                                        .contains(exercise.name)
                                                    ? Icons.check_circle
                                                    : Icons.play_circle_outline,
                                                color: studioAccent)),
                                    ])))
                    ])))));
  }
}
