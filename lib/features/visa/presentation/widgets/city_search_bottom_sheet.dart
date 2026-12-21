import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../domain/entities/get_city_response_entities.dart';
import '../bloc/get_city/get_city_bloc.dart';
import '../bloc/get_city/get_city_event.dart';
import '../bloc/get_city/get_city_state.dart';

class CitySearchBottomSheet extends StatefulWidget {
  final Function(GetCityResponseDataEntities city) onSelected;
  final String title;

  const CitySearchBottomSheet({super.key, required this.onSelected, this.title = "Select City"});

  static Future<void> show(
    BuildContext context, {
    required Function(GetCityResponseDataEntities city) onSelected,
    String? countryId,
    String title = "Select City",
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider(
        create: (_) => getIt<GetCityBloc>()..add(FetchCityEvent(countryId: countryId)),
        child: CitySearchBottomSheet(onSelected: onSelected, title: title),
      ),
    );
  }

  @override
  State<CitySearchBottomSheet> createState() => _CitySearchBottomSheetState();
}

class _CitySearchBottomSheetState extends State<CitySearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<GetCityResponseDataEntities>> _filteredCities = ValueNotifier([]);
  List<GetCityResponseDataEntities> _allCities = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => _filterCities(_searchController.text));
    final currentState = context.read<GetCityBloc>().state;
    if (currentState is GetCitySuccessState) {
      _allCities = currentState.getCityResponse.data ?? [];
      _filterCities('');
    }
  }

  void _filterCities(String query) {
    if (query.isEmpty) {
      _filteredCities.value = _allCities;
      return;
    }
    final q = query.toLowerCase();
    _filteredCities.value = _allCities.where((c) => (c.name?.toString() ?? '').toLowerCase().contains(q)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filteredCities.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(color: cs.outline.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(10.r)),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    widget.title,
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 14.h),
                  AppTextFormField(
                    controller: _searchController,
                    placeholder: "Search city...",
                    prefixIcon: Icon(Icons.search, color: cs.primary, size: 20.sp),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<GetCityBloc, GetCityState>(
                listener: (context, state) {
                  if (state is GetCitySuccessState) {
                    _allCities = state.getCityResponse.data ?? [];
                    _filterCities(_searchController.text);
                  }
                },
                builder: (context, state) {
                  if (state is GetCityLoadingState) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is GetCityFailureState) {
                    return Center(
                      child: Text(
                        state.message,
                        style: TextStyle(color: cs.error, fontSize: 13.sp),
                      ),
                    );
                  }

                  return ValueListenableBuilder<List<GetCityResponseDataEntities>>(
                    valueListenable: _filteredCities,
                    builder: (context, cities, _) {
                      if (cities.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_off_outlined, size: 44.sp, color: cs.outline.withValues(alpha: 0.4)),
                              SizedBox(height: 12.h),
                              Text(
                                "No cities found",
                                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 20.h),
                        itemCount: cities.length,
                        itemBuilder: (context, index) {
                          final city = cities[index];
                          final rawName = city.name?.toString().trim() ?? '';
                          final lower = rawName.toLowerCase();
                          final cityName = (rawName.isNotEmpty && lower != 'null' && lower != 'undefined' && lower != '-') ? rawName : '';
                          return _CityTile(
                            cityName: cityName,
                            onSelect: () {
                              widget.onSelected(city);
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
    );
  }
}

class _CityTile extends StatelessWidget {
  final String cityName;
  final VoidCallback onSelect;

  const _CityTile({required this.cityName, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outline.withValues(alpha: 0.05))),
        ),
        child: Row(
          children: [
            Icon(Icons.location_city_outlined, color: cs.primary.withValues(alpha: 0.7), size: 18.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                cityName,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: cs.onSurface),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.outline.withValues(alpha: 0.5), size: 18.sp),
          ],
        ),
      ),
    );
  }
}
