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

### Guided practice

In Interactive tutorial, a moving pencil shows the next unfinished section. Tap the play icon to repeat that section, or draw immediately to take over. Undo and redo work on the current step. Undoing a whole step with Retry can also be reversed with Redo.

After Check lines, open Compare lines. Drag across the picture to reveal the example or choose Overlay to fade the example behind your own marks. Only the current and earlier steps are shown.

Reopen an unfinished study to pick up at the same step. Home offers a shortcut to the most recent unfinished picture. Drafts stay on this device, separate for each artist and for guided and Master attempts. Paper mode saves your place. It does not capture marks made on paper.

### My studio

Open My studio on Home. Tap the window to switch between morning, sunset and moonlight, the lamp for desk lighting, or the cat to wake it. The easel displays your next path drawing or a saved artwork. Each artist keeps their own view, lighting and easel selection on this device. Tap the hand icon to hide or show markers.

Use the books for stories, the notebook for Sketchbook and the pencil cup for Creative Studio. The radio plays an original instrumental loop. Music starts off, continues while drawing and stops when switching artists. Pause it from the room or Home. The room gains flowers at level 2, star lights at level 3 and a patterned desk mat at level 5.

### Learn, practice and master

Select a path and open its course, or use the course button inside My studio. The nine paths group all 118 drawings into 28 skill units. Each unit has three stages.

1. Learn with a three-step technique exercise. Completed exercises carry across units.
2. Practice with one drawing, or two different drawings when there are four or more practice choices.
3. Master the skill on a separate subject. The on-screen guide starts hidden for each step. You can bring it back when needed or draw on paper. Review the final picture before finishing.

Completed drawings already in the artist's progress count toward the course. You can switch units, revisit any unlocked stage or follow the original drawing order from Home. The course opens at the first unfinished unit in that path.

### Artists and activities

- Pick a symbol, nickname, starting path, experience level and activity during setup. Skip uses the default artist. The first profile keeps the previous device drawings and progress.
- Tap the artist name on Home to add, switch or edit up to five local profiles. Each has its own canvas, gallery, path progress, coaching history and designs. Anyone using this device can switch artists.
- Creative Studio lets you choose a subject and change its eyes, expression and decoration before drawing. The preview, eight guided steps and tracing layer use the same choices. Progress counts the subject once across all variations.
- Drawing stories has three illustrated four-page adventures. Play a page again or enable the speaker to hear it aloud. Finish with a guided drawing.
- Open Challenges to see six themed collections. Each first lesson completion earns 20 XP and each first technique exercise earns 10 XP. Finish three different subjects in a collection to earn its sticker and 30 XP. Every 60 XP adds a level. Levels 2 and 3 unlock planet and flower decorations. Existing completions count automatically.

All 107 pictures have a Guide button in the gallery. Open any lesson directly, or use Drawing guide on an active coloring page to study without losing your work. Tap the reference thumbnail to zoom in and compare. Saved pictures retain their original outlines and fill regions.

All 118 lessons have eight illustrated drawing steps with automatic detail zoom, optional narration and a final self-check. The paths are Pencil Studio (4), Nature (22), Things (21), Animals (35), Scenery (18), Portraits (9), Anime (3), Characters (3) and Cute Objects (3). Pause the demonstration, drag the playback slider or switch to half speed. Choose Try it for on-screen practice with local stroke checks, On paper for self-review or Trace to work in Sketchbook. Practice checks highlight missing lines and suggest adjustments to size, shape and placement. Coverage measures how much of the guide you reached. Accuracy measures how closely your marks follow it. They do not assess paper drawings. Sketchbook and the paths share progress.

- The medal on Home opens My progress. Choose Beginner, Intermediate or Advanced, take the daily challenge, see milestone badges or continue a recommended subject.
- Sketchbook has pressure-sensitive strokes for compatible styluses, graphite texture, shading, a blending stump, soft erasing, two-finger pan and zoom, full-screen drawing and adjustable tracing opacity. Scroll the tool strip to reach stamps and brush sizes.
- In My progress, open Technique academy for 15 three-step exercises in proportions, perspective, shading, anatomy and texture. They have their own completion counts, separate from the 118 picture lessons.
- Select **Interactive tutorial** during a demonstration or practice. Start at the teal ring, follow the dots, then lift the pencil. The tutorial highlights the next unfinished section. Undo revisits a section and Exit tutorial keeps your strokes. Tap Check lines whenever you want feedback.
- After Check lines, open **AI drawing coach** to compare the current step with the guide. Tap Guide me through it to resume the tutorial where you need help. The coach reviews on-screen practice only.
- In Try it, follow the ring as you draw. Tap the lightbulb to mute live tips. Sketchbook offers the same ring for brush strokes over a tracing guide. Switch it off under Tracing opacity.
- Check lines records coverage, accuracy and the type of correction on this device. A retry replaces the previous result for that step. The coach keeps up to 24 results, uses the latest 12 to recommend practice and offers a harder drawing after three strong checks when available. A difficult step can slow the next demonstration. Tap the speed button to override it. You can open a suggested exercise and return to your drawing with the original strokes intact.
- Open the gallery icon in Sketchbook to save a draft or finished version. My drawings keeps local copies on this device. Tap a copy to resume, replay, scrub, compare or export. Finished in-app studies save the artist’s own strokes without helper lines. Paper studies record progress only.
- Web downloads and file sharing use the grown-up gate. Browsers without file sharing download the PNG. Clearing site data removes saved versions.
- Draw with finger/mouse: a fine pencil and 3 brush sizes, 5 graphite tones, 10 colors, rainbow brush
- Eraser (erases strokes only, never the coloring page)
- Stamps (emoji) - tap to place
- 107 outline coloring pictures with tap-to-fill areas from Home or Sketchbook → Pictures → Color a picture
- Learn to draw with 118 animated lessons in nine tracks. Replay a demonstration, work on paper, or turn on a tracing layer in the app. The tracing layer stays out of saved drawings.
- Scenery includes eighteen guided landscapes with matching coloring pages. Start with Ocean sunset and move on to Peaks.
- Pencil Studio introduces shadow (Sphere), contour (Pear), texture (Eye), and symmetry (Fox). The home card suggests the first unfinished study. Each study ends with a question to help learners check their work.
- Read-aloud: a speaker button reads each lesson step (flutter_tts; also auto-reads when Sounds and voice is on)
- Stickers: finishing a lesson shows a celebration, saves a ⭐ on that lesson, and counts toward "⭐ n/118" (shared_preferences)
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
- `lib/guides.dart`, `lib/pencil_course.dart`, `lib/guide_painter.dart` - step-by-step lessons (shapes per step) and the reference-picture painter
- `lib/academy.dart`, `lib/techniques.dart` - technique courses and guided exercises
- `lib/coach.dart`, `lib/lesson_practice.dart` - local practice history, recommendations, live tips and step checks
- `lib/board_painter.dart` - CustomPainter (paper, fills, strokes layer, outlines)
- `lib/draw_screen.dart`, `lib/paper_gestures.dart` - drawing UI and touch input
- `lib/portfolio.dart`, `lib/learning.dart` - saved versions, replay, comparison, courses and recommendations
- `lib/parental_gate.dart`, `lib/sound_service.dart`, `lib/speech_service.dart`, `lib/save_png_*.dart`
- `preview/index.html` - clickable HTML mock of the UI feel (not the real app)
- `docs/` - kids store checklist, privacy policy template

## Drawing coach

The coach uses a small on-device classifier for guided strokes. It compares the learner’s marks with the current step using size, center displacement and distances between sampled points. It uses the nearest learned prototype to suggest a correction for placement, size, gaps or uneven lines. Strong results, sparse input and uncertain predictions use measured feedback. Advice comes from written prompts. No image or stroke data leaves the device for inference.

To reproduce the model, run `flutter test --no-pub tool/train_coach.dart -r expanded` followed by `dart format lib/stroke_centers.dart`. The trainer uses a fixed seed, holds out every fifth picture and fits 12 k-means centers per class on 5,610 synthetic examples from guide paths and straight strokes. On 1,050 synthetic examples from held-out pictures, 1,003 classifications were correct, 17 abstained and 30 were incorrect. These figures do not measure performance on children's drawings.

## Add a drawing lesson

For each gallery picture, add a `DrawingGuide.picture(name, emoji, level)` to the catalog in `lib/guides.dart` and include its name in one learning path. Keep the existing order for daily drawings. Add a question to `studioChecks` in `lib/pencil_course.dart`.

The first step marks the width and height of the subject. Add the second step in `tool/construction.txt` using the picture name, construction shape and instruction separated by pipes. Use x/y pairs for connected lines or prefix the center and two radii with `o` for an oval or `a` for an upper arch. In `tool/lesson_plans.txt`, follow the picture name with six pipe-separated areas, each with an x/y anchor and a short instruction. All positions use a 100 × 100 square.

Run `python3 tool/lesson_paths.py` after updating the region maps or plans. The script follows the centerlines of the existing picture, groups strokes by their nearest anchor and writes `assets/coloring/lessons.json`. Review the steps and finished shapes with `RENDER_ART=/tmp/art flutter test test/render_art_test.dart`. Sphere and Eye are standalone pencil studies in `lib/pencil_course.dart`.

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
