import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../domain/entities/hotel_location_entities.dart';
import '../bloc/hotel_location/hotel_location_bloc.dart';

class HotelLocationSearchBottomSheet extends StatefulWidget {
  final dynamic title;
  final Function(dynamic locationName, dynamic country, dynamic cityCode, dynamic countryCode, dynamic type) onSelect;

  const HotelLocationSearchBottomSheet({super.key, required this.title, required this.onSelect});

  static void show(
    BuildContext context, {
    required dynamic title,
    required Function(dynamic locationName, dynamic country, dynamic cityCode, dynamic countryCode, dynamic type) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => HotelLocationSearchBottomSheet(title: title, onSelect: onSelect),
    );
  }

  @override
  State<HotelLocationSearchBottomSheet> createState() => _HotelLocationSearchBottomSheetState();
}

class _HotelLocationSearchBottomSheetState extends State<HotelLocationSearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<HotelLocationResponseDataEntities>> _allLocationsNotifier = ValueNotifier<List<HotelLocationResponseDataEntities>>([]);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _allLocationsNotifier.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final bloc = context.read<HotelLocationBloc>();
    if (bloc.state is HotelLocationSuccessState) {
      _allLocationsNotifier.value = (bloc.state as HotelLocationSuccessState).hotelLocationEntities.data ?? [];
    } else {
      bloc.add(const GetHotelLocationEvent(skip: 0, limit: 100));
    }
  }

  void _filterLocations(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<HotelLocationBloc>().add(GetHotelLocationEvent(skip: 0, limit: 100, search: query));
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: EdgeInsets.only(top: 24.h, left: 20.w, right: 20.w, bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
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
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12.r)),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterLocations,
                  decoration: InputDecoration(
                    hintText: "Search city or location",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    prefixIcon: Icon(Icons.search, color: Colors.grey, size: 22.sp),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: BlocConsumer<HotelLocationBloc, HotelLocationState>(
                  listener: (context, state) {
                    if (state is HotelLocationSuccessState) {
                      _allLocationsNotifier.value = state.hotelLocationEntities.data ?? [];
                    }
                  },
                  builder: (context, state) {
                    return ValueListenableBuilder<List<HotelLocationResponseDataEntities>>(
                      valueListenable: _allLocationsNotifier,
                      builder: (context, allLocations, _) {
                        if (state is HotelLocationLoadingState && allLocations.isEmpty) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (state is HotelLocationFailureState && allLocations.isEmpty) {
                          return Center(
                            child: Text(state.message, style: const TextStyle(color: Colors.red)),
                          );
                        }

                        return allLocations.isEmpty
                            ? Center(
                                child: Text(
                                  "No locations found",
                                  style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 24.h),
                                itemCount: allLocations.length,
                                separatorBuilder: (context, index) => Divider(color: Colors.grey.shade200, height: 1),
                                itemBuilder: (context, index) {
                                  final item = allLocations[index];
                                  final code = item.cityCode?.toString() ?? 'UNK';
                                  final country = item.countryName?.toString() ?? 'Unknown Country';
                                  final countryCode = item.countryCode?.toString() ?? 'BD';
                                  final locationName = item.name?.toString() ?? 'Unknown Location';
                                  final type = item.type?.toString() ?? 'City';

                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Container(
                                      padding: EdgeInsets.all(8.w),
                                      decoration: BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
                                      child: HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 20.sp),
                                    ),
                                    title: Text(
                                      locationName,
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: Colors.black87),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      country,
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      widget.onSelect(locationName, country, code, countryCode, type);
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
