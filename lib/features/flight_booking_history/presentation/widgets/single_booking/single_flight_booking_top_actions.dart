import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Builder(
                builder: (context) {
                  String? ref;
                  final bRef = data.bookingRef?.toString().trim();
                  final pnr = data.pnrCode?.toString().trim();
                  if (bRef != null && bRef.isNotEmpty && bRef.toLowerCase() != 'null' && bRef.toLowerCase() != 'undefined') {
                    ref = bRef.toUpperCase();
                  } else if (pnr != null && pnr.isNotEmpty && pnr.toLowerCase() != 'null' && pnr.toLowerCase() != 'undefined') {
                    ref = pnr.toUpperCase();
                  }
                  if (ref == null) return const SizedBox.shrink();

                  return Row(
                    children: [
                      Flexible(
                        child: Text(
                          '#$ref',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CopyButton(textToCopy: ref),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            if (enumStatus != null) StatusChip(status: enumStatus),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // 1. Pay With Bank
              ElevatedButton.icon(
                onPressed: () {
                  final payableAmount = double.tryParse(data.payableAmount?.toString() ?? data.due?.toString() ?? '0') ?? 0.0;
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
                icon: const Icon(Icons.account_balance, size: 16),
                label: const Text('Pay With Bank', style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF388E3C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
              const SizedBox(width: 8),

              // 2. Support
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: true,
                    builder: (dialogContext) => BlocProvider(
                      create: (_) => getIt<CreateSupportBookingBloc>(),
                      child: BookingSupportDialog(data: data),
                    ),
                  );
                },
                icon: const Icon(Icons.headset_mic, size: 16),
                label: const Text('Support', style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
              const SizedBox(width: 8),

              // 3. Download Ticket
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.singleFlightBookingPdfPreview, arguments: data);
                },
                icon: const Icon(Icons.download, size: 16),
                label: const Text('Download Ticket', style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B6A3B),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
              const SizedBox(width: 8),

              // 4. Cancel Booking
              BlocListener<CancelBookingBloc, CancelBookingState>(
                listener: (context, state) {
                  if (state is CancelBookingLoadingState) {
                    AppLoader.showLoadingDialog(context);
                  } else if (state is CancelBookingFailureState) {
                    Navigator.of(context, rootNavigator: true).pop();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                  } else if (state is CancelBookingSuccessState) {
                    Navigator.of(context, rootNavigator: true).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.cancelBookingEntities.message ?? 'Booking cancelled successfully'),
                        backgroundColor: AppColors.seed,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                    );
                    context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(data.id.toString()));
                  }
                },
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (isCancelled || isIssued || isRefunded) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot cancel booking with status: $bookingStatus')));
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
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Cancel Booking', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
