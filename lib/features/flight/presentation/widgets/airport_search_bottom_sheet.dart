import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/constant/app_colors.dart';
import '../../domain/entities/airport_response_entities.dart';
import '../bloc/airport/airport_bloc.dart';

class AirportSearchBottomSheet extends StatefulWidget {
  final String title;
  final String? excludeCode;
  final String? countryId;
  final Function(String city, String code) onSelect;

  const AirportSearchBottomSheet({
    super.key,
    required this.title,
    this.excludeCode,
    this.countryId,
    required this.onSelect,
  });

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
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      builder: (context) => AirportSearchBottomSheet(
        title: title,
        excludeCode: excludeCode,
        countryId: countryId,
        onSelect: onSelect,
      ),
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
    final excluded = widget.excludeCode?.trim().toUpperCase();
    _allAirports = data.where((airport) {
      if (excluded != null && excluded.isNotEmpty) {
        return airport.iataCode?.trim().toUpperCase() != excluded;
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
        final searchStr = '${airport.cityName ?? ''} ${airport.iataCode ?? ''} ${airport.name ?? ''} ${airport.country ?? ''}'.toLowerCase();
        return searchStr.contains(q);
      }).toList();
      _filteredAirports.value = filtered.isNotEmpty ? filtered : List.from(_allAirports);
    }
  }

  String _cleanField(String? value) {
    if (value == null) return '';
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == '--') return '';
    final lower = trimmed.toLowerCase();
    if (lower == 'null' || lower == 'undefined') return '';
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: 12.h,
          left: 20.w,
          right: 20.w,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.84,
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
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Material(
                        color: AppColors.scaffoldBg,
                        shape: const CircleBorder(side: BorderSide(color: AppColors.border, width: 1.0)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
                          child: SizedBox(
                            width: 34.w,
                            height: 34.w,
                            child: Icon(Icons.close_rounded, size: 18.sp, color: AppColors.textPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Search Field
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AppColors.border, width: 1.0),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: GoogleFonts.montserrat(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search city, airport or IATA code',
                        hintStyle: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 13.sp),
                        prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20.sp),
                        suffixIcon: isLoading
                            ? Padding(
                                padding: EdgeInsets.all(13.w),
                                child: SizedBox(
                                  width: 16.w,
                                  height: 16.w,
                                  child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.seed),
                                ),
                              )
                            : ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _searchController,
                                builder: (context, value, _) {
                                  if (value.text.isEmpty) return const SizedBox.shrink();
                                  return IconButton(
                                    icon: Icon(Icons.clear_rounded, size: 18.sp, color: AppColors.textSecondary),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchChanged('');
                                    },
                                  );
                                },
                              ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 13.h),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Results List
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (isLoading && _allAirports.isEmpty) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.seed));
                        } else if (state is AirportFailureState && _allAirports.isEmpty) {
                          return Center(
                            child: Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(color: AppColors.seed, fontSize: 13.sp),
                            ),
                          );
                        }

                        return ValueListenableBuilder<List<AirportResponseDataEntities>>(
                          valueListenable: _filteredAirports,
                          builder: (context, filteredAirports, _) {
                            if (filteredAirports.isEmpty) {
                              if (isLoading) {
                                return const Center(child: CircularProgressIndicator(color: AppColors.seed));
                              }
                              return Center(
                                child: Text(
                                  'No airports found',
                                  style: GoogleFonts.montserrat(color: AppColors.textSecondary, fontSize: 13.5.sp),
                                ),
                              );
                            }

                            return ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.only(bottom: 24.h),
                              itemCount: filteredAirports.length,
                              separatorBuilder: (context, index) => const Divider(color: AppColors.borderLight, height: 1),
                              itemBuilder: (context, index) {
                                final item = filteredAirports[index];
                                final city = _cleanField(item.cityName);
                                final code = _cleanField(item.iataCode);
                                final country = _cleanField(item.country);
                                final airportName = _cleanField(item.name);

                                final locationParts = [if (city.isNotEmpty) city, if (country.isNotEmpty) country];
                                final titleText = locationParts.isNotEmpty
                                    ? locationParts.join(', ')
                                    : (airportName.isNotEmpty ? airportName : code);

                                return InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    widget.onSelect(city.isNotEmpty ? city : airportName, code);
                                    Navigator.pop(context);
                                  },
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 2.w),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 38.w,
                                          height: 38.w,
                                          decoration: BoxDecoration(
                                            color: AppColors.scaffoldBg,
                                            borderRadius: BorderRadius.circular(10.r),
                                            border: Border.all(color: AppColors.borderLight, width: 1.0),
                                          ),
                                          alignment: Alignment.center,
                                          child: HugeIcon(
                                            icon: HugeIcons.strokeRoundedAirplane01,
                                            color: AppColors.textPrimary,
                                            size: 18.sp,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                titleText,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.montserrat(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5.sp,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              if (airportName.isNotEmpty && airportName != titleText) ...[
                                                SizedBox(height: 2.h),
                                                Text(
                                                  airportName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.montserrat(
                                                    color: AppColors.textSecondary,
                                                    fontSize: 11.5.sp,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (code.isNotEmpty) ...[
                                          SizedBox(width: 10.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                                            decoration: BoxDecoration(
                                              color: AppColors.seedLight,
                                              borderRadius: BorderRadius.circular(8.r),
                                            ),
                                            child: Text(
                                              code,
                                              style: GoogleFonts.montserrat(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 12.sp,
                                                color: AppColors.seed,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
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
