import 'package:flutter/material.dart';
import 'daily.dart';
import 'academy.dart';
import 'coach.dart';
import 'family.dart';
import 'guided_lesson.dart';
import 'lesson_practice.dart';
import 'guides.dart';
import 'coloring_gallery.dart';
import 'pages.dart';
import 'line_study.dart';
import 'studio_style.dart';

/// Prefer the next uncompleted drawing in a path the artist uses often.
DrawingGuide recommendation(Set<String> done) {
  DrawingGuide? best;
  double score = -1;
  for (final track in lessonTracks) {
    final completed = track.guides.where((g) => done.contains(g.name)).length;
    if (completed == track.guides.length) continue;
    final affinity = completed / track.guides.length;
    if (affinity > score) {
      score = affinity;
      best = track.guides.firstWhere((g) => !done.contains(g.name));
    }
  }
  return best ?? drawingGuides.first;
}

class Learning extends StatefulWidget {
  const Learning(this.done, this.today, {super.key, this.artist});
  final Artist? artist;
  final Set<String> done;
  final DateTime today;
  @override
  State<Learning> createState() => _LearningState();
}

class _LearningState extends State<Learning> {
  static const levels = ['Beginner', 'Intermediate', 'Advanced'];
  late int level = widget.artist?.level ?? recommendation(widget.done).level;
  Widget lesson(DrawingGuide g, String subtitle) {
    final tile = savedColoringPages[pictureName(g)]?.tile;
    return ListTile(
      onTap: () => Navigator.pop(context, g),
      leading: SizedBox.square(
          dimension: 50,
          child: tile == null ? StudyArt(g) : ColoringPreview(tile)),
      title: Text(g.name,
          style:
              const TextStyle(color: studioInk, fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: Icon(
          widget.done.contains(g.name)
              ? Icons.check_circle
              : Icons.play_circle_outline,
          color: studioAccent),
    );
  }

  final history = CoachHistory.local;
  Future<void> openPractice(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Widget targeted(Attempt attempt) {
    final drill = history.suggested(attempt);
    final reason = switch (attempt.issue) {
      Issue.proportion => 'Compare width and height',
      Issue.position => 'Practice placing shapes',
      Issue.incomplete => 'Connect unfinished lines',
      Issue.accuracy => 'Stay closer to the curves',
      Issue.none => 'Review this skill',
    };
    return ListTile(
        leading: SizedBox.square(dimension: 50, child: StudyArt(drill)),
        title: Text(drill.name,
            style:
                const TextStyle(fontWeight: FontWeight.bold, color: studioInk)),
        subtitle:
            Text('$reason after ${attempt.name}, step ${attempt.step + 1}.'),
        trailing: const Icon(Icons.play_circle_outline, color: studioAccent),
        onTap: () => openPractice(LineStudy(drill, allowTrace: false)));
  }

  Widget group(List<Widget> children) => Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children));
  @override
  Widget build(BuildContext context) {
    final today = widget.today, done = widget.done;
    final need = history.weakest();
    final artist = widget.artist;
    final next = artist?.suggestion(done) ?? recommendation(done);
    final challenge = history.confident
        ? drawingGuides
            .where((g) => g.level > next.level && !done.contains(g.name))
            .firstOrNull
        : null;
    final streak = dailyStreak(done, today);
    final count = drawingGuides.where((g) => done.contains(g.name)).length;
    final course = drawingGuides.where((g) => g.level == level).toList();
    final finished = course.where((g) => done.contains(g.name)).length;
    final badges = <String, bool>{
      'First drawing': count > 0,
      'Ten lessons': count >= 10,
      'Three days': done.where((k) => k.startsWith('day:')).length >= 3,
      'Path complete':
          lessonTracks.any((t) => t.guides.every((g) => done.contains(g.name))),
      'All subjects':
          lessonTracks.every((t) => t.guides.any((g) => done.contains(g.name))),
      'Fifty lessons': count >= 50,
    };
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('My progress')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Text('For you', style: studioTitle),
                      Text(
                          '$count of ${drawingGuides.length} lessons complete · $streak day streak',
                          style: const TextStyle(color: studioAccent)),
                      const SizedBox(height: 12),
                      group([
                        lesson(
                            dailyGuide(today),
                            done.contains(dayKey(today))
                                ? 'Daily challenge complete'
                                : 'Daily challenge'),
                        const Divider(height: 1),
                        if (need != null)
                          targeted(need)
                        else if (challenge != null)
                          lesson(challenge,
                              'Three strong checks · Try a harder drawing')
                        else
                          lesson(
                              next,
                              count == 0
                                  ? 'Start here'
                                  : count == drawingGuides.length
                                      ? 'Practice again'
                                      : 'Recommended from your progress'),
                      ]),
                      const SizedBox(height: 20),
                      Material(
                          color: const Color(0xffd4eee6),
                          borderRadius: BorderRadius.circular(18),
                          child: ListTile(
                              leading: const Icon(Icons.school_outlined,
                                  color: studioAccent),
                              title: const Text('Technique academy',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: studioInk)),
                              subtitle: Text(
                                  '5 courses · ${history.completed.length} of 15 exercises complete'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => openPractice(const Academy()))),
                      const SizedBox(height: 16),
                      Text('Lesson level',
                          style: studioTitle.copyWith(fontSize: 21)),
                      Wrap(spacing: 6, children: [
                        for (int i = 1; i <= 3; i++)
                          ChoiceChip(
                              showCheckmark: false,
                              label: Text(levels[i - 1]),
                              selected: level == i,
                              onSelected: (_) => setState(() => level = i))
                      ]),
                      const SizedBox(height: 12),
                      Text('Milestones',
                          style: studioTitle.copyWith(fontSize: 21)),
                      Wrap(spacing: 6, children: [
                        for (final entry in badges.entries)
                          Chip(
                              label: Text(entry.key),
                              backgroundColor: entry.value
                                  ? const Color(0xffd4eee6)
                                  : Colors.white,
                              avatar: Icon(
                                  entry.value
                                      ? Icons.workspace_premium
                                      : Icons.lock_outline,
                                  size: 18,
                                  color:
                                      entry.value ? studioAccent : Colors.grey))
                      ]),
                      const SizedBox(height: 18),
                      Text('${levels[level - 1]} lessons',
                          style: studioTitle.copyWith(fontSize: 21)),
                      Text('$finished of ${course.length} complete',
                          style: const TextStyle(color: studioAccent)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: finished / course.length),
                      const SizedBox(height: 12),
                      for (final g in course)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: group([
                              lesson(g, studioSkills[g.name] ?? g.steps[1].text)
                            ]))
                    ])))));
  }
}
