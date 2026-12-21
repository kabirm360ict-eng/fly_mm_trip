import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constant/app_colors.dart';

class CustomBottomBookingBar extends StatelessWidget {
  final String title;
  final String? price;
  final String? priceUnit;
  final String? originalPrice;
  final Widget? priceWidget;
  final String buttonText;
  final VoidCallback? onButtonPressed;
  final bool isLoading;
  final Widget? leading;
  final Widget? trailing;

  const CustomBottomBookingBar({
    super.key,
    this.title = 'Total Price',
    this.price,
    this.priceUnit,
    this.originalPrice,
    this.priceWidget,
    required this.buttonText,
    required this.onButtonPressed,
    this.isLoading = false,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, MediaQuery.of(context).padding.bottom + 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), offset: const Offset(0, -4), blurRadius: 16)],
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (leading != null)
            leading!
          else if (priceWidget != null)
            priceWidget!
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
                ),
                if (price != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        price!,
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, color: AppColors.seed),
                      ),
                      if (priceUnit != null && priceUnit!.isNotEmpty) ...[
                        SizedBox(width: 4.w),
                        Text(
                          priceUnit!,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 11.sp),
                        ),
                      ],
                    ],
                  ),
                if (originalPrice != null && originalPrice!.isNotEmpty)
                  Text(
                    originalPrice!,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 11.sp, decoration: TextDecoration.lineThrough),
                  ),
              ],
            ),
          if (trailing != null)
            trailing!
          else
            SizedBox(
              height: 42.h,
              child: ElevatedButton(
                onPressed: onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  elevation: 0,
                ),
                child: isLoading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                      )
                    : Text(
                        buttonText,
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}