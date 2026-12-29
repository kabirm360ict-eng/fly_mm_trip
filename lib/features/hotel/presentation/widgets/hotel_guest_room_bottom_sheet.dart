import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
  final ValueNotifier<bool> _showValidationError = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _roomsNotifier = ValueNotifier<List<HotelRoomFormHelper>>(List.from(widget.rooms));
  }

  @override
  void dispose() {
    _roomsNotifier.dispose();
    _showValidationError.dispose();
    super.dispose();
  }

  List<int> _roomsMissingChildAges(List<HotelRoomFormHelper> rooms) {
    final missing = <int>[];
    for (int i = 0; i < rooms.length; i++) {
      final room = rooms[i];
      if (room.children > 0 &&
          (room.childAges.length < room.children || room.childAges.take(room.children).contains(null))) {
        missing.add(i + 1);
      }
    }
    return missing;
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: SafeArea(
        top: false,
        bottom: true,
        child: AnimatedBuilder(
          animation: Listenable.merge([_roomsNotifier, _showValidationError]),
          builder: (context, _) {
            final currentRooms = _roomsNotifier.value;
            final showError = _showValidationError.value;
            final missingRooms = _roomsMissingChildAges(currentRooms);
            final hasError = showError && missingRooms.isNotEmpty;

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
                              showAgeError: showError,
                              onUpdate: (updatedRoom) {
                                final updated = List<HotelRoomFormHelper>.from(currentRooms);
                                updated[index] = updatedRoom;
                                _roomsNotifier.value = updated;
                                if (_showValidationError.value && _roomsMissingChildAges(updated).isEmpty) {
                                  _showValidationError.value = false;
                                }
                              },
                              onRemove: currentRooms.length > 1
                                  ? () {
                                      final updated = List<HotelRoomFormHelper>.from(currentRooms)..removeAt(index);
                                      _roomsNotifier.value = updated;
                                      if (_showValidationError.value && _roomsMissingChildAges(updated).isEmpty) {
                                        _showValidationError.value = false;
                                      }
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
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, MediaQuery.of(context).viewInsets.bottom + 16.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: hasError
                            ? Container(
                                margin: EdgeInsets.only(bottom: 10.h),
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: const Color(0xFFFECACA)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.error_outline_rounded, color: const Color(0xFFB91C1C), size: 17.sp),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: Text(
                                        'Please select age for all children (${missingRooms.map((r) => 'Room $r').join(', ')})',
                                        style: GoogleFonts.montserrat(
                                          color: const Color(0xFFB91C1C),
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final rooms = _roomsNotifier.value;
                            final missing = _roomsMissingChildAges(rooms);

                            if (missing.isNotEmpty) {
                              HapticFeedback.lightImpact();
                              _showValidationError.value = true;
                              return;
                            }

                            widget.onConfirm(rooms);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 46.h),
                            backgroundColor: AppColors.seed,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                            elevation: 0,
                          ),
                          child: Text(
                            'Confirm',
                            style: GoogleFonts.montserrat(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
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
  final bool showAgeError;
  final Function(HotelRoomFormHelper) onUpdate;
  final VoidCallback? onRemove;

  const _RoomCard({
    super.key,
    required this.roomIndex,
    required this.room,
    this.showAgeError = false,
    required this.onUpdate,
    required this.onRemove,
  });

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
                              isError: widget.showAgeError && age == null,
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
  final bool isError;
  final ValueNotifier<List<int?>> childAgesNotifier;
  final VoidCallback onAgeSelected;

  const _ChildAgeChip({
    required this.index,
    required this.selectedAge,
    this.isError = false,
    required this.childAgesNotifier,
    required this.onAgeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final hasAge = selectedAge != null;
    final bgColor = isError
        ? const Color(0xFFFEF2F2)
        : (hasAge ? AppColors.seed.withValues(alpha: 0.1) : Colors.grey.shade50);
    final borderColor = isError
        ? const Color(0xFFEF4444)
        : (hasAge ? AppColors.seed.withValues(alpha: 0.4) : Colors.grey.shade300);
    final fgColor = isError
        ? const Color(0xFFB91C1C)
        : (hasAge ? AppColors.seed : Colors.grey.shade600);

    return GestureDetector(
      onTap: () {
        AgePicker.show(context, index, childAgesNotifier, maxAge: 11, onDone: () => onAgeSelected());
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor, width: isError ? 1.3 : 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isError) ...[
              Icon(Icons.error_outline_rounded, size: 13.sp, color: fgColor),
              SizedBox(width: 4.w),
            ],
            Text(
              hasAge ? 'Child ${index + 1}: ${selectedAge}yr' : 'Child ${index + 1} age',
              style: GoogleFonts.montserrat(fontSize: 11.5.sp, fontWeight: FontWeight.w600, color: fgColor),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.keyboard_arrow_down, size: 16.sp, color: fgColor),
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
