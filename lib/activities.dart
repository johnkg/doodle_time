import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'coach.dart';
import 'guides.dart';
import 'line_study.dart';
import 'studio_style.dart';

class Challenge {
  const Challenge(this.title, this.icon, this.names);
  final String title;
  final IconData icon;
  final List<String> names;
  int count(Set<String> done) => names.where(done.contains).length;
}

const challenges = [
  Challenge('Under the waves', Icons.waves,
      ['Fish', 'Seahorse', 'Dolphin', 'Jellyfish', 'Whale']),
  Challenge('Night explorers', Icons.nights_stay_outlined,
      ['Moon', 'Owl', 'Moonlit lake', 'Star wizard', 'Moon guardian']),
  Challenge('Garden party', Icons.local_florist_outlined,
      ['Flower', 'Bee', 'Butterfly', 'Lucky plant', 'Forest sprite']),
  Challenge('Sweet treats', Icons.cake_outlined,
      ['Strawberry', 'Cocoa cup', 'Ice cream', 'Cake', 'Berry cake']),
  Challenge('Up and away', Icons.rocket_launch_outlined,
      ['Rocket', 'Sky pilot', 'Balloon', 'Eagle', 'Pocket droid']),
  Challenge('By the shore', Icons.sailing_outlined,
      ['Ocean sunset', 'Shell', 'Sailboat', 'Lighthouse', 'Palm beach']),
];

class Rewards {
  Rewards(Set<String> done, int exercises)
      : xp = 20 * drawingGuides.where((g) => done.contains(g.name)).length +
            10 * exercises +
            30 * challenges.where((c) => c.count(done) >= 3).length;
  final int xp;
  int get level => 1 + xp ~/ 60;
  int get remaining => 60 - xp % 60;
}

class ChallengeBoard extends StatelessWidget {
  const ChallengeBoard(this.done, this.rewards, {super.key});
  final Set<String> done;
  final Rewards rewards;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: studioPaper,
      appBar: AppBar(title: const Text('Themed challenges')),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(padding: const EdgeInsets.all(18), children: [
                    Text('Level ${rewards.level}   ·   ${rewards.xp} XP',
                        style: studioTitle),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                        value: 1 - rewards.remaining / 60,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: studioAccent),
                    const SizedBox(height: 8),
                    Text(
                        '${rewards.remaining} XP to level ${rewards.level + 1}',
                        style: studioLabel),
                    const SizedBox(height: 14),
                    const Text(
                        'Earn 20 XP per new drawing and 10 per new technique exercise. Complete any three different drawings in a theme for a sticker and 30 bonus XP.'),
                    const SizedBox(height: 12),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final c in challenges)
                        Tooltip(
                            message: c.title,
                            child: CircleAvatar(
                                backgroundColor: c.count(done) >= 3
                                    ? const Color(0xffffdf9a)
                                    : Colors.white,
                                child: Icon(c.icon,
                                    color: c.count(done) >= 3
                                        ? studioInk
                                        : Colors.blueGrey.shade200)))
                    ]),
                    const SizedBox(height: 12),
                    Text(
                        rewards.level == 1
                            ? 'Level 2 unlocks a planet in Creative Studio.'
                            : rewards.level == 2
                                ? 'Level 3 unlocks a flower in Creative Studio.'
                                : 'All Creative Studio decorations unlocked.',
                        style: const TextStyle(color: studioAccent)),
                    const SizedBox(height: 12),
                    for (final c in challenges)
                      Card(
                          color: Colors.white,
                          child: ExpansionTile(
                              shape: const Border(),
                              leading: Icon(c.icon, color: studioAccent),
                              title: Text(c.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(c.count(done) >= 3
                                  ? 'Sticker earned · +30 XP'
                                  : '${c.count(done)} of 3 complete'),
                              children: [
                                for (final name in c.names)
                                  Builder(builder: (context) {
                                    final g = drawingGuides
                                        .firstWhere((g) => g.name == name);
                                    return ListTile(
                                        leading: SizedBox.square(
                                            dimension: 48, child: StudyArt(g)),
                                        title: Text(name),
                                        trailing: Icon(
                                            done.contains(name)
                                                ? Icons.check_circle
                                                : Icons.play_circle_outline,
                                            color: studioAccent),
                                        onTap: () => Navigator.pop(context, g));
                                  })
                              ]))
                  ])))));
}

class CreativeStudio extends StatefulWidget {
  const CreativeStudio(this.level, {super.key});
  final int level;
  @override
  State<CreativeStudio> createState() => _CreativeStudioState();
}

class _CreativeStudioState extends State<CreativeStudio> {
  int subject = 0;
  final styles = List.filled(designNames.length, 0);
  String get key => '${CoachHistory.local.prefix}doodle.styles.1';
  bool ready = false;
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(key);
      if (saved != null) {
        subject = int.parse(saved.first).clamp(0, styles.length - 1);
        for (final (i, v) in saved.skip(1).take(styles.length).indexed) {
          styles[i] = int.parse(v).clamp(0, 44);
        }
      }
    } catch (_) {/* Use the default designs. */}
    if (mounted) setState(() => ready = true);
  }

  Future<void> save() async {
    final storageKey = key;
    final values = ['$subject', for (final s in styles) '$s'];
    try {
      if (!await (await SharedPreferences.getInstance())
          .setStringList(storageKey, values)) {
        throw StateError('Storage full');
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Design saved for this session only.')));
      }
    }
  }

  Widget choices(String title, List<String> labels, int unit) {
    final value = (styles[subject] ~/ unit) % labels.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: studioLabel),
      Wrap(spacing: 6, children: [
        for (final (i, label) in labels.indexed)
          ChoiceChip(
              showCheckmark: false,
              label: Text(unit == 9 && i > widget.level + 1
                  ? '$label · Lv ${i - 1}'
                  : label),
              selected: i == value,
              onSelected: unit == 9 && i > widget.level + 1
                  ? null
                  : (_) {
                      setState(() => styles[subject] += (i - value) * unit);
                      save();
                    })
      ]),
      const SizedBox(height: 8)
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final guide = designLesson(designNames[subject], styles[subject]);
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('Creative Studio')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: !ready
                        ? const CircularProgressIndicator()
                        : Column(children: [
                            Container(
                                height:
                                    (MediaQuery.sizeOf(context).height * .26)
                                        .clamp(100, 252),
                                margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22)),
                                child: Center(child: StudyArt(guide))),
                            Expanded(
                                child: ListView(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18),
                                    children: [
                                  DropdownButton<int>(
                                      isExpanded: true,
                                      value: subject,
                                      items: [
                                        for (final (i, name)
                                            in designNames.indexed)
                                          DropdownMenuItem(
                                              value: i, child: Text(name))
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => subject = v);
                                          save();
                                        }
                                      }),
                                  const SizedBox(height: 10),
                                  choices(
                                      'EYES', ['Bright', 'Wink', 'Closed'], 1),
                                  choices('EXPRESSION',
                                      ['Smile', 'Surprise', 'Grin'], 3),
                                  choices(
                                      'DECORATION',
                                      [
                                        'Sparkles',
                                        'Hearts',
                                        'Moon',
                                        'Planet',
                                        'Flower'
                                      ],
                                      9),
                                  const Text(
                                      'Your choices are saved for this artist and appear in the drawing steps.'),
                                ])),
                            Padding(
                                padding: const EdgeInsets.all(12),
                                child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                        minimumSize:
                                            const Size(double.infinity, 50),
                                        backgroundColor: studioAccent),
                                    onPressed: () =>
                                        Navigator.pop(context, guide),
                                    icon: const Icon(Icons.draw_outlined),
                                    label: Text('Draw ${guide.name}')))
                          ])))));
  }
}
