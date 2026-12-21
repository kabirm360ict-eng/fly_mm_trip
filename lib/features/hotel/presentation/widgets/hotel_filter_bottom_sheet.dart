import 'package:flutter/material.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../domain/entities/hotel_search_response_entities.dart';

class HotelFilterBottomSheet extends StatefulWidget {
  final List<HotelResponseEntity> hotels;
  final Map<String, dynamic>? initialFilters;

  const HotelFilterBottomSheet({super.key, required this.hotels, this.initialFilters});

  @override
  State<HotelFilterBottomSheet> createState() => _HotelFilterBottomSheetState();
}

class _HotelFilterBottomSheetState extends State<HotelFilterBottomSheet> {
  // Extracted Data
  double _minPrice = 0;
  double _maxPrice = 10000;
  late final ValueNotifier<RangeValues> _priceRange;

  final Set<String> _ratings = {};
  final Set<String> _refundability = {};
  final Set<String> _mealPlans = {};
  final Set<String> _roomTypes = {};
  final Set<String> _facilities = {};

  // Selected State
  late final ValueNotifier<Set<String>> _selectedRatings;
  late final ValueNotifier<Set<String>> _selectedRefundability;
  late final ValueNotifier<Set<String>> _selectedMealPlans;
  late final ValueNotifier<Set<String>> _selectedRoomTypes;
  late final ValueNotifier<Set<String>> _selectedFacilities;

  String? _selectedSort;

  @override
  void initState() {
    super.initState();
    _priceRange = ValueNotifier<RangeValues>(const RangeValues(0, 10000));
    _selectedRatings = ValueNotifier<Set<String>>({});
    _selectedRefundability = ValueNotifier<Set<String>>({});
    _selectedMealPlans = ValueNotifier<Set<String>>({});
    _selectedRoomTypes = ValueNotifier<Set<String>>({});
    _selectedFacilities = ValueNotifier<Set<String>>({});

    _extractFilterData();
    _applyInitialFilters();
  }

  @override
  void dispose() {
    _priceRange.dispose();
    _selectedRatings.dispose();
    _selectedRefundability.dispose();
    _selectedMealPlans.dispose();
    _selectedRoomTypes.dispose();
    _selectedFacilities.dispose();
    super.dispose();
  }

  void _applyInitialFilters() {
    if (widget.initialFilters != null) {
      final init = widget.initialFilters!;
      if (init['ratings'] != null) _selectedRatings.value = Set.from(init['ratings']);
      if (init['refundability'] != null) _selectedRefundability.value = Set.from(init['refundability']);
      if (init['mealPlans'] != null) _selectedMealPlans.value = Set.from(init['mealPlans']);
      if (init['roomTypes'] != null) _selectedRoomTypes.value = Set.from(init['roomTypes']);
      if (init['facilities'] != null) _selectedFacilities.value = Set.from(init['facilities']);
      if (init['sort'] != null) _selectedSort = init['sort'];
      if (init['priceRange'] != null) {
        final RangeValues savedRange = init['priceRange'];
        _priceRange.value = RangeValues(
          savedRange.start < _minPrice ? _minPrice : savedRange.start,
          savedRange.end > _maxPrice ? _maxPrice : savedRange.end,
        );
      }
    }
  }

  void _extractFilterData() {
    double minP = double.infinity;
    double maxP = 0.0;

    for (var h in widget.hotels) {
      // 1. Price
      double price = double.tryParse(h.priceDetails?.totalPrice?.toString() ?? '0') ?? 0.0;
      if (price > 0 && price < minP) minP = price;
      if (price > maxP) maxP = price;

      // 2. Rating
      double ratingNum = double.tryParse(h.category?.toString() ?? '0') ?? 0.0;
      if (ratingNum > 0) {
        _ratings.add(ratingNum.toInt().toString());
      }

      // 3. Refundability
      bool isRefundable = h.refundable == true;
      final roomDetail = (h.roomDetails != null && h.roomDetails!.isNotEmpty) ? h.roomDetails!.first : null;
      if (roomDetail?.cancellationPolicy != null) {
        final policy = roomDetail!.cancellationPolicy.toString().toLowerCase();
        if (policy.contains('non-refundable')) {
          isRefundable = false;
        } else if (policy.contains('refundable')) {
          isRefundable = true;
        }
      }
      if (isRefundable) {
        _refundability.add('Refundable');
      } else {
        _refundability.add('Non-Refundable');
      }

      // 4. Meal Plan & Room Types
      if (h.roomDetails != null) {
        for (var room in h.roomDetails!) {
          final roomBoarding = room.boardingDetails;
          if (roomBoarding != null && roomBoarding.isNotEmpty) {
            _mealPlans.add(roomBoarding.first.toString());
          }
          final roomType = room.roomType?.toString();
          if (roomType != null && roomType.isNotEmpty) {
            _roomTypes.add(roomType);
          }
        }
      }
      final detailsBoarding = h.details?.boardingDetails;
      if (detailsBoarding != null && detailsBoarding.isNotEmpty) {
        _mealPlans.add(detailsBoarding.first.toString());
      }

      // 5. Facilities
      final facStr = h.facilities?.toString();
      if (facStr != null) {
        if (facStr.contains(';')) {
          _facilities.addAll(facStr.split(';').map((e) => e.trim()).where((e) => e.isNotEmpty));
        } else if (facStr.contains(',')) {
          _facilities.addAll(facStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
        } else if (facStr.trim().isNotEmpty) {
          _facilities.add(facStr.trim());
        }
      }
    }

    if (minP == double.infinity) minP = 0.0;
    if (minP == maxP) maxP = minP + 1000; // Safe fallback

    _minPrice = minP;
    _maxPrice = maxP;
    _priceRange.value = RangeValues(minP, maxP);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF0F2F5),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _buildPriceRangeTile(),
                    _buildStarCheckboxTile('Star rating', _ratings.toList()..sort((a, b) => b.compareTo(a)), _selectedRatings),
                    _buildCheckboxTile('Refundability', _refundability.toList(), _selectedRefundability),
                    _buildCheckboxTile('Meal plan', _mealPlans.toList(), _selectedMealPlans),
                    _buildCheckboxTile('Room type', _roomTypes.toList(), _selectedRoomTypes),
                    _buildCheckboxTile('Facilities', _facilities.toList(), _selectedFacilities),
                  ],
                ),
              ),
              _buildApplyButton(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filters & Sort',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRangeTile() {
    return _buildCustomExpansionTile(
      title: 'Price Range',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ValueListenableBuilder<RangeValues>(
            valueListenable: _priceRange,
            builder: (context, priceRangeValue, _) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('৳ ${priceRangeValue.start.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('৳ ${priceRangeValue.end.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  RangeSlider(
                    values: priceRangeValue,
                    min: _minPrice,
                    max: _maxPrice,
                    activeColor: AppColors.seed,
                    inactiveColor: Colors.grey.shade300,
                    onChanged: (values) {
                      _priceRange.value = values;
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(String title, List<String> options, ValueNotifier<Set<String>> selectedNotifier) {
    if (options.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: title,
      children: options.map((option) {
        return ValueListenableBuilder<Set<String>>(
          valueListenable: selectedNotifier,
          builder: (context, selectedSet, _) {
            return CheckboxListTile(
              title: Text(option, style: const TextStyle(fontSize: 14)),
              value: selectedSet.contains(option),
              activeColor: AppColors.seed,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              onChanged: (bool? checked) {
                final newSet = Set<String>.from(selectedSet);
                if (checked == true) {
                  newSet.add(option);
                } else {
                  newSet.remove(option);
                }
                selectedNotifier.value = newSet;
              },
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildStarCheckboxTile(String title, List<String> options, ValueNotifier<Set<String>> selectedNotifier) {
    if (options.isEmpty) return const SizedBox.shrink();

    return _buildCustomExpansionTile(
      title: title,
      children: options.map((option) {
        int stars = int.tryParse(option) ?? 0;
        return ValueListenableBuilder<Set<String>>(
          valueListenable: selectedNotifier,
          builder: (context, selectedSet, _) {
            return CheckboxListTile(
              title: Row(children: List.generate(stars, (index) => Icon(Icons.star, color: Colors.amber, size: 18))),
              value: selectedSet.contains(option),
              activeColor: AppColors.seed,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              onChanged: (bool? checked) {
                final newSet = Set<String>.from(selectedSet);
                if (checked == true) {
                  newSet.add(option);
                } else {
                  newSet.remove(option);
                }
                selectedNotifier.value = newSet;
              },
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildCustomExpansionTile({required String title, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.info_outline, size: 16, color: Colors.grey.shade400),
              ],
            ),
            iconColor: Colors.black87,
            collapsedIconColor: Colors.black87,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _selectedRatings.value = {};
                  _selectedRefundability.value = {};
                  _selectedMealPlans.value = {};
                  _selectedRoomTypes.value = {};
                  _selectedFacilities.value = {};
                  _selectedSort = null;
                  _priceRange.value = RangeValues(_minPrice, _maxPrice);
                },
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.grey)),
                child: const Text(
                  'Reset',
                  style: TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    'ratings': _selectedRatings.value,
                    'refundability': _selectedRefundability.value,
                    'mealPlans': _selectedMealPlans.value,
                    'roomTypes': _selectedRoomTypes.value,
                    'facilities': _selectedFacilities.value,
                    'sort': _selectedSort,
                    'priceRange': _priceRange.value,
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
