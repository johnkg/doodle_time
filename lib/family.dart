import 'play_break.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'coach.dart';
import 'portfolio.dart';
import 'guides.dart';
import 'line_study.dart';
import 'studio_style.dart';

const avatars = [
  Icons.pets,
  Icons.rocket_launch,
  Icons.local_florist,
  Icons.sailing,
  Icons.auto_awesome,
  Icons.landscape
];
const goals = ['Build skills', 'Invent characters', 'Find inspiration'];
const experience = ['Beginner', 'Intermediate', 'Advanced'];

class Artist {
  const Artist(this.name,
      {this.avatar = 0, this.path = 0, this.level = 1, this.goal = 0});
  final String name;
  final int avatar, path, level, goal;
  DrawingGuide? suggestion(Set<String> done) {
    final available =
        lessonTracks[path].guides.where((g) => !done.contains(g.name));
    return available.where((g) => g.level == level).firstOrNull ??
        available.firstOrNull;
  }

  List<Object> encode() => [name, avatar, path, level, goal];
  factory Artist.decode(List a) => Artist(a[0],
      avatar: (a[1] as int).clamp(0, avatars.length - 1),
      path: (a[2] as int).clamp(0, lessonTracks.length - 1),
      level: (a[3] as int).clamp(1, 3),
      goal: (a[4] as int).clamp(0, goals.length - 1));
}

class Family extends ChangeNotifier {
  static const key = 'doodle.family.1';
  List<Artist> artists = [];
  int index = 0;
  String get prefix => temporary
      ? 'guest.'
      : index == 0
          ? ''
          : 'artist.$index.';
  Artist get current => artists[index];
  bool busy = false;
  bool temporary = false;
  Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      if (raw != null) {
        final data = jsonDecode(raw) as List;
        final saved = [for (final a in data[1]) Artist.decode(a)];
        if (saved.isEmpty || saved.length > 5) throw const FormatException();
        index = (data[0] as int).clamp(0, saved.length - 1);
        artists = saved;
      }
    } catch (_) {
      // Leave unreadable records untouched, including the legacy artist.
      temporary = true;
      artists = [const Artist('Guest')];
    }
    await _activate();
  }

  Future<void> _activate() async {
    final coach = CoachHistory(prefix);
    await coach.restore();
    CoachHistory.local = coach;
    Portfolio.scope = prefix;
  }

  Future<void> select(int id, {Artist? artist}) async {
    if (busy) return;
    busy = true;
    try {
      final next = List.of(artists);
      if (artist != null) {
        if (id == next.length && id < 5) {
          next.add(artist);
        } else {
          next[id] = artist;
        }
      }
      RangeError.checkValidIndex(id, next);
      final saved = await (await SharedPreferences.getInstance()).setString(
          key, jsonEncode([id, next.map((p) => p.encode()).toList()]));
      if (!saved) throw StateError('Could not save profile');
      artists = next;
      index = id;
      await _activate();
      notifyListeners();
    } finally {
      busy = false;
    }
  }
}

class SetupArtist extends StatefulWidget {
  const SetupArtist(this.family, this.id, {super.key});
  final Family family;
  final int id;
  @override
  State<SetupArtist> createState() => _SetupArtistState();
}

class _SetupArtistState extends State<SetupArtist> {
  int page = 0;
  late final fresh = widget.id == widget.family.artists.length;
  late final artist = fresh
      ? Artist('Artist ${widget.id + 1}', avatar: widget.id)
      : widget.family.artists[widget.id];
  late final name = TextEditingController(text: fresh ? '' : artist.name);
  late int avatar = artist.avatar,
      path = artist.path,
      level = artist.level,
      goal = artist.goal;
  bool saving = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save({bool skip = false}) async {
    if (saving) return;
    setState(() => saving = true);
    final text = name.text.trim();
    try {
      await widget.family.select(widget.id,
          artist: skip
              ? artist
              : Artist(text.isEmpty ? artist.name : text,
                  avatar: avatar, path: path, level: level, goal: goal));
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not save this profile. Check device storage.')));
      }
    }
  }

  Widget pick(int value, int selected, ValueChanged<int> onTap, String label,
          Widget art) =>
      Material(
          color: value == selected ? const Color(0xffd4eee6) : Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                  color:
                      value == selected ? studioAccent : Colors.transparent)),
          child: ListTile(
              leading: art,
              title: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: studioInk)),
              onTap: () => setState(() => onTap(value)),
              trailing: value == selected
                  ? const Icon(Icons.check_circle, color: studioAccent)
                  : null));
  @override
  Widget build(BuildContext context) {
    final first = widget.family.artists.isEmpty;
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('Doodle Time'), actions: [
          if (first)
            TextButton(
                onPressed: saving ? null : () => save(skip: true),
                child: const Text('Skip'))
        ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Column(children: [
                      LinearProgressIndicator(
                          value: (page + 1) / 3, color: studioAccent),
                      Expanded(
                          child: ListView(
                              key: ValueKey(page),
                              padding: const EdgeInsets.all(22),
                              children: [
                            Text('YOUR STUDIO   ·   ${page + 1} / 3',
                                style: studioLabel),
                            const SizedBox(height: 12),
                            Text(
                                [
                                  'Who\'s drawing?',
                                  'What inspires you?',
                                  'How do you like to learn?'
                                ][page],
                                style: studioTitle.copyWith(fontSize: 30)),
                            const SizedBox(height: 12),
                            if (page == 0) ...[
                              const Text(
                                  'Pick a symbol and a nickname. Your art and progress stay on this device.'),
                              SizedBox(
                                  height:
                                      (MediaQuery.sizeOf(context).height * .31)
                                          .clamp(150, 260),
                                  child: StudyArt(designGuides[[
                                    4,
                                    3,
                                    8,
                                    0,
                                    5,
                                    2
                                  ][avatar]])),
                              Center(
                                  child: Wrap(spacing: 6, children: [
                                for (final (i, icon) in avatars.indexed)
                                  IconButton.filledTonal(
                                      tooltip: [
                                        'Paw',
                                        'Rocket',
                                        'Flower',
                                        'Boat',
                                        'Stars',
                                        'Mountain'
                                      ][i],
                                      style: IconButton.styleFrom(
                                          backgroundColor: i == avatar
                                              ? studioAccent
                                              : Colors.white,
                                          foregroundColor: i == avatar
                                              ? Colors.white
                                              : studioAccent),
                                      onPressed: () =>
                                          setState(() => avatar = i),
                                      icon: Icon(icon))
                              ])),
                              const SizedBox(height: 16),
                              TextField(
                                  controller: name,
                                  maxLength: 18,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                      labelText: 'Nickname',
                                      hintText: artist.name,
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16)))),
                            ] else if (page == 1) ...[
                              const Text(
                                  'Choose your starting path. You can explore all nine anytime.'),
                              for (final (i, t) in lessonTracks.indexed)
                                Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: pick(
                                        i,
                                        path,
                                        (v) => path = v,
                                        t.name,
                                        SizedBox.square(
                                            dimension: 48,
                                            child: StudyArt(t.guides.last)))),
                            ] else ...[
                              const Text(
                                  'Starting level for your recommendations'),
                              Wrap(spacing: 6, children: [
                                for (final (i, label) in experience.indexed)
                                  ChoiceChip(
                                      label: Text(label),
                                      selected: i + 1 == level,
                                      onSelected: (_) =>
                                          setState(() => level = i + 1))
                              ]),
                              const SizedBox(height: 20),
                              const Text('Your favorite activity'),
                              for (final (i, label) in goals.indexed)
                                Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: pick(
                                        i,
                                        goal,
                                        (v) => goal = v,
                                        label,
                                        Icon(
                                            [
                                              Icons.school_outlined,
                                              Icons.gesture,
                                              Icons.menu_book
                                            ][i],
                                            color: studioAccent))),
                              const SizedBox(height: 18),
                              Builder(builder: (context) {
                                final guide =
                                    Artist('', path: path, level: level)
                                        .suggestion({})!;
                                return Material(
                                    color: const Color(0xffd4eee6),
                                    borderRadius: BorderRadius.circular(18),
                                    child: ListTile(
                                        leading: SizedBox.square(
                                            dimension: 55,
                                            child: StudyArt(guide)),
                                        title: Text('Try ${guide.name}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                        subtitle: Text(
                                            '${lessonTracks[path].name} · Find it in My progress')));
                              }),
                            ]
                          ])),
                      Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(children: [
                            if (page > 0)
                              IconButton(
                                  tooltip: 'Previous question',
                                  onPressed: () => setState(() => page--),
                                  icon: const Icon(Icons.arrow_back)),
                            Expanded(
                                child: FilledButton(
                                    style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 50),
                                        backgroundColor: studioAccent),
                                    onPressed: saving
                                        ? null
                                        : () {
                                            FocusScope.of(context).unfocus();
                                            if (page < 2) {
                                              setState(() => page++);
                                            } else {
                                              save();
                                            }
                                          },
                                    child: Text(page < 2
                                        ? 'Continue'
                                        : fresh
                                            ? 'Start drawing'
                                            : 'Save preferences')))
                          ]))
                    ])))));
  }
}

class Profiles extends StatelessWidget {
  const Profiles(this.family, {super.key});
  final Family family;
  @override
  Widget build(BuildContext context) {
    void edit(int id) => Navigator.push(
        context, MaterialPageRoute(builder: (_) => SetupArtist(family, id)));
    return Scaffold(
        backgroundColor: studioPaper,
        appBar: AppBar(title: const Text('Family profiles')),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Who\'s drawing?', style: studioTitle),
          const Text(
              'Up to five artists share this device. Tap a name to switch, or the pencil to edit.'),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: const Text("Break reminders"),
            subtitle: Text("Grown-ups · ${family.current.name}"),
            onTap: () => PlayBreak.configure(context, family.current.name),
          ),
          for (final (i, a) in family.artists.indexed)
            Card(
                color:
                    i == family.index ? const Color(0xffd4eee6) : Colors.white,
                child: ListTile(
                    leading: Icon(avatars[a.avatar], color: studioAccent),
                    title: Text(a.name),
                    subtitle: Text(
                        '${lessonTracks[a.path].name} · ${experience[a.level - 1]}'),
                    trailing: IconButton(
                        tooltip: 'Edit ${a.name}',
                        onPressed: () => edit(i),
                        icon: const Icon(Icons.edit_outlined)),
                    onTap: () async {
                      try {
                        if (i != family.index) await family.select(i);
                        if (context.mounted) {
                          Navigator.popUntil(context, (r) => r.isFirst);
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Could not switch profile.')));
                        }
                      }
                    })),
          if (family.artists.length < 5)
            OutlinedButton.icon(
                onPressed: () => edit(family.artists.length),
                icon: const Icon(Icons.add),
                label: const Text('Add artist'))
        ])));
  }
}
