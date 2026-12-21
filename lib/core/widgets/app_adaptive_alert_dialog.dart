import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AdaptiveDialogAction {
  final String text;
  final VoidCallback onPressed;
  final bool isDestructive;
  final bool isDefault;

  AdaptiveDialogAction({
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
    this.isDefault = false,
  });
}

/// Displays adaptive alert dialogs that work on both iOS and Android platforms
Future<void> appAdaptiveDialog({
  required BuildContext context,
  String? title,
  required String message,
  List<AdaptiveDialogAction>? actions,
  bool barrierDismissible = true,
  bool isDismissible = true,
}) {
  final defaultActions = [
    AdaptiveDialogAction(
      text: 'Dismiss',
      onPressed: () => Navigator.of(context).pop(),
      isDestructive: false,
    ),
  ];

  final combinedActions = actions ?? defaultActions;
  final effectiveDismissible = barrierDismissible && isDismissible;

  if (Platform.isIOS) {
    return showCupertinoDialog(
      barrierDismissible: effectiveDismissible,
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(
          title ?? 'Sorry',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'SpaceGrotesk',
          ),
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            message,
            style: const TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
        ),
        actions: combinedActions.map((action) {
          return CupertinoDialogAction(
            onPressed: action.onPressed,
            isDestructiveAction: action.isDestructive,
            isDefaultAction: action.isDefault,
            child: Text(
              action.text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'SpaceGrotesk',
                color: action.isDestructive
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  } else {
    return showDialog(
      context: context,
      barrierDismissible: effectiveDismissible,
      builder: (context) => PopScope(
        canPop: effectiveDismissible,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !effectiveDismissible) {
            exit(0);
          }
        },
        child: AlertDialog(
          title: Text(
            title ?? 'Sorry',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(fontFamily: 'SpaceGrotesk'),
          ),
          actions: combinedActions.map((action) {
            return TextButton(
              onPressed: action.onPressed,
              style: TextButton.styleFrom(
                foregroundColor: action.isDestructive
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
              child: Text(
                action.text,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SpaceGrotesk',
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
