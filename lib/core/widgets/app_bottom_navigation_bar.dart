// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hugeicons/hugeicons.dart';

// import '../constant/app_icons.dart';

// final ValueNotifier<int> homeBottomNavIndex = ValueNotifier<int>(0);

// class AppBottomNavBar extends StatelessWidget {
//   const AppBottomNavBar({super.key});

//   static final _items = [
//     _NavItem(icon: AppIcons.home, label: "Home"),
//     _NavItem(icon: AppIcons.blog, label: "Blogs"),
//     // _NavItem(icon: AppIcons.offer, label: "Offers"),
//     _NavItem(icon: AppIcons.support, label: "Support"),
//     _NavItem(icon: AppIcons.setting, label: "Accounts"),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final bottomPadding = MediaQuery.of(context).padding.bottom;
//     final cs = Theme.of(context).colorScheme;

//     return ValueListenableBuilder<int>(
//       valueListenable: homeBottomNavIndex,
//       builder: (context, currentIndex, _) {
//         return Container(
//           margin: EdgeInsets.only(
//             left: 16.w,
//             right: 16.w,
//             bottom: bottomPadding > 0 ? bottomPadding - 8.h : 12.h,
//           ),
//           height: 62.h,
//           decoration: BoxDecoration(
//             color: cs.surface,
//             borderRadius: BorderRadius.circular(32.r),
//             boxShadow: [
//               BoxShadow(
//                 color: cs.outline.withValues(alpha: 0.15),
//                 blurRadius: 4,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//             border: Border.all(
//               color: cs.outline.withValues(alpha: .15),
//               width: 1,
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: _items.asMap().entries.map((entry) {
//               final index = entry.key;
//               final item = entry.value;
//               final isSelected = currentIndex == index;

//               return GestureDetector(
//                 onTap: () {
//                   HapticFeedback.lightImpact();
//                   homeBottomNavIndex.value = index;
//                 },
//                 behavior: HitTestBehavior.opaque,
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 250),
//                   curve: Curves.easeInOut,
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 12.w,
//                     vertical: 8.h,
//                   ),
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? cs.primary.withValues(alpha: 0.1)
//                         : Colors.transparent,
//                     borderRadius: BorderRadius.circular(24.r),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       HugeIcon(
//                         icon: item.icon,
//                         color: isSelected ? cs.primary : Colors.grey.shade400,
//                         size: 22.sp,
//                       ),
//                       AnimatedSize(
//                         duration: const Duration(milliseconds: 250),
//                         curve: Curves.easeInOut,
//                         child: isSelected
//                             ? Padding(
//                                 padding: EdgeInsets.only(left: 6.w),
//                                 child: Text(
//                                   item.label,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.w700,
//                                     color: cs.primary,
//                                   ),
//                                 ),
//                               )
//                             : const SizedBox.shrink(),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//         );
//       },
//     );
//   }
// }

// class _NavItem {
//   final List<List<dynamic>> icon;
//   final String label;
//   const _NavItem({required this.icon, required this.label});
// }
