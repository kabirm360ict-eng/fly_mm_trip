import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../bloc/holiday_bloc.dart';
import '../../domain/entities/holiday_country_name_entities.dart';

class HolidayCountryBottomSheet extends StatefulWidget {
  final Function(String name, dynamic id) onSelect;

  const HolidayCountryBottomSheet({super.key, required this.onSelect});

  static void show(BuildContext context, {required Function(String name, dynamic id) onSelect}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => HolidayCountryBottomSheet(onSelect: onSelect),
    );
  }

  @override
  State<HolidayCountryBottomSheet> createState() => _HolidayCountryBottomSheetState();
}

class _HolidayCountryBottomSheetState extends State<HolidayCountryBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<HolidayCountryNameDataEntities>> _filteredCountries = ValueNotifier([]);

  List<HolidayCountryNameDataEntities> _allCountries = [];

  @override
  void initState() {
    super.initState();
    context.read<HolidayBloc>().add(const GetHolidayCountryNameEvent());
  }

  void _filterCountries(String query) {
    if (query.isEmpty) {
      _filteredCountries.value = List.from(_allCountries);
    } else {
      _filteredCountries.value = _allCountries.where((country) {
        final name = (country.countryName ?? '').toString().toLowerCase();
        final iso = (country.iso ?? '').toString().toLowerCase();
        final cityCode = (country.cityCode ?? '').toString().toLowerCase();
        final q = query.toLowerCase();
        return name.contains(q) || iso.contains(q) || cityCode.contains(q);
      }).toList();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filteredCountries.dispose();
    super.dispose();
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
                    "Choose Destination",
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
                  onChanged: _filterCountries,
                  decoration: InputDecoration(
                    hintText: "Search destination...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    prefixIcon: Icon(Icons.search, color: Colors.grey, size: 22.sp),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: BlocBuilder<HolidayBloc, HolidayState>(
                  buildWhen: (previous, current) =>
                      current is HolidayCountryNameLoadingState ||
                      current is HolidayCountryNameSuccessState ||
                      current is HolidayCountryNameFailureState,
                  builder: (context, state) {
                    if (state is HolidayCountryNameLoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is HolidayCountryNameSuccessState) {
                      if (_allCountries.isEmpty && (state.countryNameEntities.data?.isNotEmpty ?? false)) {
                        _allCountries = state.countryNameEntities.data!;
                        if (_searchController.text.isEmpty) {
                          _filteredCountries.value = List.from(_allCountries);
                        }
                      }

                      return ValueListenableBuilder<List<HolidayCountryNameDataEntities>>(
                        valueListenable: _filteredCountries,
                        builder: (context, filteredList, _) {
                          if (filteredList.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: Colors.grey, size: 40.sp),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "No destinations found",
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14.sp),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.separated(
                            padding: EdgeInsets.only(bottom: 24.h),
                            itemCount: filteredList.length + 1,
                            separatorBuilder: (context, index) => Divider(color: Colors.grey.shade100, height: 1),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return ListTile(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                  leading: Container(
                                    padding: EdgeInsets.all(8.w),
                                    decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
                                    child: HugeIcon(icon: HugeIcons.strokeRoundedGlobe02, color: AppColors.seed, size: 20.sp),
                                  ),
                                  title: Text(
                                    "All Destinations",
                                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                  subtitle: Text(
                                    "Explore all holiday packages",
                                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
                                  ),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey.shade400),
                                  onTap: () {
                                    widget.onSelect("All Destinations", null);
                                    Navigator.pop(context);
                                  },
                                );
                              }

                              final country = filteredList[index - 1];
                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                leading: Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                                  child: HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppColors.seed, size: 20.sp),
                                ),
                                title: Text(
                                  country.countryName?.toString() ?? '',
                                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                subtitle: country.iso != null
                                    ? Text(
                                        country.iso.toString(),
                                        style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
                                      )
                                    : null,
                                trailing: Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey.shade400),
                                onTap: () {
                                  widget.onSelect(country.countryName?.toString() ?? '', country.id ?? country.cityCode);
                                  Navigator.pop(context);
                                },
                              );
                            },
                          );
                        },
                      );
                    } else if (state is HolidayCountryNameFailureState) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              state.message,
                              style: TextStyle(color: Colors.red, fontSize: 14.sp),
                            ),
                            SizedBox(height: 12.h),
                            ElevatedButton(
                              onPressed: () {
                                context.read<HolidayBloc>().add(const GetHolidayCountryNameEvent());
                              },
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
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
