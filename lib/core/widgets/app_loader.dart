import 'package:flutter/material.dart';

class AppLoader {
  static void showLoadingDialog(
    BuildContext context, {
    String message = 'Please wait...',
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(message),
          content: const LinearProgressIndicator(),
        ),
      ),
    );
  }

  //for loading widget
  static Widget showLoadingWidget(BuildContext context) =>
      CircularProgressIndicator(backgroundColor: Theme.of(context).splashColor);
}
