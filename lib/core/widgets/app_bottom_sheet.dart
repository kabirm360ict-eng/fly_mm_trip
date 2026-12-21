import 'package:flutter/material.dart';
import '../constant/app_sizes.dart';

class AppBottomSheet {
  static void show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Widget child,
    VoidCallback? onConfirm,
    VoidCallback? onClose,
    String confirmLabel = "Confirm",
    bool isDismissible = true,
    bool showConfirmButton = true,
  }) {
    showModalBottomSheet(
      context: context,
      isDismissible: isDismissible,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
        child: AppBottomSheetContent(
          title: title,
          subtitle: subtitle,
          onConfirm: onConfirm,
          confirmLabel: confirmLabel,
          showConfirmButton: showConfirmButton,
          child: child,
        ),
      ),
    ).then((_) => onClose?.call());
  }

  static Widget buildContent({
    required String title,
    required String subtitle,
    required Widget child,
    VoidCallback? onConfirm,
    String confirmLabel = "Confirm",
    bool showConfirmButton = true,
  }) {
    return AppBottomSheetContent(
      title: title,
      subtitle: subtitle,
      onConfirm: onConfirm,
      confirmLabel: confirmLabel,
      showConfirmButton: showConfirmButton,
      child: child,
    );
  }
}

class AppBottomSheetContent extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onConfirm;
  final String confirmLabel;
  final bool showConfirmButton;

  const AppBottomSheetContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.onConfirm,
    required this.confirmLabel,
    required this.showConfirmButton,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 18, right: 18, top: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: AppSizes.paddingBody),
            Flexible(
              child: SingleChildScrollView(padding: const EdgeInsets.only(bottom: 20), child: child),
            ),
            if (showConfirmButton) ...[
              const SizedBox(height: AppSizes.paddingBody),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: onConfirm,
                  child: Text(confirmLabel),
                ),
              ),
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
