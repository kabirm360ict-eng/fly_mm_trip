import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';
import '../bloc/visa_bloc.dart';
import '../widgets/visa_card.dart';
import 'visa_details_page.dart';

class VisaListPageArgs {
  final String countryId;
  final String visaType;
  final String countryName;
  final int adultsCount;
  final int childrenCount;
  final int infantsCount;

  VisaListPageArgs({
    required this.countryId,
    required this.visaType,
    required this.countryName,
    this.adultsCount = 1,
    this.childrenCount = 0,
    this.infantsCount = 0,
  });
}

class VisaListPage extends StatefulWidget {
  final VisaListPageArgs args;

  const VisaListPage({super.key, required this.args});

  @override
  State<VisaListPage> createState() => _VisaListPageState();
}

class _VisaListPageState extends State<VisaListPage> {
  @override
  void initState() {
    super.initState();
    context.read<VisaBloc>().add(GetVisaListEvent(countryId: widget.args.countryId, visaType: widget.args.visaType));
  }

  @override
  Widget build(BuildContext context) {
    final isAll = widget.args.countryName.trim().isEmpty || widget.args.countryName == 'All Country';
    final title = isAll ? 'Visa Options' : '${widget.args.countryName} Visa';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: CustomAppBar(title: title),
        body: SafeArea(
          top: false,
          child: BlocBuilder<VisaBloc, VisaState>(
            buildWhen: (previous, current) {
              return current is VisaListLoadingState || current is VisaListFailureState || current is VisaListSuccessState;
            },
            builder: (context, state) {
              if (state is VisaListLoadingState) {
                return Center(child: AppLoader.showLoadingWidget(context));
              } else if (state is VisaListFailureState) {
                return _buildErrorState(state.message);
              } else if (state is VisaListSuccessState) {
                final visaList = state.getVisaListResponseEntities.data ?? [];
                if (visaList.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  color: AppColors.seed,
                  onRefresh: () async {
                    context.read<VisaBloc>().add(
                      GetVisaListEvent(countryId: widget.args.countryId, visaType: widget.args.visaType),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                        child: Text(
                          '${visaList.length} ${visaList.length == 1 ? 'Option' : 'Options'} Available',
                          style: GoogleFonts.montserrat(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 28.h),
                          itemCount: visaList.length,
                          separatorBuilder: (context, index) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) => _buildVisaCard(visaList[index]),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVisaCard(GetVisaListResponseDataEntities visa) {
    return VisaCard(
      visa: visa,
      countryName: widget.args.countryName,
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pushNamed(
          context,
          AppRoutes.visaDetailsPage,
          arguments: VisaDetailsPageArgs(
            visaId: visa.id.toString(),
            countryName: (widget.args.countryName.isNotEmpty && widget.args.countryName != 'All Country')
                ? widget.args.countryName
                : (visa.countryName?.toString() ?? 'Unknown'),
            adultsCount: widget.args.adultsCount,
            childrenCount: widget.args.childrenCount,
            infantsCount: widget.args.infantsCount,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        context.read<VisaBloc>().add(
          GetVisaListEvent(countryId: widget.args.countryId, visaType: widget.args.visaType),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.65,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
                child: Icon(Icons.assignment_late_outlined, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                'No visa options found',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Try selecting a different country or visa type.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: const BoxDecoration(color: AppColors.seedLightest, shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, color: AppColors.seed, size: 32.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load visas',
              style: GoogleFonts.montserrat(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 13.sp, color: AppColors.textSecondary, height: 1.4),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.seed,
                foregroundColor: AppColors.surface,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
              ),
              onPressed: () {
                context.read<VisaBloc>().add(
                  GetVisaListEvent(countryId: widget.args.countryId, visaType: widget.args.visaType),
                );
              },
              child: Text(
                'Try Again',
                style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
