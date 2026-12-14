import 'package:flutter/widgets.dart';

/// Runs [onOpen] once each time this widget is put on screen, so a page
/// fetches its own data when it's opened (and again when it's reopened)
/// instead of the app loading everything up front.
class LoadOnOpen extends StatefulWidget {
  final void Function(BuildContext context) onOpen;
  final Widget child;

  const LoadOnOpen({super.key, required this.onOpen, required this.child});

  @override
  State<LoadOnOpen> createState() => _LoadOnOpenState();
}

class _LoadOnOpenState extends State<LoadOnOpen> {
  @override
  void initState() {
    super.initState();
    widget.onOpen(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
