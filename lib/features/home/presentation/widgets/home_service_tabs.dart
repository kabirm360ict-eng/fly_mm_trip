import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../app/routes/app_routes.dart';

class HomeServiceTabs extends StatelessWidget {
  final bool isSticky;

  const HomeServiceTabs({super.key, this.isSticky = false});

  @override
  Widget build(BuildContext context) {
    final services = [
      _ServiceItem(
        label: 'Flights',
        hugeIcon: HugeIcons.strokeRoundedAirplane01,
        color: const Color(0xFFE52020),
        onTap: () => Navigator.pushNamed(context, AppRoutes.flightSearchFormPage),
      ),
      _ServiceItem(
        label: 'Hotels',
        hugeIcon: HugeIcons.strokeRoundedBuilding03,
        color: const Color(0xFF2684FF),
        onTap: () => Navigator.pushNamed(context, AppRoutes.hotelSearchFormPage),
      ),
      _ServiceItem(
        label: 'Visa',
        hugeIcon: HugeIcons.strokeRoundedPassport,
        color: const Color(0xFF00A86B),
        onTap: () => Navigator.pushNamed(context, AppRoutes.visaSearchFormPage),
      ),
      _ServiceItem(
        label: 'Tour',
        hugeIcon: HugeIcons.strokeRoundedBeach02,
        color: const Color(0xFFFA7B1E),
        onTap: () => Navigator.pushNamed(context, AppRoutes.holidaySearchFormPage),
      ),
      // _ServiceItem(
      //   label: 'Umrah',
      //   hugeIcon: HugeIcons.strokeRoundedAlAqsaMosque,
      //   color: const Color(0xFF9D26FF),
      //   onTap: () => Navigator.pushNamed(context, AppRoutes.umrahPage),
      // ),
    ];

    if (isSticky) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        color: Colors.white,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: services.map((s) => _buildItem(context, s, isSticky: true)).toList()),
      );
    }

    return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: services.map((s) => _buildItem(context, s, isSticky: false)).toList());
  }

  Widget _buildItem(BuildContext context, _ServiceItem item, {required bool isSticky}) {
    final double boxSize = isSticky ? 36.w : 44.w;
    final double iconSize = isSticky ? 17.sp : 21.sp;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.circular(isSticky ? 10.r : 13.r),
                boxShadow: [BoxShadow(color: item.color.withValues(alpha: 0.25), blurRadius: isSticky ? 4 : 6, offset: const Offset(0, 2))],
              ),
              child: Center(
                child: HugeIcon(icon: item.hugeIcon, color: Colors.white, size: iconSize),
              ),
            ),
            SizedBox(height: isSticky ? 3.h : 5.h),
            Text(
              item.label,
              style: GoogleFonts.montserrat(
                color: const Color(0xFF0F172A),
                fontSize: isSticky ? 9.5.sp : 11.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceItem {
  final String label;
  final List<List<dynamic>> hugeIcon;
  final Color color;
  final VoidCallback onTap;

  _ServiceItem({required this.label, required this.hugeIcon, required this.color, required this.onTap});
}
