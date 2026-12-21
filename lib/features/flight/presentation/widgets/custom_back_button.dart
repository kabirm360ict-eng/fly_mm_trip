import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBackButton extends StatelessWidget {
  final bool isDarkTheme;
  const CustomBackButton({super.key, this.isDarkTheme = true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: isDarkTheme
              ? Colors.white.withValues(alpha: 0.2)
              : Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.arrow_back_ios_new,
          color: isDarkTheme ? Colors.white : Colors.black87,
          size: 20.sp,
        ),
      ),
    );
  }
}
