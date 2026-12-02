// Nassreddin — new file. Press feedback shared by discs, tiles and bubble
// tiles: the child sinks to 97% while the finger is down and springs back
// (premium follow-up, 2026-11-28). Wraps, never replaces, the InkWell.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

class Pressable extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double pressedScale;

  const Pressable({super.key, required this.child, this.enabled = true, this.pressedScale = 0.97});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (!widget.enabled || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (widget.enabled) HapticFeedback.lightImpact();
        _set(true);
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
