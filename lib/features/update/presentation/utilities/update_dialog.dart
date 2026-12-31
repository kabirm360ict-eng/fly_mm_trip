import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fly_mm_trip/core/constant/app_values.dart';
import '../../../../core/utilities/app_url_launcher.dart';
import '../../../../core/widgets/app_adaptive_alert_dialog.dart';
import '../bloc/version_bloc.dart';

void showUpdateDialog({required VersionState state, required BuildContext context}) {
  debugPrint("object state $state");
  if (state is AppPausedState) {
    appAdaptiveDialog(
      context: context,
      message: "This app is currently under maintenance. Please come back later",
      title: "Maintenance Mode",
      isDismissible: false,
      actions: [
        AdaptiveDialogAction(
          onPressed: () {
            exit(0);
          },
          text: "Close",
        ),
      ],
    );
  } else if (state is AppForceUpdateState) {
    appAdaptiveDialog(
      context: context,
      message: "You must update the app to proceed further",
      title: "Update Required",
      isDismissible: false,
      actions: [
        AdaptiveDialogAction(
          onPressed: () {
            launchAppUrl(type: UrlLauncherType.url, value: state.url);
          },
          text: "Update",
        ),
      ],
    );
  } else if (state is UpdateAvailableState) {
    appAdaptiveDialog(
      context: context,
      message: "${AppValues.appName} new version of the app is available. Would you like to update now?",
      title: "New Version Available",
      actions: [
        AdaptiveDialogAction(
          onPressed: () {
            Navigator.pop(context);
          },
          text: "Later",
        ),
        AdaptiveDialogAction(
          onPressed: () {
            launchAppUrl(type: UrlLauncherType.url, value: state.url);
          },
          text: "Update",
        ),
      ],
    );
  }
}
