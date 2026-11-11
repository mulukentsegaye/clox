import 'package:flutter/material.dart';

/// A scroll-safe tactile touch feedback widget.
/// Instead of a water-ripple animation radiating outward from the touch coordinate,
/// this applies a smooth, uniform micro-scale depression and uniform surface highlight.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final double pressedOpacity;
  final Duration duration;
  final BorderRadius? borderRadius;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.98,
    this.pressedOpacity = 0.94,
    this.duration = const Duration(milliseconds: 100),
    this.borderRadius,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveScale = _isPressed ? widget.pressedScale : 1.0;
    final effectiveOpacity = _isPressed ? widget.pressedOpacity : 1.0;
    final radius = widget.borderRadius ?? BorderRadius.circular(12);

    return AnimatedScale(
      scale: effectiveScale,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: effectiveOpacity,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory, // Disables expanding water ripple
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onHighlightChanged: (highlighted) {
              if (mounted) {
                setState(() => _isPressed = highlighted);
              }
            },
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
