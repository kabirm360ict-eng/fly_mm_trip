import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../bloc/visa_bloc.dart';
import '../../domain/entities/visa_country_response_entities.dart';

class VisaCountryBottomSheet extends StatefulWidget {
  final Function(String name, String id) onSelect;

  const VisaCountryBottomSheet({super.key, required this.onSelect});

  static void show(BuildContext context, {required Function(String name, String id) onSelect}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => VisaCountryBottomSheet(onSelect: onSelect),
    );
  }

  @override
  State<VisaCountryBottomSheet> createState() => _VisaCountryBottomSheetState();
}

class _VisaCountryBottomSheetState extends State<VisaCountryBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<VisaCountryResponseDataEntities>> _filteredCountriesNotifier = ValueNotifier<List<VisaCountryResponseDataEntities>>([]);

  List<VisaCountryResponseDataEntities> _allCountries = [];

  static const VisaCountryResponseDataEntities _allCountryItem = VisaCountryResponseDataEntities(id: null, name: "All Country");

  @override
  void initState() {
    super.initState();
    final currentState = context.read<VisaBloc>().state;
    if (currentState is VisaCountrySuccessState) {
      _allCountries = currentState.visaCountryResponseEntities.data ?? [];
      _filterCountries('');
    }
    context.read<VisaBloc>().add(const GetVisaCountriesEvent(skip: 0, limit: 500));
  }

  void _filterCountries(String query) {
    if (query.isEmpty) {
      _filteredCountriesNotifier.value = [_allCountryItem, ..._allCountries];
    } else {
      final q = query.toLowerCase();
      final filtered = _allCountries.where((country) {
        final searchStr = (country.name ?? '').toLowerCase();
        return searchStr.contains(q);
      }).toList();
      if ("all country".contains(q) || "all".contains(q)) {
        _filteredCountriesNotifier.value = [_allCountryItem, ...filtered];
      } else {
        _filteredCountriesNotifier.value = filtered;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filteredCountriesNotifier.dispose();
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
                    "Select Destination",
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
                    hintText: "Search country...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    prefixIcon: Icon(Icons.search, color: Colors.grey, size: 22.sp),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: BlocConsumer<VisaBloc, VisaState>(
                  listener: (context, state) {
                    if (state is VisaCountrySuccessState) {
                      _allCountries = state.visaCountryResponseEntities.data ?? [];
                      _filterCountries(_searchController.text);
                    }
                  },
                  buildWhen: (previous, current) =>
                      current is VisaCountryLoadingState || current is VisaCountrySuccessState || current is VisaCountryFailureState,
                  builder: (context, state) {
                    if (state is VisaCountryLoadingState && _allCountries.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is VisaCountryFailureState && _allCountries.isEmpty) {
                      return Center(
                        child: Text(state.message, style: const TextStyle(color: Colors.red)),
                      );
                    }

                    return ValueListenableBuilder<List<VisaCountryResponseDataEntities>>(
                      valueListenable: _filteredCountriesNotifier,
                      builder: (context, filteredCountries, _) {
                        if (filteredCountries.isEmpty) {
                          return Center(
                            child: Text(
                              "No country found",
                              style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: EdgeInsets.only(bottom: 24.h),
                          itemCount: filteredCountries.length,
                          separatorBuilder: (context, index) => Divider(color: Colors.grey.shade200, height: 1),
                          itemBuilder: (context, index) {
                            final country = filteredCountries[index];
                            final bool isAllCountry = country.id == null || country.name == "All Country";
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
                                child: HugeIcon(
                                  icon: isAllCountry ? HugeIcons.strokeRoundedGlobe02 : HugeIcons.strokeRoundedLocation01,
                                  color: AppColors.seed,
                                  size: 20.sp,
                                ),
                              ),
                              title: Text(
                                country.name ?? '',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: Colors.black87),
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: isAllCountry
                                  ? Text(
                                      "Explore visas for all countries",
                                      style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
                                    )
                                  : null,
                              trailing: isAllCountry ? Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey.shade400) : null,
                              onTap: () {
                                widget.onSelect(country.name ?? 'All Country', country.id != null ? country.id.toString() : '');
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
