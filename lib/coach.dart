import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'guides.dart';
import 'lesson_practice.dart';
import 'techniques.dart';

/// Only explicit checks count. Do not grade incomplete strokes or paper work.
class Attempt {
  const Attempt(this.name, this.step, this.skill, this.issue, this.coverage,
      this.accuracy);
  final String name, skill;
  final int step, coverage, accuracy;
  final Issue issue;
  bool get strong => issue == Issue.none && accuracy >= 90 && coverage >= 90;
  List<Object> encode() => [name, step, skill, issue.name, coverage, accuracy];
  factory Attempt.decode(List data) => Attempt(data[0], data[1], data[2],
      Issue.values.byName(data[3]), data[4], data[5]);
}

Technique? courseFor(DrawingGuide guide) =>
    techniques.where((t) => t.exercises.contains(guide)).firstOrNull;

String skillFor(DrawingGuide guide, int step, Issue issue) {
  final dedicated = courseFor(guide);
  if (dedicated != null) return dedicated.title;
  if (step <= 1 || issue == Issue.proportion || issue == Issue.position) {
    return 'Proportions';
  }
  if (guide.name == 'Sphere' ||
      guide.steps[step].text.toLowerCase().contains('shade')) {
    return 'Shading';
  }
  final path = lessonTracks
      .firstWhere((t) => t.guides.any((g) => g.name == guide.name))
      .name;
  if (path == "Anime" ||
      path == "Characters" ||
      path == "Portraits" ||
      guide.name == 'Eye' ||
      path == 'Animals' && step < 5) {
    return 'Anatomy';
  }
  if (path == 'Scenery' || path == 'Things' && step < 5) return 'Perspective';
  return 'Texture';
}

class CoachHistory {
  CoachHistory([this.prefix = '']);
  final String prefix;
  static CoachHistory local = CoachHistory();
  static const key = 'doodle.coach.1';
  final recent = <Attempt>[];
  final completed = <String>{};
  Future<void>? _writing;
  Future<void> restore() async {
    try {
      final raw =
          (await SharedPreferences.getInstance()).getString(prefix + key);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map;
      final loaded = (data['recent'] as List)
          .map((a) => Attempt.decode(a as List))
          .toList();
      final finished = (data['completed'] as List).cast<String>().toList();
      recent
        ..clear()
        ..addAll(loaded);
      completed
        ..clear()
        ..addAll(finished);
    } catch (_) {
      /* Session practice still works when storage is unavailable. */
    }
  }

  Future<void> _save() {
    final data = jsonEncode({
      'recent': recent.map((a) => a.encode()).toList(),
      'completed': completed.toList()
    });
    final write = (_writing ?? Future<void>.value()).then((_) async {
      try {
        await (await SharedPreferences.getInstance())
            .setString(prefix + key, data);
      } catch (_) {/* Keep session progress. */}
    });
    _writing = write;
    return write.whenComplete(() {
      if (identical(_writing, write)) _writing = null;
    });
  }

  Future<void> finish(DrawingGuide exercise) {
    completed.add(exercise.name);
    return _save();
  }

  Future<void> record(DrawingGuide g, int index, PracticeCheck check) {
    // A corrected retry replaces the old error instead of penalizing practice.
    recent.removeWhere((a) => a.name == g.name && a.step == index);
    recent.insert(
        0,
        Attempt(g.name, index, skillFor(g, index, check.issue), check.issue,
            check.coverage, check.accuracy));
    if (recent.length > 24) recent.removeLast();
    return _save();
  }

  Attempt? weakest() {
    // Recent mistakes matter most. A successful check reduces the priority
    // of previous misses on the same skill.
    final scores = <String, double>{};
    for (final (i, a) in recent.take(12).indexed) {
      final weight = 1 / (1 + i * .35);
      final cost = a.issue == Issue.none
          ? (a.strong ? -1.4 : -.7)
          : 1 + (200 - a.accuracy - a.coverage) / 200;
      scores[a.skill] = (scores[a.skill] ?? 0) + weight * cost;
    }
    if (scores.isEmpty) return null;
    final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
    if (best.value < .5) return null;
    return recent
        .where((a) => a.skill == best.key && a.issue != Issue.none)
        .firstOrNull;
  }

  DrawingGuide suggested(Attempt attempt) {
    final list =
        techniques.firstWhere((t) => t.title == attempt.skill).exercises;
    final start =
        attempt.skill == 'Proportions' && attempt.issue == Issue.proportion
            ? 1
            : 0;
    for (int i = 0; i < list.length; i++) {
      final g = list[(start + i) % list.length];
      if (!completed.contains(g.name)) return g;
    }
    return list[start];
  }

  bool get confident =>
      recent.length >= 3 && recent.take(3).every((a) => a.strong);
}
