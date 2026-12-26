import 'package:flutter/material.dart';

/* Long enough to be noticed, short enough to follow quick presses */
const Duration _pulseDuration = Duration(milliseconds: 700);

/// Where the pulse of a [ChangePulse] stands.
class PulseState {
  const PulseState({
    required this.increaseStrength,
    required this.decreaseStrength,
  });

  /// From 1 when the value has just gone up, to 0 when nothing shows anymore.
  final double increaseStrength;

  /// From 1 when the value has just gone down, to 0 when nothing shows anymore.
  final double decreaseStrength;

  double get strength => increaseStrength + decreaseStrength;
}

/// Pulses for a moment each time [value] changes: the user sees that their press counted, and
/// each of their presses when they press several times. Give it a new key when it shows the value
/// of something else, which is not a change.
class ChangePulse extends StatefulWidget {
  const ChangePulse({super.key, required this.value, required this.builder});

  final int value;
  final Widget Function(BuildContext context, PulseState pulse) builder;

  @override
  State<ChangePulse> createState() => _ChangePulseState();
}

class _ChangePulseState extends State<ChangePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _pulseDuration,
    value: 1,
  );
  bool _isIncrease = true;

  @override
  void didUpdateWidget(ChangePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;

    _isIncrease = widget.value > oldWidget.value;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PulseState _buildPulseState() {
    /* Strong at first, then fading faster and faster */
    final strength = 1 - Curves.easeIn.transform(_controller.value);

    return PulseState(
      increaseStrength: _isIncrease ? strength : 0,
      decreaseStrength: _isIncrease ? 0 : strength,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _buildPulseState()),
    );
  }
}
