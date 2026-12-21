import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../domain/entities/get_country_entities.dart';
import '../bloc/get_country/get_country_bloc.dart';
import '../bloc/get_country/get_country_event.dart';
import '../bloc/get_country/get_country_state.dart';

class CountrySearchBottomSheet extends StatefulWidget {
  final Function(GetCountryDataEntities country) onSelected;
  final String title;

  const CountrySearchBottomSheet({super.key, required this.onSelected, this.title = "Select Country"});

  static Future<void> show(BuildContext context, {required Function(GetCountryDataEntities country) onSelected, String title = "Select Country"}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<GetCountryBloc>()..add(const FetchGetCountryEvent(limit: 50, name: '')),
        child: CountrySearchBottomSheet(onSelected: onSelected, title: title),
      ),
    );
  }

  @override
  State<CountrySearchBottomSheet> createState() => _CountrySearchBottomSheetState();
}

class _CountrySearchBottomSheetState extends State<CountrySearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<GetCountryDataEntities>> _filteredCountries = ValueNotifier([]);
  List<GetCountryDataEntities> _allCountries = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => _filterCountries(_searchController.text));
    final currentState = context.read<GetCountryBloc>().state;
    if (currentState is GetCountrySuccessState) {
      _allCountries = currentState.getCountryResponse.data ?? [];
      _filterCountries('');
    }
  }

  void _filterCountries(String query) {
    if (query.isEmpty) {
      _filteredCountries.value = _allCountries;
      return;
    }
    final q = query.toLowerCase();
    _filteredCountries.value = _allCountries.where((c) => (c.name ?? '').toLowerCase().contains(q)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filteredCountries.dispose();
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
                    // hintText: "Search country...",
                    prefixIcon: Icon(Icons.search, color: cs.primary, size: 20.sp),
                  ),
                ],
              ),
            ),

            Expanded(
              child: BlocConsumer<GetCountryBloc, GetCountryState>(
                listener: (context, state) {
                  if (state is GetCountrySuccessState) {
                    _allCountries = state.getCountryResponse.data ?? [];
                    _filterCountries(_searchController.text);
                  }
                },
                builder: (context, state) {
                  if (state is GetCountryLoadingState) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is GetCountryFailureState) {
                    return Center(
                      child: Text(
                        state.message,
                        style: TextStyle(color: cs.error, fontSize: 13.sp),
                      ),
                    );
                  }

                  return ValueListenableBuilder<List<GetCountryDataEntities>>(
                    valueListenable: _filteredCountries,
                    builder: (context, countries, _) {
                      if (countries.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.public_off_outlined, size: 44.sp, color: cs.outline.withValues(alpha: 0.4)),
                              SizedBox(height: 12.h),
                              Text(
                                "No countries found",
                                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 20.h),
                        itemCount: countries.length,
                        itemBuilder: (context, index) {
                          final country = countries[index];
                          final rawName = country.name?.toString().trim() ?? '';
                          final lower = rawName.toLowerCase();
                          final countryName = (rawName.isNotEmpty && lower != 'null' && lower != 'undefined' && lower != '-') ? rawName : '';
                          return _CountryTile(
                            countryName: countryName,
                            onSelect: () {
                              widget.onSelected(country);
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

class _CountryTile extends StatelessWidget {
  final String countryName;
  final VoidCallback onSelect;

  const _CountryTile({required this.countryName, required this.onSelect});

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
            Icon(Icons.location_on_outlined, color: cs.primary.withValues(alpha: 0.7), size: 18.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                countryName,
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
