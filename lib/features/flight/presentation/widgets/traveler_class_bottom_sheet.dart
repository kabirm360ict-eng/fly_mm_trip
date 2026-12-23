import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constant/app_colors.dart';

class TravelerClassBottomSheet {
  static Future<void> show(
    BuildContext context, {
    required ValueNotifier<int> adultsCount,
    required ValueNotifier<int> childrenCount,
    required ValueNotifier<int> infantsCount,
    required ValueNotifier<String> travelClass,
    required ValueNotifier<List<int?>> childAges,
    bool isStudentFare = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            bool canAddMore() => isStudentFare
                ? adultsCount.value < 9
                : (adultsCount.value + childrenCount.value + infantsCount.value) < 9;
            bool isAllAgesSelected() => isStudentFare || !childAges.value.any((age) => age == null);
            final totalPax = isStudentFare
                ? adultsCount.value
                : adultsCount.value + childrenCount.value + infantsCount.value;

            return SafeArea(
              top: false,
              bottom: true,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 22.h + MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 18.h),

                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Travellers & Class',
                              style: GoogleFonts.montserrat(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              '$totalPax Passenger${totalPax > 1 ? 's' : ''}  •  Max 9 per booking',
                              style: GoogleFonts.montserrat(
                                fontSize: 11.5.sp,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Material(
                          color: AppColors.scaffoldBg,
                          shape: const CircleBorder(side: BorderSide(color: AppColors.border, width: 1.0)),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              width: 34.w,
                              height: 34.w,
                              child: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.textPrimary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),

                    // Travellers Counter Card
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBg,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          CounterRow(
                            title: 'Adults',
                            subtitle: '12+ years',
                            count: adultsCount.value,
                            onIncrement: canAddMore()
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setModalState(() => adultsCount.value++);
                                  }
                                : null,
                            onDecrement: adultsCount.value > 1
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setModalState(() => adultsCount.value--);
                                  }
                                : null,
                          ),
                          if (!isStudentFare) ...[
                            const Divider(height: 1, color: AppColors.borderLight),
                            CounterRow(
                              title: 'Children',
                              subtitle: '2–11 years',
                              count: childrenCount.value,
                              onIncrement: canAddMore()
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      setModalState(() {
                                        childrenCount.value++;
                                        childAges.value = List.from(childAges.value)..add(null);
                                      });
                                    }
                                  : null,
                              onDecrement: childrenCount.value > 0
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      setModalState(() {
                                        childrenCount.value--;
                                        childAges.value = List.from(childAges.value)..removeLast();
                                      });
                                    }
                                  : null,
                            ),
                            const Divider(height: 1, color: AppColors.borderLight),
                            CounterRow(
                              title: 'Infants',
                              subtitle: 'Under 2 years',
                              count: infantsCount.value,
                              onIncrement: (canAddMore() && infantsCount.value < adultsCount.value)
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      setModalState(() => infantsCount.value++);
                                    }
                                  : null,
                              onDecrement: infantsCount.value > 0
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      setModalState(() => infantsCount.value--);
                                    }
                                  : null,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Child Age Selector Pills
                    if (!isStudentFare && childrenCount.value > 0) ...[
                      SizedBox(height: 16.h),
                      Text(
                        'CHILD AGE (REQUIRED)',
                        style: GoogleFonts.montserrat(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: List.generate(childrenCount.value, (index) {
                          final age = childAges.value[index];
                          final isMissing = age == null;
                          return GestureDetector(
                            onTap: () => _showAgePicker(context, index, childAges, onDone: () => setModalState(() {})),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: isMissing ? AppColors.seedLightest : AppColors.seedLight,
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: isMissing ? AppColors.seed.withValues(alpha: 0.45) : AppColors.seed,
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    isMissing ? 'Child ${index + 1} Age' : 'Child ${index + 1}: $age yrs',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: isMissing ? AppColors.seed : AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(Icons.keyboard_arrow_down_rounded, size: 15.sp, color: AppColors.seed),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],

                    SizedBox(height: 20.h),
                    Text(
                      'CABIN CLASS',
                      style: GoogleFonts.montserrat(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 10.h),

                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: ['Economy', 'Premium Economy', 'Business', 'First'].map((c) {
                        final selected = travelClass.value == c;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setModalState(() => travelClass.value = c);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.seed : AppColors.scaffoldBg,
                              borderRadius: BorderRadius.circular(22.r),
                              border: Border.all(
                                color: selected ? AppColors.seed : AppColors.border,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              c,
                              style: GoogleFonts.montserrat(
                                color: selected ? AppColors.surface : AppColors.textPrimary,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 26.h),
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          disabledBackgroundColor: AppColors.border,
                          foregroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                          elevation: 0,
                          shadowColor: Colors.transparent,
                        ),
                        onPressed: isAllAgesSelected()
                            ? () {
                                HapticFeedback.lightImpact();
                                Navigator.pop(context);
                              }
                            : null,
                        child: Text(
                          'Apply Selection',
                          style: GoogleFonts.montserrat(
                            color: isAllAgesSelected() ? AppColors.surface : AppColors.textSecondary,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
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

  static void _showAgePicker(
    BuildContext context,
    int index,
    ValueNotifier<List<int?>> childAges, {
    required VoidCallback onDone,
  }) {
    int selectedAge = childAges.value[index] ?? 2;

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      builder: (BuildContext context) {
        return SafeArea(
          top: false,
          bottom: true,
          child: Container(
            height: 300.h,
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 18.h),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Select Child ${index + 1} Age',
                  style: GoogleFonts.montserrat(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Expanded(
                  child: CupertinoPicker(
                    itemExtent: 40.h,
                    scrollController: FixedExtentScrollController(initialItem: selectedAge - 2),
                    onSelectedItemChanged: (int itemIndex) {
                      selectedAge = itemIndex + 2;
                    },
                    children: List<Widget>.generate(10, (int itemIndex) {
                      return Center(
                        child: Text(
                          '${itemIndex + 2} Years',
                          style: GoogleFonts.montserrat(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                    ),
                    onPressed: () {
                      final ages = List<int?>.from(childAges.value);
                      ages[index] = selectedAge;
                      childAges.value = ages;
                      onDone();
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Confirm Age',
                      style: GoogleFonts.montserrat(
                        color: AppColors.surface,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CounterRow extends StatelessWidget {
  final String title, subtitle;
  final int count;
  final VoidCallback? onIncrement, onDecrement;

  const CounterRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.count,
    this.onIncrement,
    this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                subtitle,
                style: GoogleFonts.montserrat(
                  fontSize: 11.5.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Row(
            children: [
              CounterBtn(icon: Icons.remove_rounded, onTap: onDecrement),
              SizedBox(
                width: 34.w,
                child: Center(
                  child: Text(
                    '$count',
                    style: GoogleFonts.montserrat(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              CounterBtn(icon: Icons.add_rounded, onTap: onIncrement),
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
    final isEnabled = onTap != null;
    return Material(
      color: isEnabled ? AppColors.seedLight : AppColors.surface,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isEnabled ? AppColors.seed.withValues(alpha: 0.35) : AppColors.border,
              width: 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 18.sp,
            color: isEnabled ? AppColors.seed : AppColors.textSecondary.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
