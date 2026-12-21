import 'package:flutter/material.dart';
import '../utilities/custom_snackbar.dart';

class AppShowMessage {
  static void snackbar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    CustomSnackBar.show(context: context, message: message, isError: isError);
  }

  static Future<void> dialog(
    BuildContext context, {
    required String message,
    String title = 'Sorry',
    bool isDismissible = true,
    List<Widget>? actions,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) => PopScope(
        canPop: isDismissible,
        child: AlertDialog(
          // constraints: BoxConstraints(maxWidth: 800.w, maxHeight: 600.h),
          title: Text(title),
          content: SingleChildScrollView(child: Text(message)),
          actions:
              actions ??
              [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Dismiss'),
                ),
              ],
        ),
      ),
    );
  }

  static Future<void> deleteConfirmationDialog({
    required BuildContext context,
    required VoidCallback onDelete,
    String message = "Are you sure you want to delete this item?",
    String title = "Delete Confirmation",
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  //error message widget
  static Widget errorWidget(String message) {
    return Center(child: Text(message));
  }
}
