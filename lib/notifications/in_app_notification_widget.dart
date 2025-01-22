
import "package:flutter/material.dart";

class InAppNotificationWidget extends StatefulWidget {
  const InAppNotificationWidget({
    super.key,
    this.fullDuration = const Duration(seconds: 1),
    this.disappearDuration = const Duration(milliseconds: 500),
    required this.child,
  });

  final Duration fullDuration;
  final Duration disappearDuration;
  final Widget child;

  @override
  _InAppNotificationWidgetState createState() => _InAppNotificationWidgetState();
}

class _InAppNotificationWidgetState extends State<InAppNotificationWidget> {
  double opacity = 0;

  @override
  void initState() {
    super.initState();

    // Update opacity over time
    Future.delayed(Duration.zero, () => setState(() => opacity = 1));
    if (widget.fullDuration > widget.disappearDuration) {
      Future.delayed(
        widget.fullDuration - widget.disappearDuration,
        () => setState(() => opacity = 0),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: opacity,
      duration: widget.disappearDuration,
      child: widget.child,
    );
  }
}
