import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/constant/app_icons.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../bloc/delete_traveler/delete_traveler_bloc.dart';
import '../bloc/delete_traveler/delete_traveler_event.dart';
import '../bloc/delete_traveler/delete_traveler_state.dart';
import '../bloc/get_travelers/get_travelers_bloc.dart';

class TraverlersListPage extends StatefulWidget {
  const TraverlersListPage({super.key});

  @override
  State<TraverlersListPage> createState() => _TraverlersListPageState();
}

class _TraverlersListPageState extends State<TraverlersListPage> {
  @override
  void initState() {
    super.initState();
    context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
  }

  bool _isValid(dynamic val) {
    if (val == null) return false;
    final str = val.toString().trim();
    if (str.isEmpty) return false;
    final lower = str.toLowerCase();
    return lower != 'null' && lower != 'undefined' && lower != 'n/a' && lower != '--' && lower != '-';
  }

  String _buildInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'T';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showStatusSnackBar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: AppColors.surface, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.montserrat(
                    color: AppColors.surface,
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );
  }

  Future<void> _openAddTraveler() async {
    HapticFeedback.lightImpact();
    final result = await Navigator.pushNamed(context, AppRoutes.addTravelerPage);
    if (result == true && mounted) {
      context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
    }
  }

  void _confirmDelete(BuildContext context, dynamic travelerId, String name) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        titlePadding: EdgeInsets.fromLTRB(22.w, 22.h, 22.w, 8.h),
        contentPadding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 20.h),
        actionsPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        title: Text(
          'Delete traveler?',
          style: GoogleFonts.montserrat(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to remove ${name.isNotEmpty ? name : 'this traveler'} from your saved list?',
          style: GoogleFonts.montserrat(
            fontSize: 13.sp,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w600),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: AppColors.surface,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              if (travelerId != null) {
                context.read<DeleteTravelerBloc>().add(
                  SubmitDeleteTravelerEvent(id: int.parse(travelerId.toString())),
                );
              }
            },
            child: Text(
              'Delete',
              style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Icon(icon, size: 14.sp, color: AppColors.textSecondary),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.montserrat(
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const CustomAppBar(title: 'Travelers'),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddTraveler,
          backgroundColor: AppColors.seed,
          foregroundColor: AppColors.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
          icon: Icon(Icons.add_rounded, size: 20.sp),
          label: Text(
            'Add Traveler',
            style: GoogleFonts.montserrat(fontSize: 13.sp, fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          top: false,
          child: BlocListener<DeleteTravelerBloc, DeleteTravelerState>(
            listener: (context, state) {
              if (state is DeleteTravelerSuccessState) {
                _showStatusSnackBar(
                  message: 'Traveler deleted successfully!',
                  backgroundColor: AppColors.success,
                  icon: Icons.check_circle_rounded,
                );
                context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
              } else if (state is DeleteTravelerFailureState) {
                _showStatusSnackBar(
                  message: state.message,
                  backgroundColor: AppColors.seed,
                  icon: Icons.error_outline_rounded,
                );
              }
            },
            child: BlocBuilder<GetTravelersBloc, GetTravelersState>(
              builder: (context, state) {
                Widget child;

                if (state is GetTravelersLoadingState ||
                    (state is! GetTravelersSuccessState && state is! GetTravelersFailureState)) {
                  child = KeyedSubtree(
                    key: const ValueKey('travelers_list_loading'),
                    child: _buildLoadingState(),
                  );
                } else if (state is GetTravelersFailureState) {
                  child = KeyedSubtree(
                    key: const ValueKey('travelers_list_error'),
                    child: _buildErrorState(state.message),
                  );
                } else {
                  final travelers = (state as GetTravelersSuccessState).getTravelersEntities.data ?? [];

                  if (travelers.isEmpty) {
                    child = KeyedSubtree(
                      key: const ValueKey('travelers_list_empty'),
                      child: _buildEmptyState(),
                    );
                  } else {
                    child = KeyedSubtree(
                      key: const ValueKey('travelers_list_content'),
                      child: RefreshIndicator(
                        color: AppColors.seed,
                        onRefresh: () async {
                          context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                              child: Text(
                                '${travelers.length} Saved ${travelers.length == 1 ? 'Traveler' : 'Travelers'}',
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
                                padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 92.h),
                                itemCount: travelers.length,
                                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final traveler = travelers[index];
                              final nameParts = [
                                if (_isValid(traveler.midName)) traveler.midName.toString().trim(),
                                if (_isValid(traveler.surName)) traveler.surName.toString().trim(),
                              ];
                              final name = nameParts.join(' ');
                              final type = _isValid(traveler.type) ? traveler.type.toString().trim() : 'Traveler';
                              final dob = traveler.dateOfBirth != null
                                  ? DateFormat('dd MMM yyyy').format(traveler.dateOfBirth!)
                                  : null;
                              final hasEmail = _isValid(traveler.email);
                              final hasPhone = _isValid(traveler.phone);
                              final hasPassport = _isValid(traveler.passportNumber);
                              final hasGender = _isValid(traveler.gender);
                              final hasDetails = hasEmail || hasPhone || hasPassport || dob != null;

                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(18.r),
                                  border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.textPrimary.withValues(alpha: 0.03),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(15.w),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header Row: Avatar, Name, Badges, Edit/Delete Actions
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 44.w,
                                            height: 44.w,
                                            decoration: const BoxDecoration(
                                              color: AppColors.seedLightest,
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              _buildInitials(name),
                                              style: GoogleFonts.montserrat(
                                                color: AppColors.seed,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15.sp,
                                                letterSpacing: 0.4,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name.isNotEmpty ? name : 'No Name Provided',
                                                  style: GoogleFonts.montserrat(
                                                    fontSize: 14.5.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.textPrimary,
                                                    letterSpacing: -0.2,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: 5.h),
                                                Wrap(
                                                  spacing: 6.w,
                                                  runSpacing: 4.h,
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.5.h),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.seedLightest,
                                                        borderRadius: BorderRadius.circular(6.r),
                                                      ),
                                                      child: Text(
                                                        type.toUpperCase(),
                                                        style: GoogleFonts.montserrat(
                                                          fontSize: 9.5.sp,
                                                          fontWeight: FontWeight.w700,
                                                          color: AppColors.seed,
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ),
                                                    if (hasGender)
                                                      Container(
                                                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.5.h),
                                                        decoration: BoxDecoration(
                                                          color: AppColors.borderLight,
                                                          borderRadius: BorderRadius.circular(6.r),
                                                        ),
                                                        child: Text(
                                                          traveler.gender.toString().trim(),
                                                          style: GoogleFonts.montserrat(
                                                            fontSize: 9.5.sp,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors.textSecondary,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          // Edit button
                                          Material(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(10.r),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(10.r),
                                              onTap: () async {
                                                HapticFeedback.selectionClick();
                                                final result = await Navigator.pushNamed(
                                                  context,
                                                  AppRoutes.editTravelerPage,
                                                  arguments: traveler,
                                                );
                                                if (result == true && context.mounted) {
                                                  context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
                                                }
                                              },
                                              child: SizedBox(
                                                width: 34.w,
                                                height: 34.w,
                                                child: Center(
                                                  child: HugeIcon(
                                                    icon: AppIcons.edit,
                                                    size: 17.sp,
                                                    color: const Color(0xFF1D4ED8),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          // Delete button
                                          Material(
                                            color: const Color(0xFFFEF2F2),
                                            borderRadius: BorderRadius.circular(10.r),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(10.r),
                                              onTap: () => _confirmDelete(context, traveler.id, name),
                                              child: SizedBox(
                                                width: 34.w,
                                                height: 34.w,
                                                child: Center(
                                                  child: HugeIcon(
                                                    icon: AppIcons.delete,
                                                    size: 17.sp,
                                                    color: const Color(0xFFB91C1C),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Details Box
                                      if (hasDetails) ...[
                                        SizedBox(height: 12.h),
                                        Container(
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.scaffoldBg,
                                            borderRadius: BorderRadius.circular(12.r),
                                            border: Border.all(color: AppColors.borderLight),
                                          ),
                                          child: Column(
                                            children: [
                                              if (hasEmail) ...[
                                                _buildInfoRow(Icons.email_outlined, 'Email', traveler.email.toString().trim()),
                                                if (hasPhone || dob != null || hasPassport) SizedBox(height: 9.h),
                                              ],
                                              if (hasPhone) ...[
                                                _buildInfoRow(Icons.phone_outlined, 'Phone', traveler.phone.toString().trim()),
                                                if (dob != null || hasPassport) SizedBox(height: 9.h),
                                              ],
                                              if (dob != null) ...[
                                                _buildInfoRow(Icons.cake_outlined, 'Date of Birth', dob),
                                                if (hasPassport) SizedBox(height: 9.h),
                                              ],
                                              if (hasPassport)
                                                _buildInfoRow(Icons.badge_outlined, 'Passport', traveler.passportNumber.toString().trim()),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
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

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28.w,
            height: 28.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.seed,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Loading travelers...',
            style: GoogleFonts.montserrat(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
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
                child: Icon(Icons.group_off_outlined, size: 34.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              Text(
                'No saved travelers yet',
                style: GoogleFonts.montserrat(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Save passenger details once for faster bookings every time.',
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
              'Unable to load travelers',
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
              style: GoogleFonts.montserrat(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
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
              onPressed: () => context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent()),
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
