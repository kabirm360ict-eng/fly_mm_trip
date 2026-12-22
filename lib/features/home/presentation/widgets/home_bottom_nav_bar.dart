import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/navigation_service.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;

  const HomeBottomNavBar({super.key, required this.currentIndex, this.onIndexChanged});

  void _handleNavigation(BuildContext context, int targetIndex) {
    if (currentIndex == targetIndex) return;
    HapticFeedback.selectionClick();

    if (onIndexChanged != null) {
      if (targetIndex == 2 && !AuthService.isLoggedIn) {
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
        Navigator.pushReplacementNamed(context, AppRoutes.offerPage);
        break;
      case 2:
        if (!AuthService.isLoggedIn) {
          Navigator.pushNamed(context, AppRoutes.signIn, arguments: SignInPageArgs(targetRoute: AppRoutes.myBookingLists));
          return;
        }
        Navigator.pushReplacementNamed(context, AppRoutes.myBookingLists);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.accountPage);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: const Border(top: BorderSide(color: AppColors.borderLight, width: 1.0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 8.h),
          child: Row(
            children: [
              Expanded(child: _buildNavItem(context, index: 0, hugeIcon: HugeIcons.strokeRoundedHome01, label: "Home")),
              Expanded(child: _buildNavItem(context, index: 1, hugeIcon: HugeIcons.strokeRoundedDiscountTag02, label: "Offers")),
              Expanded(child: _buildNavItem(context, index: 2, hugeIcon: HugeIcons.strokeRoundedTicket01, label: "Bookings")),
              Expanded(child: _buildNavItem(context, index: 3, hugeIcon: HugeIcons.strokeRoundedUser, label: "Account")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, {required int index, required List<List<dynamic>> hugeIcon, required String label}) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.seed : AppColors.textSecondary;

    return GestureDetector(
      onTap: () => _handleNavigation(context, index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top subtle accent bar
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: isSelected ? 24.w : 0,
            height: 3.h,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.seed : Colors.transparent,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(3.r)),
            ),
          ),
          SizedBox(height: 6.h),
          // Soft pill container around the icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.seedLight : Colors.transparent,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: HugeIcon(icon: hugeIcon, color: color, size: 20.sp),
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.montserrat(
              color: color,
              fontSize: 10.5.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}
