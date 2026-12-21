import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/constant/app_colors.dart';
import '../../domain/entities/airport_response_entities.dart';
import '../bloc/airport/airport_bloc.dart';

class AirportSearchBottomSheet extends StatefulWidget {
  final String title;
  final String? excludeCode;
  final String? countryId;
  final Function(String city, String code) onSelect;

  const AirportSearchBottomSheet({super.key, required this.title, this.excludeCode, this.countryId, required this.onSelect});

  static void show(
    BuildContext context, {
    required String title,
    String? excludeCode,
    String? countryId,
    required Function(String city, String code) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => AirportSearchBottomSheet(title: title, excludeCode: excludeCode, countryId: countryId, onSelect: onSelect),
    );
  }

  @override
  State<AirportSearchBottomSheet> createState() => _AirportSearchBottomSheetState();
}

class _AirportSearchBottomSheetState extends State<AirportSearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<List<AirportResponseDataEntities>> _filteredAirports = ValueNotifier([]);

  List<AirportResponseDataEntities> _allAirports = [];
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final currentState = context.read<AirportBloc>().state;
    if (currentState is AirportSuccessState) {
      _populateAirports(currentState.airportResponseEntities.data ?? []);
    }
    _fetchAirports();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _filteredAirports.dispose();
    super.dispose();
  }

  void _fetchAirports([String query = '']) {
    context.read<AirportBloc>().add(
      GetAirportsEvent(
        skip: 0,
        limit: 50,
        name: query.trim().isNotEmpty ? query.trim() : null,
        countryId: widget.countryId?.trim().isNotEmpty == true ? widget.countryId!.trim() : null,
      ),
    );
  }

  void _onSearchChanged(String query) {
    _filterAirports(query);

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _fetchAirports(query);
    });
  }

  void _populateAirports(List<AirportResponseDataEntities> data) {
    _allAirports = data.where((airport) {
      if (widget.excludeCode != null && widget.excludeCode!.trim().isNotEmpty) {
        return airport.iataCode?.trim().toUpperCase() != widget.excludeCode!.trim().toUpperCase();
      }
      return true;
    }).toList();
    _filterAirports(_searchController.text);
  }

  void _filterAirports(String query) {
    if (query.trim().isEmpty) {
      _filteredAirports.value = List.from(_allAirports);
    } else {
      final q = query.trim().toLowerCase();
      final filtered = _allAirports.where((airport) {
        final searchStr = "${airport.cityName ?? ''} ${airport.iataCode ?? ''} ${airport.name ?? ''} ${airport.country ?? ''}".toLowerCase();
        return searchStr.contains(q);
      }).toList();
      _filteredAirports.value = filtered.isNotEmpty ? filtered : List.from(_allAirports);
    }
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
          child: BlocConsumer<AirportBloc, AirportState>(
            listener: (context, state) {
              if (state is AirportSuccessState) {
                _populateAirports(state.airportResponseEntities.data ?? []);
              }
            },
            builder: (context, state) {
              final isLoading = state is AirportLoadingState;

              return Column(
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
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: "Search city or airport",
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
                        prefixIcon: Icon(Icons.search, color: Colors.grey, size: 22.sp),
                        suffixIcon: isLoading
                            ? Padding(
                                padding: EdgeInsets.all(12.w),
                                child: SizedBox(
                                  width: 16.w,
                                  height: 16.w,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                                ),
                              )
                            : (_searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(Icons.clear, size: 18.sp, color: Colors.grey),
                                      onPressed: () {
                                        _searchController.clear();
                                        _onSearchChanged('');
                                      },
                                    )
                                  : null),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (isLoading && _allAirports.isEmpty) {
                          return Center(child: CircularProgressIndicator(color: AppColors.seed));
                        } else if (state is AirportFailureState && _allAirports.isEmpty) {
                          return Center(
                            child: Text(state.message, style: const TextStyle(color: Colors.red)),
                          );
                        }

                        return ValueListenableBuilder<List<AirportResponseDataEntities>>(
                          valueListenable: _filteredAirports,
                          builder: (context, filteredAirports, _) {
                            if (filteredAirports.isEmpty) {
                              if (isLoading) {
                                return Center(child: CircularProgressIndicator(color: AppColors.seed));
                              }
                              return Center(
                                child: Text(
                                  "No airports found",
                                  style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                                ),
                              );
                            }

                            return ListView.separated(
                              padding: EdgeInsets.only(bottom: 24.h),
                              itemCount: filteredAirports.length,
                              separatorBuilder: (context, index) => Divider(color: Colors.grey.shade200, height: 1),
                              itemBuilder: (context, index) {
                                final item = filteredAirports[index];
                                final city =
                                    (item.cityName != null &&
                                        item.cityName!.trim().isNotEmpty &&
                                        item.cityName!.trim() != '--' &&
                                        item.cityName!.trim().toLowerCase() != 'null' &&
                                        item.cityName!.trim().toLowerCase() != 'undefined')
                                    ? item.cityName!.trim()
                                    : '';
                                final code =
                                    (item.iataCode != null &&
                                        item.iataCode!.trim().isNotEmpty &&
                                        item.iataCode!.trim() != '--' &&
                                        item.iataCode!.trim().toLowerCase() != 'null' &&
                                        item.iataCode!.trim().toLowerCase() != 'undefined')
                                    ? item.iataCode!.trim()
                                    : '';
                                final country =
                                    (item.country != null &&
                                        item.country!.trim().isNotEmpty &&
                                        item.country!.trim() != '--' &&
                                        item.country!.trim().toLowerCase() != 'null' &&
                                        item.country!.trim().toLowerCase() != 'undefined')
                                    ? item.country!.trim()
                                    : '';
                                final airportName =
                                    (item.name != null &&
                                        item.name!.trim().isNotEmpty &&
                                        item.name!.trim() != '--' &&
                                        item.name!.trim().toLowerCase() != 'null' &&
                                        item.name!.trim().toLowerCase() != 'undefined')
                                    ? item.name!.trim()
                                    : '';

                                final locationParts = [if (city.isNotEmpty) city, if (country.isNotEmpty) country];
                                final titleText = locationParts.isNotEmpty ? locationParts.join(', ') : (airportName.isNotEmpty ? airportName : code);

                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    padding: EdgeInsets.all(8.w),
                                    decoration: BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
                                    child: HugeIcon(icon: HugeIcons.strokeRoundedAirplane01, color: AppColors.seed, size: 20.sp),
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          titleText,
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: Colors.black87),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (code.isNotEmpty)
                                        Text(
                                          code,
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp, color: AppColors.seed),
                                        ),
                                    ],
                                  ),
                                  subtitle: (airportName.isNotEmpty && airportName != titleText)
                                      ? Text(
                                          airportName,
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : null,
                                  onTap: () {
                                    widget.onSelect(city.isNotEmpty ? city : airportName, code);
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
              );
            },
          ),
        ),
      ),
    );
  }
}
