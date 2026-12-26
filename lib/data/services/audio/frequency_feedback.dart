import 'dart:async';

/* Long enough to read the new frequency, short enough to find the title again soon */
const Duration _feedbackDuration = Duration(milliseconds: 2500);

/// The answer of the notification to a press on "−" or "+": for a moment, the button is lit and the
/// new frequency takes the place of the title. Android draws the notification: without it, nothing
/// would tell the user that their press counted.
class FrequencyFeedback {
  FrequencyFeedback({required this.onChanged});

  /// Called when the feedback shows, changes or ends by itself.
  final void Function() onChanged;

  Timer? _timer;
  String? _litAction;
  String? _text;

  /// The action whose button is lit, null when none is.
  String? get litAction => _litAction;

  /// What takes the place of the title, null to show the title.
  String? get text => _text;

  /// Lights the button of [action] and shows [text]. Pressed again meanwhile, the time starts again.
  void show({required String action, required String text}) {
    _timer?.cancel();
    _timer = Timer(_feedbackDuration, _end);

    _litAction = action;
    _text = text;
    onChanged();
  }

  /// Forgets the feedback at once, without a call to [onChanged]: its track is no longer the current
  /// one, whose title is about to show.
  void cancel() {
    _timer?.cancel();
    _litAction = null;
    _text = null;
  }

  void _end() {
    cancel();
    onChanged();
  }
}
