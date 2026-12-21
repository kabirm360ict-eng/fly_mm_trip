import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constant/app_sizes.dart';

Widget buildDropdownField({
  required BuildContext context,
  required String label,
  required String? value,
  required String hint,
  required List<String> items,
  required Function(String?) onChanged,
  String? Function(String?)? validator,
  AutovalidateMode? autovalidateMode,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label.isNotEmpty) ...[
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 6.h),
      ],
      DropdownButtonFormField<String>(
        isExpanded: true,
        // ignore: deprecated_member_use
        value: items.contains(value) ? value : null,
        autovalidateMode: autovalidateMode,
        hint: Text(
          hint,
          style: TextStyle(fontSize: 13.sp),
          overflow: TextOverflow.ellipsis,
        ),
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(fontSize: 13.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 12.h,
          ),
          filled: true,
          fillColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.03),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius.r),
            borderSide: BorderSide.none,
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius.r),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.7),
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius.r),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.error,
              width: 1.3,
            ),
          ),
          errorStyle: TextStyle(
            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.8),
            fontSize: 11.sp,
          ),
        ),
      ),
    ],
  );
}
