// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widget buildSearchTextField({
//   required BuildContext context,
//   required TextEditingController controller,
//   required ValueNotifier<String> searchNotifier,
//   String hintText = 'Search...',
//   bool autofocus = false,
//   ValueChanged<String>? onChanged,
//   VoidCallback? onClear,
//   Widget? prefixIcon,
//   Widget? suffixIcon,
//   double borderRadius = 12,
//   EdgeInsetsGeometry? contentPadding,
//   TextInputType? keyboardType,
//   Color? fillColor,
// }) {
//   final cs = Theme.of(context).colorScheme;

//   return TextField(
//     controller: controller,
//     autofocus: autofocus,
//     keyboardType: keyboardType,
//     onChanged: onChanged,
//     decoration: InputDecoration(
//       hintText: hintText,
//       hintStyle: TextStyle(fontSize: 12.sp, color: cs.outline),
//       prefixIcon: prefixIcon ?? Icon(Icons.search, size: 18.sp, color: cs.outline),
//       suffixIcon: suffixIcon ??
//           ValueListenableBuilder<String>(
//             valueListenable: searchNotifier,
//             builder: (_, q, __) {
//               if (q.isEmpty) {
//                 return const SizedBox.shrink();
//               }
//               return GestureDetector(
//                 onTap: () {
//                   controller.clear();
//                   searchNotifier.value = '';
//                   onClear?.call();
//                 },
//                 child: Icon(Icons.close, size: 16.sp, color: cs.outline),
//               );
//             },
//           ),

//       contentPadding:
//           contentPadding ??
//           EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(borderRadius.r),
//         borderSide: BorderSide(color: cs.outline),
//       ),

//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(borderRadius.r),
//         borderSide: BorderSide(color: cs.outline),
//       ),

//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(borderRadius.r),
//         borderSide: BorderSide(color: cs.primary),
//       ),

//       filled: true,
//       fillColor: fillColor ?? cs.surface,
//     ),
//   );
// }
