# Doodle Time

Simple drawing + coloring app for kids 4-7. Flutter, tested first on web.

## Run

```bash
cd doodle_time
flutter create . --platforms=web,android,ios   # generates platform folders, keeps lib/ and pubspec.yaml
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

No Mac? Push to GitHub: `.github/workflows/ci.yml` runs analyze, test, and `flutter build web` in the
cloud and uploads the web build as an artifact. Android builds work on Windows/Linux/Mac. iOS needs a Mac
(or a cloud Mac service).

Live site: every push to `main` that passes CI is published to GitHub Pages at
https://johnkg.github.io/doodle_time/ (one-time setup: repo Settings > Pages > Source = GitHub Actions).

## Features

All 62 pictures have a Guide button in the gallery. Open any lesson directly, or use Drawing guide on an active coloring page to study without losing your work. Tap the reference thumbnail to zoom in and compare. Saved pictures retain their original outlines and fill regions.

All 64 lessons have four illustrated line drawing stages with zoom, optional narration and a final self-check. The paths are Pencil Studio (4), Nature (13), Things (12), Animals (26) and Scenery (9). Pause the demonstration, drag the playback slider or switch to half speed. Choose Try it for temporary on-screen practice with local stroke checks, On paper for self-review or Trace to work in Sketchbook. Practice checks compare strokes with the current guide and highlight missed areas. They do not assess paper drawings. Sketchbook and the paths share progress.

- Draw with finger/mouse: a fine pencil and 3 brush sizes, 5 graphite tones, 10 colors, rainbow brush
- Eraser (erases strokes only, never the coloring page)
- Stamps (emoji) - tap to place
- 62 outline coloring pictures with tap-to-fill areas from Home or Sketchbook → Pictures → Color a picture
- Learn to draw with 64 animated lessons in five tracks. Replay a demonstration, work on paper, or turn on a tracing layer in the app. The tracing layer stays out of saved drawings.
- Scenery includes nine guided landscapes with matching coloring pages. Start with Ocean sunset and move on to Peaks.
- Pencil Studio introduces shadow (Sphere), contour (Pear), texture (Eye), and symmetry (Fox). The home card suggests the first unfinished study. Each study ends with a question to help learners check their work.
- Read-aloud: a speaker button reads each lesson step (flutter_tts; also auto-reads when Sounds and voice is on)
- Stickers: finishing a lesson shows a celebration, saves a ⭐ on that lesson, and counts toward "⭐ n/64" (shared_preferences)
- Daily drawing: on an empty canvas a card shows "Today's drawing" (one lesson per calendar day, same on every device, no internet). Finishing it shows ⭐ Done today and builds a "🔥 n days in a row" streak (shown from 2 days). Day entries are stored as `day:YYYY-MM-DD` in the same progress set as lesson stickers
- Undo, redo, clear (with "Start over?" confirm)
- Autosave: your drawing is still there next launch (shared_preferences)
- Sounds for stamp and fill (generated tiny wav files in `assets/sounds/`)
- Grown-ups menu behind a math question: Save picture (web only for now), Sounds and voice on/off

## Layout

- `lib/models.dart` - tools and undoable ops (stroke, stamp, fill) with JSON
- `lib/drawing_controller.dart` - state, history, pointer logic, save/restore
- `lib/drawing_store.dart` - storage interface + shared_preferences impl
- `lib/pages.dart` - outline sheets, tap regions and legacy pages for saved drawings
- `lib/daily.dart` - pick today's lesson by date, day keys, streak
- `lib/guides.dart`, `lib/picture_guides.dart`, `lib/pencil_course.dart`, `lib/guide_painter.dart` - step-by-step lessons (shapes per step) and the reference-picture painter
- `lib/board_painter.dart` - CustomPainter (paper, fills, strokes layer, outlines)
- `lib/draw_screen.dart` - UI
- `lib/parental_gate.dart`, `lib/sound_service.dart`, `lib/speech_service.dart`, `lib/save_png_*.dart`
- `preview/index.html` - clickable HTML mock of the UI feel (not the real app)
- `docs/` - kids store checklist, privacy policy template

## Add a drawing lesson

Add a `_myGuide()` in `lib/guides.dart` returning `DrawingGuide(name, emoji, steps)`. Each `GuideStep` has a short
instruction and the shapes added in that step (100x100 space; use `_dot` for filled eyes/buttons). Append it to
`drawingGuides` wrapped as `_lv(level, _myGuide())` (1 easy, 2 medium, 3 harder). Include its name in exactly one lesson track. Keep steps simple: circle, square, triangle, line.

## Add coloring pictures

Append a numbered 1254 × 1254 PNG to `assets/coloring/` with nine pictures in
a 3 × 3 grid. Append nine unique names in row order to `tool/color_regions.py`.
With NumPy and opencv-python-headless installed, run
`python3 tool/color_regions.py` from the project root to regenerate `regions.json` and `bounds.json`.
For off-center subjects, set the source rectangle in `boxes` so the gallery,
canvas and fill map all use the same crop.
Inspect the filled montage from `test/render_art_test.dart` for open outlines.
Keep existing page names and region indices stable because saved drawings use both.

## Not done yet

- Save picture on Android/iOS (stub returns false; add a gallery/share package)
- Spoken prompt on the parental gate for pre-readers
- Never compiled by the author of this scaffold: first `flutter analyze` may show small errors, fix and move on
