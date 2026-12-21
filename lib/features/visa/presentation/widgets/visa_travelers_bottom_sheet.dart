import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';

class VisaTravelersBottomSheet {
  static Future<void> show(
    BuildContext context, {
    required ValueNotifier<int> adultsCount,
    required ValueNotifier<int> childrenCount,
    required ValueNotifier<int> infantsCount,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            bool canAddMore() => (adultsCount.value + childrenCount.value + infantsCount.value) < 9;

            return SafeArea(
              top: false,
              bottom: true,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h + MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Select Travelers",
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 20.h),

                    // Adults
                    CounterRow(
                      title: "Adults",
                      subtitle: "12+ years",
                      count: adultsCount.value,
                      onIncrement: canAddMore() ? () => setModalState(() => adultsCount.value++) : null,
                      onDecrement: adultsCount.value > 1 ? () => setModalState(() => adultsCount.value--) : null,
                    ),

                    // Children
                    CounterRow(
                      title: "Children",
                      subtitle: "2-11 years",
                      count: childrenCount.value,
                      onIncrement: canAddMore() ? () => setModalState(() => childrenCount.value++) : null,
                      onDecrement: childrenCount.value > 0 ? () => setModalState(() => childrenCount.value--) : null,
                    ),

                    // Infants
                    CounterRow(
                      title: "Infants",
                      subtitle: "Under 2 years",
                      count: infantsCount.value,
                      onIncrement: (canAddMore() && infantsCount.value < adultsCount.value) ? () => setModalState(() => infantsCount.value++) : null,
                      onDecrement: infantsCount.value > 0 ? () => setModalState(() => infantsCount.value--) : null,
                    ),

                    SizedBox(height: 30.h),
                    SizedBox(
                      width: double.infinity,
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "DONE",
                          style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class CounterRow extends StatelessWidget {
  final String title, subtitle;
  final int count;
  final VoidCallback? onIncrement, onDecrement;

  const CounterRow({super.key, required this.title, required this.subtitle, required this.count, this.onIncrement, this.onDecrement});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey),
              ),
            ],
          ),
          Row(
            children: [
              CounterBtn(icon: Icons.remove, onTap: onDecrement),
              SizedBox(width: 15.w),
              SizedBox(
                width: 20.w,
                child: Center(
                  child: Text(
                    "$count",
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
              ),
              SizedBox(width: 15.w),
              CounterBtn(icon: Icons.add, onTap: onIncrement),
            ],
          ),
        ],
      ),
    );
  }
}

class CounterBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const CounterBtn({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    bool isEnabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(color: isEnabled ? AppColors.seedLightest : Colors.grey.shade100, borderRadius: BorderRadius.circular(8.r)),
        child: Icon(icon, size: 18.sp, color: isEnabled ? AppColors.seed : Colors.grey),
      ),
    );
  }
}
