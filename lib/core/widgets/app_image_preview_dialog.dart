import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppImagePreviewDialog {
  static void show(
    BuildContext context, {
    String? imageUrl,
    File? imageFile,
  }) {
    final hasNetwork = imageUrl != null && imageUrl.trim().isNotEmpty;
    final hasFile = imageFile != null;

    if (!hasNetwork && !hasFile) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (dialogContext) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                // Dismiss on background tap
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(dialogContext).pop(),
                  child: const SizedBox.expand(),
                ),

                // Centered Interactive Image
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4.0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: hasFile
                            ? Image.file(imageFile, fit: BoxFit.contain)
                            : CachedNetworkImage(
                                imageUrl: imageUrl!,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => Container(
                                  height: 250.h,
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(color: Colors.white),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  height: 250.h,
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.broken_image_rounded, size: 50.sp, color: Colors.white70),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'Failed to load image',
                                        style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),

                // Close Button
                Positioned(
                  top: 12.h,
                  right: 12.w,
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(Icons.close_rounded, size: 24.sp),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
