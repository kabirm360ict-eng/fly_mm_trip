import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDropdownField<T> extends StatelessWidget {
  final String? label;
  final String? placeholder;
  final Widget? prefixIcon;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final AutovalidateMode? autovalidateMode;

  const AppDropdownField({
    super.key,
    this.label,
    this.placeholder,
    this.prefixIcon,
    required this.items,
    this.value,
    this.onChanged,
    this.validator,
    this.autovalidateMode,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(left: 2.w, bottom: 4.h),
            child: Text(
              label!,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: cs.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ),
        DropdownButtonFormField<T>(
          // ignore: deprecated_member_use
          value: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          autovalidateMode: autovalidateMode,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
          style: TextStyle(fontSize: 13.sp, color: cs.onSurface),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.4),
              fontSize: 13.sp,
            ),
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 11.w),
                    child: prefixIcon,
                  )
                : null,
            prefixIconConstraints: BoxConstraints(minWidth: 44.w),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              vertical: 12.h,
              horizontal: 14.w,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: cs.primary, width: 1.3),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: cs.error.withValues(alpha: 0.7)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11.r),
              borderSide: BorderSide(color: cs.error, width: 1.3),
            ),
          ),
        ),
      ],
    );
  }
}
