import 'package:flutter/material.dart';

/* Long enough to read the message and decide, without covering the bottom of the page for too long */
const Duration _durationWithAction = Duration(seconds: 8);
const Duration _durationWithoutAction = Duration(seconds: 4);

/// The messenger of the whole application: the messages of the playback, which no screen asked
/// for, are shown through it.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey = GlobalKey();

/// Shows a message at the bottom of the screen, if the widget is still displayed.
void showMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  if (!context.mounted) return;

  _show(ScaffoldMessenger.of(context), message, action);
}

/// Shows a message at the bottom of the screen, whatever the screen.
void showGlobalMessage(String message) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) return;

  _show(messenger, message, null);
}

void _show(
  ScaffoldMessengerState messenger,
  String message,
  SnackBarAction? action,
) {
  final hasAction = action != null;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        duration: hasAction ? _durationWithAction : _durationWithoutAction,

        /* By default, a message with an action never disappears */
        persist: false,
        showCloseIcon: hasAction,
      ),
    );
}
