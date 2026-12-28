import 'dart:convert';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'guides.dart';
import 'lesson_practice.dart';
import 'portfolio.dart';

/// Keep Master challenges separate from guided attempts at the same picture.
class LessonDraft {
  static String get prefix => '${Portfolio.scope}doodle.lesson.1.';

  static Future<({DrawingGuide guide, int step, bool master})?> latest() async {
    final scope = prefix;
    final prefs = await SharedPreferences.getInstance();
    ({DrawingGuide guide, int step, bool master})? result;
    int newest = 0;
    for (final key in prefs.getKeys().where((k) => k.startsWith(scope))) {
      try {
        final master = key.startsWith('${scope}master.');
        final name = key.substring(key.indexOf('.', scope.length) + 1);
        final guide = drawingGuides.where((g) => g.name == name).firstOrNull;
        if (guide == null) continue;
        // Only inspect the small header, even for drawings with many strokes.
        final raw = prefs.getString(key)!;
        final time = int.parse(raw.substring(0, raw.indexOf('\n')));
        if (time <= newest) continue;
        final step =
            int.parse(raw.substring(raw.indexOf('[') + 1, raw.indexOf(',')));
        if (step < 0 || step >= guide.steps.length) continue;
        newest = time;
        result = (guide: guide, step: step, master: master);
      } catch (_) {
        // One invalid draft should not hide the others.
      }
    }
    return result;
  }

  LessonDraft(DrawingGuide guide, bool independent)
      : key = '$prefix${independent ? "master" : "guided"}.${guide.name}',
        count = guide.steps.length;

  final String key;
  final int count;
  final layers = <List<PracticeStroke>>[];
  int step = 0, furthest = 0;
  bool paper = false, drawing = false, interactive = false, hints = true;

  static int coordinate(double n) => (n * 100).round();
  String encode(List<List<PracticeStroke>> strokes) {
    final body = jsonEncode([
      step,
      furthest,
      paper,
      drawing,
      interactive,
      hints,
      for (final layer in strokes)
        [
          for (final line in layer)
            [
              for (final point in line) ...[
                coordinate(point.dx),
                coordinate(point.dy)
              ]
            ]
        ]
    ]);
    return '${DateTime.now().microsecondsSinceEpoch}\n$body';
  }

  Future<bool> read() async {
    try {
      final data = (await SharedPreferences.getInstance()).getString(key);
      if (data == null) return false;
      final values = jsonDecode(data.substring(data.indexOf('\n') + 1)) as List;
      if (values.length != count + 6) return false;
      step = values[0];
      furthest = values[1];
      if (step < 0 || step >= count || furthest < 0 || furthest >= count) {
        return false;
      }
      paper = values[2];
      drawing = values[3];
      interactive = values[4];
      hints = values[5];
      for (final layer in values.skip(6)) {
        final strokes = <PracticeStroke>[];
        for (final line in layer as List) {
          final xy = (line as List).cast<int>();
          if (xy.isEmpty ||
              xy.length.isOdd ||
              xy.any((n) => n < 0 || n > 10000)) {
            return false;
          }
          strokes.add([
            for (int i = 0; i < xy.length; i += 2)
              Offset(xy[i] / 100, xy[i + 1] / 100)
          ]);
        }
        layers.add(strokes);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> write(String? data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await (data == null
          ? prefs.remove(key)
          : prefs.setString(key, data));
    } catch (_) {
      return false;
    }
  }
}
