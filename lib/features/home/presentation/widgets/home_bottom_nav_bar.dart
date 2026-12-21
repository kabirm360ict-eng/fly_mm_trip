import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;

  const HomeBottomNavBar({super.key, required this.currentIndex, this.onIndexChanged});

  void _handleNavigation(BuildContext context, int targetIndex) {
    if (currentIndex == targetIndex) return;

    if (onIndexChanged != null) {
      if (targetIndex == 1 && !AuthService.isLoggedIn) {
        Navigator.pushNamed(context, AppRoutes.signIn, arguments: SignInPageArgs(targetRoute: AppRoutes.myBookingLists));
        return;
      }
      onIndexChanged!(targetIndex);
      return;
    }

    switch (targetIndex) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
        break;
      case 1:
        if (!AuthService.isLoggedIn) {
          Navigator.pushNamed(context, AppRoutes.signIn, arguments: SignInPageArgs(targetRoute: AppRoutes.myBookingLists));
          return;
        }
        Navigator.pushReplacementNamed(context, AppRoutes.myBookingLists);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.offerPage);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.accountPage);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      margin: EdgeInsets.symmetric(horizontal: 22.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36.r),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.0),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, index: 0, hugeIcon: HugeIcons.strokeRoundedHome01, label: "Home"),
          _buildNavItem(context, index: 1, hugeIcon: HugeIcons.strokeRoundedTicket01, label: "My Bookings"),
          _buildNavItem(context, index: 2, hugeIcon: HugeIcons.strokeRoundedDiscountTag02, label: "Offers"),
          _buildNavItem(context, index: 3, hugeIcon: HugeIcons.strokeRoundedUser, label: "Account"),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, {required int index, required List<List<dynamic>> hugeIcon, required String label}) {
    final isSelected = currentIndex == index;
    final color = isSelected ? const Color(0xFFE52020) : const Color(0xFF475569);

    return GestureDetector(
      onTap: () => _handleNavigation(context, index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(icon: hugeIcon, color: color, size: 20.sp),
            SizedBox(height: 2.h),
            Text(
              label,
              style: GoogleFonts.montserrat(color: color, fontSize: 10.sp, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
