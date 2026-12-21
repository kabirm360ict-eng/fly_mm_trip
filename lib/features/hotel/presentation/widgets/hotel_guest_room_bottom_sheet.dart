import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/utilities/age_picker.dart';
import '../../domain/entities/hotel_room_form_helper_entity.dart';

class HotelGuestRoomBottomSheet extends StatefulWidget {
  final List<HotelRoomFormHelper> rooms;
  final Function(List<HotelRoomFormHelper>) onConfirm;

  const HotelGuestRoomBottomSheet({super.key, required this.rooms, required this.onConfirm});

  static Future<void> show(
    BuildContext context, {
    required List<HotelRoomFormHelper> rooms,
    required Function(List<HotelRoomFormHelper>) onConfirm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => HotelGuestRoomBottomSheet(rooms: rooms, onConfirm: onConfirm),
    );
  }

  @override
  State<HotelGuestRoomBottomSheet> createState() => _HotelGuestRoomBottomSheetState();
}

class _HotelGuestRoomBottomSheetState extends State<HotelGuestRoomBottomSheet> {
  late final ValueNotifier<List<HotelRoomFormHelper>> _roomsNotifier;

  @override
  void initState() {
    super.initState();
    _roomsNotifier = ValueNotifier<List<HotelRoomFormHelper>>(List.from(widget.rooms));
  }

  @override
  void dispose() {
    _roomsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: SafeArea(
        top: false,
        bottom: true,
        child: ValueListenableBuilder<List<HotelRoomFormHelper>>(
          valueListenable: _roomsNotifier,
          builder: (context, currentRooms, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rooms & Guests',
                        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                          child: Icon(Icons.close, size: 20.sp, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      children: [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: currentRooms.length,
                          separatorBuilder: (_, _) => SizedBox(height: 16.h),
                          itemBuilder: (context, index) {
                            return _RoomCard(
                              key: ValueKey('room_$index'),
                              roomIndex: index + 1,
                              room: currentRooms[index],
                              onUpdate: (updatedRoom) {
                                final updated = List<HotelRoomFormHelper>.from(currentRooms);
                                updated[index] = updatedRoom;
                                _roomsNotifier.value = updated;
                              },
                              onRemove: currentRooms.length > 1
                                  ? () {
                                      final updated = List<HotelRoomFormHelper>.from(currentRooms)..removeAt(index);
                                      _roomsNotifier.value = updated;
                                    }
                                  : null,
                            );
                          },
                        ),

                        if (currentRooms.length < 10)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () {
                                _roomsNotifier.value = [...currentRooms, const HotelRoomFormHelper(adults: 1, children: 0, infants: 0)];
                              },
                              icon: Icon(Icons.add, size: 20.sp, color: AppColors.seed),
                              label: Text(
                                'Add Another Room',
                                style: TextStyle(fontSize: 14.sp, color: AppColors.seed, fontWeight: FontWeight.w600),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.seed.withValues(alpha: 0.1),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              ),
                            ),
                          ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, MediaQuery.of(context).viewInsets.bottom + 16.h),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final rooms = _roomsNotifier.value;
                        bool hasUnselectedAge = false;
                        for (final room in rooms) {
                          if (room.childAges.contains(null)) {
                            hasUnselectedAge = true;
                            break;
                          }
                        }

                        if (hasUnselectedAge) {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.error_outline, color: Colors.white, size: 20.sp),
                                  SizedBox(width: 10.w),
                                  Text(
                                    "Select children age",
                                    style: TextStyle(color: Colors.white, fontSize: 14.sp),
                                  ),
                                ],
                              ),
                              behavior: SnackBarBehavior.floating,
                              margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 120.h, left: 20.w, right: 20.w),
                              backgroundColor: Colors.red.shade600,
                              duration: const Duration(seconds: 3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                            ),
                          );
                          return;
                        }

                        widget.onConfirm(rooms);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 44.h),
                        backgroundColor: AppColors.seed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Confirm',
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RoomCard extends StatefulWidget {
  final int roomIndex;
  final HotelRoomFormHelper room;
  final Function(HotelRoomFormHelper) onUpdate;
  final VoidCallback? onRemove;

  const _RoomCard({super.key, required this.roomIndex, required this.room, required this.onUpdate, required this.onRemove});

  @override
  State<_RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<_RoomCard> {
  late final ValueNotifier<int> adultsNotifier;
  late final ValueNotifier<int> childrenNotifier;
  late final ValueNotifier<int> infantsNotifier;
  late final ValueNotifier<List<int?>> childAgesNotifier;

  @override
  void initState() {
    super.initState();
    adultsNotifier = ValueNotifier<int>(widget.room.adults);
    childrenNotifier = ValueNotifier<int>(widget.room.children);
    infantsNotifier = ValueNotifier<int>(widget.room.infants);
    childAgesNotifier = ValueNotifier<List<int?>>(List<int?>.from(widget.room.childAges));
  }

  @override
  void didUpdateWidget(covariant _RoomCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.room != oldWidget.room) {
      if (adultsNotifier.value != widget.room.adults) adultsNotifier.value = widget.room.adults;
      if (childrenNotifier.value != widget.room.children) childrenNotifier.value = widget.room.children;
      if (infantsNotifier.value != widget.room.infants) infantsNotifier.value = widget.room.infants;

      bool agesChanged = false;
      if (childAgesNotifier.value.length != widget.room.childAges.length) {
        agesChanged = true;
      } else {
        for (int i = 0; i < childAgesNotifier.value.length; i++) {
          if (childAgesNotifier.value[i] != widget.room.childAges[i]) {
            agesChanged = true;
            break;
          }
        }
      }
      if (agesChanged) {
        childAgesNotifier.value = List<int?>.from(widget.room.childAges);
      }
    }
  }

  @override
  void dispose() {
    adultsNotifier.dispose();
    childrenNotifier.dispose();
    infantsNotifier.dispose();
    childAgesNotifier.dispose();
    super.dispose();
  }

  void _notifyUpdate() {
    widget.onUpdate(
      HotelRoomFormHelper(
        adults: adultsNotifier.value,
        children: childrenNotifier.value,
        infants: infantsNotifier.value,
        childAges: childAgesNotifier.value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Room ${widget.roomIndex}',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
              ),
              if (widget.onRemove != null)
                GestureDetector(
                  onTap: widget.onRemove,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(Icons.delete_outline, size: 18.sp, color: Colors.red),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          Divider(color: Colors.grey.shade100, height: 1),
          SizedBox(height: 16.h),

          ValueListenableBuilder<int>(
            valueListenable: adultsNotifier,
            builder: (_, adults, _) => _GuestCounter(
              label: 'Adults',
              subLabel: '12+ years',
              value: adults,
              minValue: 1,
              maxValue: 10,
              onChanged: (v) {
                adultsNotifier.value = v;
                _notifyUpdate();
              },
            ),
          ),
          SizedBox(height: 12.h),

          ValueListenableBuilder<int>(
            valueListenable: childrenNotifier,
            builder: (_, children, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GuestCounter(
                    label: 'Children',
                    subLabel: '2 - 11 years',
                    value: children,
                    minValue: 0,
                    maxValue: 6,
                    onChanged: (v) {
                      childrenNotifier.value = v;
                      final ages = List<int?>.from(childAgesNotifier.value);
                      while (ages.length < v) {
                        ages.add(null);
                      }
                      while (ages.length > v) {
                        ages.removeLast();
                      }
                      childAgesNotifier.value = ages;
                      _notifyUpdate();
                    },
                  ),

                  if (children > 0) ...[
                    SizedBox(height: 12.h),
                    ValueListenableBuilder<List<int?>>(
                      valueListenable: childAgesNotifier,
                      builder: (ctx, ages, _) {
                        return Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: List.generate(children, (i) {
                            final age = ages.length > i ? ages[i] : null;
                            return _ChildAgeChip(
                              index: i,
                              selectedAge: age,
                              childAgesNotifier: childAgesNotifier,
                              onAgeSelected: () {
                                _notifyUpdate();
                              },
                            );
                          }),
                        );
                      },
                    ),
                  ],
                ],
              );
            },
          ),
          SizedBox(height: 12.h),

          ValueListenableBuilder<int>(
            valueListenable: infantsNotifier,
            builder: (_, infants, _) => _GuestCounter(
              label: 'Infants',
              subLabel: '0 - 2 years',
              value: infants,
              minValue: 0,
              maxValue: 4,
              onChanged: (v) {
                infantsNotifier.value = v;
                _notifyUpdate();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildAgeChip extends StatelessWidget {
  final int index;
  final int? selectedAge;
  final ValueNotifier<List<int?>> childAgesNotifier;
  final VoidCallback onAgeSelected;

  const _ChildAgeChip({required this.index, required this.selectedAge, required this.childAgesNotifier, required this.onAgeSelected});

  @override
  Widget build(BuildContext context) {
    final hasAge = selectedAge != null;
    return GestureDetector(
      onTap: () {
        AgePicker.show(context, index, childAgesNotifier, maxAge: 11, onDone: () => onAgeSelected());
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: hasAge ? AppColors.seed.withValues(alpha: 0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: hasAge ? AppColors.seed.withValues(alpha: 0.4) : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasAge ? 'Child ${index + 1}: ${selectedAge}yr' : 'Child ${index + 1} age',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: hasAge ? AppColors.seed : Colors.grey.shade600),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.keyboard_arrow_down, size: 16.sp, color: hasAge ? AppColors.seed : Colors.grey.shade500),
          ],
        ),
      ),
    );
  }
}

class _GuestCounter extends StatelessWidget {
  final String label;
  final String subLabel;
  final int value;
  final int minValue;
  final int maxValue;
  final Function(int) onChanged;

  const _GuestCounter({
    required this.label,
    required this.subLabel,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            Text(
              subLabel,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade500),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              _CounterButton(icon: Icons.remove, onPressed: value > minValue ? () => onChanged(value - 1) : null),
              SizedBox(
                width: 36.w,
                child: Center(
                  child: Text(
                    '$value',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
              ),
              _CounterButton(icon: Icons.add, onPressed: value < maxValue ? () => onChanged(value + 1) : null),
            ],
          ),
        ),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _CounterButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        color: Colors.transparent, // Ensures the entire touch target is clickable
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: Icon(icon, size: 18.sp, color: onPressed != null ? Colors.black87 : Colors.grey.shade300),
      ),
    );
  }
}
