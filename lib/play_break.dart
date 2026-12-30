import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parental_gate.dart';

/// Lives above the navigator so changing activities keeps the same session.
class PlayBreak extends StatefulWidget {
  const PlayBreak({super.key, required this.prefix, required this.child});
  final String prefix;
  final Widget child;

  static Future<void> configure(BuildContext context, String name) async {
    final session = context.findAncestorStateOfType<_PlayBreakState>();
    if (session == null || !await showParentalGate(context) || !context.mounted) {
      return;
    }
    final minutes = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Break reminders for $name'),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text('Count time while the app is open. Drawing can continue after each reminder.'),
          ),
          for (final n in _PlayBreakState.options)
            ListTile(
              selected: session.minutes == n,
              leading: Icon(session.minutes == n ? Icons.check_circle : Icons.circle_outlined),
              title: Text(n == 0 ? 'Off' : '$n minutes'),
              onTap: () => Navigator.pop(ctx, n),
            ),
        ],
      ),
    );
    if (minutes == null || !session.mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setInt(session.storageKey, minutes)) {
        throw StateError('Storage unavailable');
      }
      if (session.mounted) session.reset(minutes);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the reminder.')),
        );
      }
    }
  }

  @override
  State<PlayBreak> createState() => _PlayBreakState();
}

class _PlayBreakState extends State<PlayBreak> with WidgetsBindingObserver {
  static const options = [0, 10, 20, 30];
  String get storageKey => '${widget.prefix}doodle.break.minutes';
  int minutes = 0;
  Timer? timer;
  final elapsed = Stopwatch();
  Duration remaining = Duration.zero;
  bool due = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    restore();
  }

  Future<void> restore() async {
    try {
      final value = (await SharedPreferences.getInstance()).get(storageKey);
      if (mounted && value is int && options.contains(value)) reset(value);
    } catch (_) {
      // Reminders are optional even when device storage is unavailable.
    }
  }

  void reset(int value) {
    timer?.cancel();
    elapsed.stop();
    minutes = value;
    remaining = Duration(minutes: minutes);
    if (due) setState(() => due = false);
    resume();
  }

  void resume() {
    if (minutes == 0 || due || elapsed.isRunning ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    elapsed..reset()..start();
    timer = Timer(remaining, () {
      elapsed.stop();
      setState(() => due = true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      resume();
    } else if (elapsed.isRunning) {
      timer?.cancel();
      remaining -= elapsed.elapsed;
      elapsed.stop();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    widget.child,
    if (due)
      SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Material(
            elevation: 6,
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Icon(Icons.spa_outlined),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: const Text('Stretch your hands and rest your eyes.'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      visualDensity: VisualDensity.standard,
                    ),
                    onPressed: () => reset(minutes),
                    child: const Text('Keep drawing'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
  ]);
}
