import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fly_mm_trip/app/routes/app_routes.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_flight_booking_list_entities.dart' as list_entities;
import 'package:fly_mm_trip/features/flight_booking_history/domain/entities/get_single_flight_booking_entities.dart';
import '../../../../../../core/di/injection_container.dart';
import '../../../../../../core/widgets/app_alert_dialog.dart';
import '../../../../../../core/widgets/app_loader.dart';
import '../../../../booking_support/presentation/bloc/create_support_booking_bloc.dart';
import '../../../../manual_bank_transfer/presentation/pages/booking_request_received_page.dart';
import '../../bloc/cancel_booking/cancel_booking_bloc.dart';
import '../../bloc/single_flight_booking_bloc.dart';
import '../../notifiers/flight_booking_fare_notifier.dart';
import '../copy_button.dart';
import '../status_chip.dart';
import 'booking_support_dialog.dart';

class SingleFlightBookingTopActions extends StatelessWidget {
  final GetSingleFlightBookingDataEntities data;
  final FlightBookingFareNotifier fareNotifier;

  const SingleFlightBookingTopActions({super.key, required this.data, required this.fareNotifier});

  @override
  Widget build(BuildContext context) {
    list_entities.Status? enumStatus;
    try {
      enumStatus = list_entities.Status.values.firstWhere((e) => e.toString().split('.').last == data.status);
    } catch (_) {}

    final String bookingStatus = (data.bookingStatus ?? data.status ?? '').toString().trim().toUpperCase();
    final bool isCancelled = bookingStatus == 'CANCELLED';
    final bool isIssued = bookingStatus == 'ISSUED';
    final bool isRefunded = bookingStatus == 'REFUNDED';

    String? ref;
    String refLabel = 'BOOKING REF';
    final bRef = data.bookingRef?.toString().trim();
    final pnr = data.pnrCode?.toString().trim();
    if (bRef != null && bRef.isNotEmpty && bRef.toLowerCase() != 'null' && bRef.toLowerCase() != 'undefined') {
      ref = bRef.toUpperCase();
      refLabel = 'BOOKING REF';
    } else if (pnr != null && pnr.isNotEmpty && pnr.toLowerCase() != 'null' && pnr.toLowerCase() != 'undefined') {
      ref = pnr.toUpperCase();
      refLabel = 'PNR CODE';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Reference Header Card
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 1.0),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.025),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (ref != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            refLabel,
                            style: GoogleFonts.montserrat(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.7,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '#$ref',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              CopyButton(textToCopy: ref),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  if (enumStatus != null) ...[
                    SizedBox(width: 8.w),
                    StatusChip(status: enumStatus),
                  ],
                ],
              ),
              SizedBox(height: 16.h),
              Divider(height: 1, color: AppColors.borderLight),
              SizedBox(height: 14.h),

              // Quick Action Grid (clean 2x2 layout, no horizontal cutoff)
              BlocListener<CancelBookingBloc, CancelBookingState>(
                listener: (context, state) {
                  if (state is CancelBookingLoadingState) {
                    AppLoader.showLoadingDialog(context);
                  } else if (state is CancelBookingFailureState) {
                    Navigator.of(context, rootNavigator: true).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message, style: GoogleFonts.montserrat(fontSize: 12.5.sp)),
                        backgroundColor: AppColors.seed,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                    );
                  } else if (state is CancelBookingSuccessState) {
                    Navigator.of(context, rootNavigator: true).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.cancelBookingEntities.message ?? 'Booking cancelled successfully',
                          style: GoogleFonts.montserrat(fontSize: 12.5.sp),
                        ),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                    );
                    context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(data.id.toString()));
                  }
                },
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.account_balance_outlined,
                            label: 'Pay With Bank',
                            fgColor: const Color(0xFF047857),
                            bgColor: const Color(0xFFECFDF5),
                            borderColor: const Color(0xFFA7F3D0),
                            onTap: () {
                              final payableAmount =
                                  double.tryParse(data.payableAmount?.toString() ?? data.due?.toString() ?? '0') ?? 0.0;
                              Navigator.pushNamed(
                                context,
                                AppRoutes.bookingRequestReceivedPage,
                                arguments: BookingRequestReceivedArgs(
                                  invoiceId: data.invoiceId?.toString() ?? '',
                                  invoiceNumber: data.invoiceNumber?.toString(),
                                  payableAmount: payableAmount,
                                  bookingRef: data.bookingRef?.toString() ?? data.pnrCode?.toString(),
                                  bookingId: data.id,
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.download_rounded,
                            label: 'Download Ticket',
                            fgColor: AppColors.heroDarkStart,
                            bgColor: const Color(0xFFF1F5F9),
                            borderColor: AppColors.border,
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.singleFlightBookingPdfPreview, arguments: data);
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.headset_mic_outlined,
                            label: 'Support',
                            fgColor: AppColors.textPrimary,
                            bgColor: AppColors.surface,
                            borderColor: AppColors.border,
                            onTap: () {
                              showDialog(
                                context: context,
                                barrierDismissible: true,
                                builder: (dialogContext) => BlocProvider(
                                  create: (_) => getIt<CreateSupportBookingBloc>(),
                                  child: BookingSupportDialog(data: data),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.cancel_outlined,
                            label: 'Cancel Booking',
                            fgColor: (isCancelled || isIssued || isRefunded)
                                ? AppColors.textSecondary.withValues(alpha: 0.6)
                                : const Color(0xFFB91C1C),
                            bgColor: (isCancelled || isIssued || isRefunded)
                                ? AppColors.scaffoldBg
                                : const Color(0xFFFEF2F2),
                            borderColor: (isCancelled || isIssued || isRefunded)
                                ? AppColors.borderLight
                                : const Color(0xFFFECACA),
                            onTap: () {
                              if (isCancelled || isIssued || isRefunded) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Cannot cancel booking with status: $bookingStatus',
                                      style: GoogleFonts.montserrat(fontSize: 12.5.sp),
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                  ),
                                );
                                return;
                              }
                              AppAlertDialog.show(
                                context,
                                type: AppAlertType.danger,
                                title: 'Cancel booking?',
                                message: 'Are you sure you want to cancel this booking?',
                                confirmText: 'Cancel booking',
                                cancelText: 'No, Keep it',
                                onConfirm: () {
                                  if (data.id != null) {
                                    context.read<CancelBookingBloc>().add(SubmitCancelBookingEvent(id: data.id.toString()));
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color fgColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15.sp, color: fgColor),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
