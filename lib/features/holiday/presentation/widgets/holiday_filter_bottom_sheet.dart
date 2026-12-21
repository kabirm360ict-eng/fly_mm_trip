import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/utilities/amount_formatter.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';

class HolidayFilterBottomSheet extends StatefulWidget {
  final List<ListOfTourPackageDataEntities> packages;
  final Map<String, dynamic>? initialFilters;

  const HolidayFilterBottomSheet({super.key, required this.packages, this.initialFilters});

  @override
  State<HolidayFilterBottomSheet> createState() => _HolidayFilterBottomSheetState();
}

class _HolidayFilterBottomSheetState extends State<HolidayFilterBottomSheet> {
  double _minPrice = 0;
  double _maxPrice = 100000;
  late final ValueNotifier<RangeValues> _priceRange;

  final Set<String> _tourTypes = {};
  final Set<String> _durations = {};

  late final ValueNotifier<Set<String>> _selectedTourTypes;
  late final ValueNotifier<Set<String>> _selectedDurations;
  late final ValueNotifier<String> _selectedSort;

  @override
  void initState() {
    super.initState();
    _extractFilterData();
    _priceRange = ValueNotifier<RangeValues>(RangeValues(_minPrice, _maxPrice));
    _selectedTourTypes = ValueNotifier<Set<String>>({});
    _selectedDurations = ValueNotifier<Set<String>>({});
    _selectedSort = ValueNotifier<String>('Recommended');
    _applyInitialFilters();
  }

  void _extractFilterData() {
    double min = double.infinity;
    double max = 0;

    for (var pkg in widget.packages) {
      final price = double.tryParse(pkg.b2CAdultPrice?.toString() ?? '0') ?? 0.0;
      if (price > 0) {
        if (price < min) min = price;
        if (price > max) max = price;
      }

      final type = pkg.tourType?.toString().trim() ?? pkg.type?.toString().trim() ?? '';
      if (type.isNotEmpty) {
        _tourTypes.add(type);
      }

      final duration = pkg.duration?.toString().trim() ?? '';
      if (duration.isNotEmpty) {
        _durations.add(duration);
      }
    }

    if (min == double.infinity) min = 0;
    if (max == 0) max = 100000;
    if (min >= max) max = min + 1000;

    _minPrice = min;
    _maxPrice = max;
  }

  void _applyInitialFilters() {
    if (widget.initialFilters != null) {
      final filters = widget.initialFilters!;
      if (filters.containsKey('priceRange')) {
        _priceRange.value = filters['priceRange'] as RangeValues;
      }
      if (filters.containsKey('tourTypes')) {
        _selectedTourTypes.value = Set<String>.from(filters['tourTypes'] as Set<String>);
      }
      if (filters.containsKey('durations')) {
        _selectedDurations.value = Set<String>.from(filters['durations'] as Set<String>);
      }
      if (filters.containsKey('sort') && filters['sort'] != null) {
        _selectedSort.value = filters['sort'] as String;
      }
    }
  }

  @override
  void dispose() {
    _priceRange.dispose();
    _selectedTourTypes.dispose();
    _selectedDurations.dispose();
    _selectedSort.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _priceRange.value = RangeValues(_minPrice, _maxPrice);
    _selectedTourTypes.value = {};
    _selectedDurations.value = {};
    _selectedSort.value = 'Recommended';
  }

  void _applyFilters() {
    Navigator.pop(context, {
      'priceRange': _priceRange.value,
      'tourTypes': _selectedTourTypes.value,
      'durations': _selectedDurations.value,
      'sort': _selectedSort.value,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters & Sort',
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text(
                    'Reset',
                    style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 13.sp),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Scrollable Filter Sections
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sort By
                  Text(
                    'Sort By',
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  SizedBox(height: 10.h),
                  ValueListenableBuilder<String>(
                    valueListenable: _selectedSort,
                    builder: (context, currentSort, _) {
                      return Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          _buildSortChip('Recommended', currentSort),
                          _buildSortChip('Price: Low to High', currentSort),
                          _buildSortChip('Price: High to Low', currentSort),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 24.h),

                  // Price Range
                  Text(
                    'Price Range',
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  SizedBox(height: 8.h),
                  ValueListenableBuilder<RangeValues>(
                    valueListenable: _priceRange,
                    builder: (context, range, _) {
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'BDT ${amountFormatter(range.start)}',
                                style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 13.sp),
                              ),
                              Text(
                                'BDT ${amountFormatter(range.end)}',
                                style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 13.sp),
                              ),
                            ],
                          ),
                          RangeSlider(
                            values: range,
                            min: _minPrice,
                            max: _maxPrice,
                            activeColor: AppColors.seed,
                            inactiveColor: Colors.grey.shade200,
                            onChanged: (newRange) {
                              _priceRange.value = newRange;
                            },
                          ),
                        ],
                      );
                    },
                  ),

                  // Duration Filters
                  if (_durations.isNotEmpty) ...[
                    SizedBox(height: 20.h),
                    Text(
                      'Duration',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 10.h),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: _selectedDurations,
                      builder: (context, selectedDurations, _) {
                        return Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: _durations.map((duration) {
                            final isSelected = selectedDurations.contains(duration);
                            return FilterChip(
                              label: Text(duration),
                              selected: isSelected,
                              onSelected: (selected) {
                                final newSet = Set<String>.from(selectedDurations);
                                if (selected) {
                                  newSet.add(duration);
                                } else {
                                  newSet.remove(duration);
                                }
                                _selectedDurations.value = newSet;
                              },
                              selectedColor: AppColors.seed.withValues(alpha: 0.15),
                              checkmarkColor: AppColors.seed,
                              labelStyle: TextStyle(
                                color: isSelected ? AppColors.seed : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12.sp,
                              ),
                              backgroundColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                                side: BorderSide(color: isSelected ? AppColors.seed : Colors.transparent),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],

                  // Tour Type Filters
                  if (_tourTypes.isNotEmpty) ...[
                    SizedBox(height: 20.h),
                    Text(
                      'Tour Type',
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 10.h),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: _selectedTourTypes,
                      builder: (context, selectedTypes, _) {
                        return Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: _tourTypes.map((type) {
                            final isSelected = selectedTypes.contains(type);
                            return FilterChip(
                              label: Text(type),
                              selected: isSelected,
                              onSelected: (selected) {
                                final newSet = Set<String>.from(selectedTypes);
                                if (selected) {
                                  newSet.add(type);
                                } else {
                                  newSet.remove(type);
                                }
                                _selectedTourTypes.value = newSet;
                              },
                              selectedColor: AppColors.seed.withValues(alpha: 0.15),
                              checkmarkColor: AppColors.seed,
                              labelStyle: TextStyle(
                                color: isSelected ? AppColors.seed : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12.sp,
                              ),
                              backgroundColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                                side: BorderSide(color: isSelected ? AppColors.seed : Colors.transparent),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Action Button
          Padding(
            padding: EdgeInsets.all(20.w),
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                elevation: 0,
              ),
              child: Text(
                'Apply Filters',
                style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label, String currentSort) {
    final isSelected = currentSort == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          _selectedSort.value = label;
        }
      },
      selectedColor: AppColors.seed.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.seed : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.sp,
      ),
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: isSelected ? AppColors.seed : Colors.transparent),
      ),
    );
  }
}
