import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:fly_mm_trip/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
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

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8.r)),
            child: Icon(icon, size: 14.sp, color: AppColors.seed),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.sp, color: Colors.black87, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Traveler List'),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, AppRoutes.addTravelerPage);
          if (result == true && context.mounted) {
            context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
          }
        },
        backgroundColor: AppColors.seed,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: BlocListener<DeleteTravelerBloc, DeleteTravelerState>(
          listener: (context, state) {
            if (state is DeleteTravelerSuccessState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Traveler deleted successfully!'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
              context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
            } else if (state is DeleteTravelerFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.seed,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
          child: BlocBuilder<GetTravelersBloc, GetTravelersState>(
            builder: (context, state) {
              if (state is GetTravelersLoadingState) {
                return const Center(child: CircularProgressIndicator(color: AppColors.seed));
              } else if (state is GetTravelersFailureState) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade300, size: 60.sp),
                        SizedBox(height: 16.h),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16.sp, color: Colors.black87),
                        ),
                        SizedBox(height: 24.h),
                        FilledButton(
                          onPressed: () {
                            context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.seed,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          ),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is GetTravelersSuccessState) {
                final travelers = state.getTravelersEntities.data ?? [];

                if (travelers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.group_off_outlined, color: Colors.grey.shade400, size: 80.sp),
                        SizedBox(height: 16.h),
                        Text(
                          'No Travelers Found',
                          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.black54),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.seed,
                  onRefresh: () async {
                    context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
                  },
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
                    itemCount: travelers.length,
                    separatorBuilder: (context, index) => SizedBox(height: 16.h),
                    itemBuilder: (context, index) {
                      final traveler = travelers[index];
                      final nameParts = [
                        if (_isValid(traveler.midName)) traveler.midName.toString().trim(),
                        if (_isValid(traveler.surName)) traveler.surName.toString().trim(),
                      ];
                      final name = nameParts.join(' ');
                      final type = _isValid(traveler.type) ? traveler.type.toString().trim() : 'Traveler';
                      final dob = traveler.dateOfBirth != null ? DateFormat('dd MMM yyyy').format(traveler.dateOfBirth!) : null;
                      final hasEmail = _isValid(traveler.email);
                      final hasPhone = _isValid(traveler.phone);
                      final hasPassport = _isValid(traveler.passportNumber);
                      final hasGender = _isValid(traveler.gender);

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 8))],
                          border: Border.all(color: AppColors.seed.withValues(alpha: 0.1)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Row: Avatar, Name, Badges, Actions
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 26.r,
                                    backgroundColor: AppColors.seed.withValues(alpha: 0.1),
                                    child: Text(
                                      name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                                      style: TextStyle(color: AppColors.seed, fontWeight: FontWeight.bold, fontSize: 20.sp),
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                name.isNotEmpty ? name : 'No Name Provided',
                                                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            // Action Buttons
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                InkWell(
                                                  onTap: () async {
                                                    final result = await Navigator.pushNamed(
                                                      context,
                                                      AppRoutes.editTravelerPage,
                                                      arguments: traveler,
                                                    );
                                                    if (result == true && context.mounted) {
                                                      context.read<GetTravelersBloc>().add(const FetchGetTravelersEvent());
                                                    }
                                                  },
                                                  borderRadius: BorderRadius.circular(8.r),
                                                  child: Padding(
                                                    padding: EdgeInsets.all(6.w),
                                                    child: HugeIcon(icon: AppIcons.edit, size: 20.sp, color: Colors.blue.shade600),
                                                  ),
                                                ),
                                                SizedBox(width: 4.w),
                                                InkWell(
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (ctx) => AlertDialog(
                                                        title: const Text('Delete Traveler?'),
                                                        content: const Text('Are you sure you want to delete this traveler?'),
                                                        actions: [
                                                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                                          FilledButton(
                                                            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                                                            onPressed: () {
                                                              Navigator.pop(ctx);
                                                              if (traveler.id != null) {
                                                                context.read<DeleteTravelerBloc>().add(
                                                                  SubmitDeleteTravelerEvent(id: int.parse(traveler.id.toString())),
                                                                );
                                                              }
                                                            },
                                                            child: const Text('Delete'),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                  borderRadius: BorderRadius.circular(8.r),
                                                  child: Padding(
                                                    padding: EdgeInsets.all(6.w),
                                                    child: HugeIcon(icon: AppIcons.delete, size: 20.sp, color: Colors.red.shade600),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                              decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(6.r)),
                                              child: Text(
                                                type,
                                                style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: Colors.white),
                                              ),
                                            ),
                                            if (hasGender) ...[
                                              SizedBox(width: 8.w),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(6.r),
                                                  border: Border.all(color: Colors.grey.shade300),
                                                ),
                                                child: Text(
                                                  traveler.gender.toString().trim(),
                                                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500, color: Colors.black54),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (hasEmail || hasPhone || hasPassport || dob != null) ...[
                                SizedBox(height: 16.h),
                                Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: Column(
                                    children: [
                                      if (hasEmail) _buildInfoItem(Icons.email_outlined, traveler.email.toString().trim()),
                                      if (hasPhone) _buildInfoItem(Icons.phone_outlined, traveler.phone.toString().trim()),
                                      if (dob != null) _buildInfoItem(Icons.cake_outlined, dob),
                                      if (hasPassport) _buildInfoItem(Icons.badge_outlined, traveler.passportNumber.toString().trim()),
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
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
