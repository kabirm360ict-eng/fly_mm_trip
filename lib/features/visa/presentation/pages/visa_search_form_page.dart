import 'package:fly_mm_trip/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/utilities/ticket_painter.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/visa_country_bottom_sheet.dart';
import '../widgets/visa_type_bottom_sheet.dart';
import '../widgets/visa_travelers_bottom_sheet.dart';
import '../widgets/visa_card.dart';
import 'visa_details_page.dart';

class VisaSearchFormPage extends StatefulWidget {
  const VisaSearchFormPage({super.key});

  @override
  State<VisaSearchFormPage> createState() => _VisaSearchFormPageState();
}

class _VisaSearchFormPageState extends State<VisaSearchFormPage> {
  final ValueNotifier<String> destinationCountryName = ValueNotifier("All Country");
  final ValueNotifier<String?> destinationCountryId = ValueNotifier(null);
  final ValueNotifier<String> visaTypeName = ValueNotifier("");
  final ValueNotifier<String?> visaTypeId = ValueNotifier(null);
  final ValueNotifier<int> adultsCount = ValueNotifier(1);
  final ValueNotifier<int> childrenCount = ValueNotifier(0);
  final ValueNotifier<int> infantsCount = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(const GetVisaCountriesEvent(skip: 0, limit: 500));
    context.read<VisaBloc>().add(const GetVisaListEvent(countryId: '', visaType: ''));
  }

  @override
  void dispose() {
    destinationCountryName.dispose();
    destinationCountryId.dispose();
    visaTypeName.dispose();
    visaTypeId.dispose();
    adultsCount.dispose();
    childrenCount.dispose();
    infantsCount.dispose();
    super.dispose();
  }

  void _performSearch() {
    final String cId = (destinationCountryName.value == "All Country" || destinationCountryId.value == null)
        ? ''
        : (destinationCountryId.value ?? '');
    context.read<VisaBloc>().add(GetVisaListEvent(countryId: cId, visaType: visaTypeName.value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Visa Services', backgroundColor: AppColors.seed, isDarkTheme: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.seed, AppColors.seedLightest, Colors.white],
            stops: const [0.0, 0.4, 0.7],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                _buildSearchForm(),
                SizedBox(height: 20.h),
                _buildChips(),
                SizedBox(height: 24.h),
                _buildVisaResults(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: CustomPaint(
        painter: TicketPainter(),
        child: Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              _buildCountryField(),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Divider(color: Colors.grey.shade200, height: 1),
              ),
              _buildTypeAndTravelerFields(),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _performSearch,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 44.h),
                  backgroundColor: AppColors.seed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                  elevation: 0,
                ),
                child: Text(
                  "Search Visa",
                  style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountryField() {
    return GestureDetector(
      onTap: () {
        VisaCountryBottomSheet.show(
          context,
          onSelect: (name, id) {
            destinationCountryName.value = name;
            destinationCountryId.value = (name == "All Country" || id.isEmpty) ? null : id;
          },
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Destination Country",
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
          SizedBox(height: 4.h),
          ValueListenableBuilder<String>(
            valueListenable: destinationCountryName,
            builder: (context, name, _) {
              final displayName = name.isEmpty ? "All Country" : name;
              final isAllCountry = displayName == "All Country";
              return Row(
                children: [
                  HugeIcon(
                    icon: isAllCountry ? HugeIcons.strokeRoundedGlobe02 : HugeIcons.strokeRoundedLocation01,
                    color: Colors.black87,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      displayName,
                      style: TextStyle(color: Colors.black, fontSize: 16.sp, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTypeAndTravelerFields() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: GestureDetector(
            onTap: () {
              VisaTypeBottomSheet.show(
                context,
                onSelect: (name, id) {
                  visaTypeName.value = name;
                  visaTypeId.value = id;
                },
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Visa Type",
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedPassport, color: AppColors.seed, size: 16.sp),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: ValueListenableBuilder<String>(
                          valueListenable: visaTypeName,
                          builder: (context, type, _) {
                            return Text(
                              type.isEmpty ? "Select Type" : type,
                              style: TextStyle(color: type.isEmpty ? Colors.grey : Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          flex: 4,
          child: GestureDetector(
            onTap: () {
              VisaTravelersBottomSheet.show(context, adultsCount: adultsCount, childrenCount: childrenCount, infantsCount: infantsCount);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Travelers",
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.seed, size: 16.sp),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([adultsCount, childrenCount, infantsCount]),
                          builder: (context, _) {
                            final total = adultsCount.value + childrenCount.value + infantsCount.value;
                            return Text(
                              "$total Traveler${total > 1 ? 's' : ''}",
                              style: TextStyle(color: Colors.black87, fontSize: 12.sp, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChips() {
    final chips = ["Most Popular: Tourist Visa", "Fast Processing", "Secure application"];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 10.h,
        children: chips.map((label) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, color: AppColors.seed, size: 14.sp),
                SizedBox(width: 6.w),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 11.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVisaResults() {
    return BlocBuilder<VisaBloc, VisaState>(
      buildWhen: (previous, current) {
        return current is VisaListLoadingState || current is VisaListFailureState || current is VisaListSuccessState;
      },
      builder: (context, state) {
        if (state is VisaListLoadingState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
            child: const Center(child: CircularProgressIndicator()),
          );
        } else if (state is VisaListFailureState) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Center(
              child: Column(
                children: [
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.red, fontSize: 13.sp),
                  ),
                  SizedBox(height: 8.h),
                  ElevatedButton(
                    onPressed: _performSearch,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                    child: Text(
                      "Retry",
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is VisaListSuccessState) {
          final visaList = state.getVisaListResponseEntities.data ?? [];
          if (visaList.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.assignment_late_outlined, size: 48.sp, color: Colors.grey.shade400),
                    SizedBox(height: 12.h),
                    Text(
                      "No visa options available for selected criteria.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available Visa Options",
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.3),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12.r)),
                      child: Text(
                        "${visaList.length} Option${visaList.length > 1 ? 's' : ''}",
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.seed),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visaList.length,
                  itemBuilder: (context, index) {
                    final visa = visaList[index];
                    return _buildVisaCard(visa);
                  },
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildVisaCard(GetVisaListResponseDataEntities visa) {
    return VisaCard(
      visa: visa,
      countryName: destinationCountryName.value,
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.visaDetailsPage,
          arguments: VisaDetailsPageArgs(
            visaId: visa.id.toString(),
            countryName: (destinationCountryName.value.isNotEmpty && destinationCountryName.value != "All Country")
                ? destinationCountryName.value
                : (visa.countryName?.toString() ?? 'Unknown'),
            adultsCount: adultsCount.value,
            childrenCount: childrenCount.value,
            infantsCount: infantsCount.value,
          ),
        );
      },
    );
  }
}
