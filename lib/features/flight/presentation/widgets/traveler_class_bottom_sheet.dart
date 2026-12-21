import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';

class TravelerClassBottomSheet {
  static Future<void> show(
    BuildContext context, {
    required ValueNotifier<int> adultsCount,
    required ValueNotifier<int> childrenCount,
    required ValueNotifier<int> infantsCount,
    required ValueNotifier<String> travelClass,
    required ValueNotifier<List<int?>> childAges,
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
            bool isAllAgesSelected() => !childAges.value.any((age) => age == null);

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
                      "Select Travelers & Class",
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
                      onIncrement: canAddMore()
                          ? () {
                              setModalState(() {
                                childrenCount.value++;
                                childAges.value = List.from(childAges.value)..add(null);
                              });
                            }
                          : null,
                      onDecrement: childrenCount.value > 0
                          ? () {
                              setModalState(() {
                                childrenCount.value--;
                                childAges.value = List.from(childAges.value)..removeLast();
                              });
                            }
                          : null,
                    ),

                    // Infants (Max 1)
                    CounterRow(
                      title: "Infants",
                      subtitle: "Under 2 years",
                      count: infantsCount.value,
                      onIncrement:
                          (canAddMore() && infantsCount.value < adultsCount.value) // Rule: infants <= adults
                          ? () => setModalState(() => infantsCount.value++)
                          : null,
                      onDecrement: infantsCount.value > 0 ? () => setModalState(() => infantsCount.value--) : null,
                    ),

                    // Child Age Mini Cards
                    if (childrenCount.value > 0) ...[
                      SizedBox(height: 16.h),
                      Text(
                        "Child Age (Required)",
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 10.w,
                        runSpacing: 10.h,
                        children: List.generate(childrenCount.value, (index) {
                          return GestureDetector(
                            onTap: () => _showAgePicker(context, index, childAges, onDone: () => setModalState(() {})),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: childAges.value[index] == null ? Colors.red.withValues(alpha: 0.05) : AppColors.seedLightest,
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: childAges.value[index] == null ? Colors.red.shade200 : AppColors.seed),
                              ),
                              child: Text(
                                childAges.value[index] == null ? "Child ${index + 1} Age" : "Child ${index + 1}: ${childAges.value[index]} yrs",
                                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],

                    SizedBox(height: 24.h),
                    Text(
                      "Cabin Class",
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 12.h),

                    Wrap(
                      spacing: 10.w,
                      runSpacing: 10.h,
                      children: ["Economy", "Premium Economy", "First", "Business"].map((c) {
                        bool selected = travelClass.value == c;
                        return ChoiceChip(
                          label: Text(
                            c,
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.black87,
                              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                          selected: selected,
                          selectedColor: AppColors.seed,
                          backgroundColor: Colors.grey.shade100,
                          showCheckmark: false,
                          onSelected: (_) => setModalState(() => travelClass.value = c),
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 30.h),
                    SizedBox(
                      width: double.infinity,
                      height: 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                          elevation: 0,
                        ),
                        onPressed: isAllAgesSelected() ? () => Navigator.pop(context) : null,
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

  static void _showAgePicker(BuildContext context, int index, ValueNotifier<List<int?>> childAges, {required VoidCallback onDone}) {
    int selectedAge = childAges.value[index] ?? 2;

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (BuildContext context) {
        return SafeArea(
          top: false,
          bottom: true,
          child: Container(
            height: 300.h,
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: Column(
              children: [
                Text(
                  "Select Child ${index + 1} Age",
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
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
                          style: TextStyle(fontSize: 16.sp, color: Colors.black87),
                        ),
                      );
                    }),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: SizedBox(
                    width: double.infinity,
                    height: 40.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.seed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                      ),
                      onPressed: () {
                        final ages = List<int?>.from(childAges.value);
                        ages[index] = selectedAge;
                        childAges.value = ages;
                        onDone();
                        Navigator.pop(context);
                      },
                      child: Text(
                        "CONFIRM",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
