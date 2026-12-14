import 'package:flutter/material.dart';
import 'package:pets/util/NavigatorObserver/Navigator_observe.dart';

/// Rebuilds everything below it from scratch — cubits, navigator and every
/// screen — so a language change reaches all pages and reloads data in the
/// new language, like a restart without leaving the app.
class RestartApp extends StatefulWidget {
  const RestartApp({super.key, required this.child});

  final Widget child;

  /// True during the launch that follows [restart]; the splash reads it to
  /// skip the cold-start work (session check, push token) and go straight on.
  static bool isRestart = false;

  static void restart(BuildContext context) {
    isRestart = true;
    context.findAncestorStateOfType<_RestartAppState>()?._restart();
  }

  @override
  State<RestartApp> createState() => _RestartAppState();
}

class _RestartAppState extends State<RestartApp> {
  Key _key = UniqueKey();

  void _restart() => setState(() {
    _key = UniqueKey();
    // A reused GlobalKey would carry the old navigator (and its screens)
    // over into the new tree, so the app gets a fresh one.
    NavigationService.navigatorKey = GlobalKey<NavigatorState>();
  });

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
