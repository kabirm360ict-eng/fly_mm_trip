import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constant/app_colors.dart';

enum AppAlertType { warning, danger, success, info }

class AppAlertDialog extends StatelessWidget {
  final AppAlertType type;
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final IconData? icon;

  const AppAlertDialog({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.onConfirm,
    this.cancelText = 'Cancel',
    this.onCancel,
    this.icon,
  });

  static Future<void> show(
    BuildContext context, {
    required AppAlertType type,
    required String title,
    required String message,
    required String confirmText,
    required VoidCallback onConfirm,
    String cancelText = 'Cancel',
    VoidCallback? onCancel,
    IconData? icon,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => AppAlertDialog(
        type: type,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        icon: icon,
      ),
    );
  }

  _AlertConfig _config() {
    switch (type) {
      case AppAlertType.warning:
        return _AlertConfig(
          color: AppColors.seed,
          bgColor: AppColors.seed.withValues(alpha: 0.1),
          icon: icon ?? Icons.warning_amber_rounded,
        );
      case AppAlertType.danger:
        return _AlertConfig(
          color: AppColors.seed,
          bgColor: AppColors.seed.withValues(alpha: 0.1),
          icon: icon ?? Icons.delete_outline_rounded,
        );
      case AppAlertType.success:
        return _AlertConfig(
          color: const Color(0xFF10B981),
          bgColor: const Color(0xFFD1FAE5),
          icon: icon ?? Icons.check_circle_outline_rounded,
        );
      case AppAlertType.info:
        return _AlertConfig(
          color: AppColors.seed,
          bgColor: AppColors.seed.withValues(alpha: 0.1),
          icon: icon ?? Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cfg = _config();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      elevation: 0,
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Centered Icon Badge
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(color: cfg.bgColor, shape: BoxShape.circle),
              child: Icon(cfg.icon, size: 28.sp, color: cfg.color),
            ),
            SizedBox(height: 16.h),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, height: 1.25),
            ),
            SizedBox(height: 8.h),

            // Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, height: 1.45),
            ),
            SizedBox(height: 24.h),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44.h,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onCancel?.call();
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        cancelText,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: SizedBox(
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cfg.color,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        confirmText,
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertConfig {
  final Color color;
  final Color bgColor;
  final IconData icon;

  const _AlertConfig({required this.color, required this.bgColor, required this.icon});
}
