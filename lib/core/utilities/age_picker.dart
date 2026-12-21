import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AgePicker {
  static void show(
    BuildContext context,
    int index,
    ValueNotifier<List<int?>> childAges, {
    int maxAge = 11,
    VoidCallback? onDone,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final cs = Theme.of(context).colorScheme;
        final count = maxAge >= 2 ? (maxAge - 2 + 1) : 10;

        return ValueListenableBuilder<List<int?>>(
          valueListenable: childAges,
          builder: (context, ages, _) {
            return Container(
              width: double.infinity,
              padding: EdgeInsets.only(top: 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Select Child ${index + 1} Age",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Wrap(
                    spacing: 15.w,
                    children: List.generate(count, (i) => i + 2).map((age) {
                      final isSelected = ages[index] == age;

                      return ActionChip(
                        label: Text("$age"),
                        backgroundColor: isSelected
                            ? cs.primary.withValues(alpha: 0.5)
                            : Colors.transparent,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : cs.onSurface,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        side: BorderSide(color: cs.outline, width: .2),
                        onPressed: () {
                          final updated = List<int?>.from(childAges.value);
                          updated[index] = age;
                          childAges.value = updated;
                          Navigator.pop(context);
                          onDone?.call();
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
