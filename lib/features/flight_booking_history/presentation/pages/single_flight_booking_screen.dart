import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/widgets/app_loader.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/notifiers/flight_booking_fare_notifier.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_fare_card.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_segments_card.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_top_actions.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_travelers_card.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/get_single_flight_booking_entities.dart';
import '../bloc/single_flight_booking_bloc.dart';

class SingleFlightBookingScreen extends StatefulWidget {
  final dynamic id;

  const SingleFlightBookingScreen({super.key, required this.id});

  @override
  State<SingleFlightBookingScreen> createState() => _SingleFlightBookingScreenState();
}

class _SingleFlightBookingScreenState extends State<SingleFlightBookingScreen> {
  final FlightBookingFareNotifier _fareNotifier = FlightBookingFareNotifier();

  @override
  void initState() {
    super.initState();
    context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(widget.id.toString()));
  }

  @override
  void dispose() {
    _fareNotifier.dispose();
    super.dispose();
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
        appBar: const CustomAppBar(title: 'Booking Details'),
        body: SafeArea(
          top: false,
          child: BlocBuilder<SingleFlightBookingBloc, SingleFlightBookingState>(
            builder: (context, state) {
              if (state is SingleFlightBookingLoadingState) {
                return Center(child: AppLoader.showLoadingWidget(context));
              } else if (state is SingleFlightBookingFailureState) {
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
                          'Unable to load details',
                          style: GoogleFonts.montserrat(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          state.message,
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
                          onPressed: () {
                            context.read<SingleFlightBookingBloc>().add(
                              FetchSingleFlightBookingEvent(widget.id.toString()),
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
              } else if (state is SingleFlightBookingSuccessState) {
                final data = state.singleFlightBookingEntities.data;
                if (data == null) {
                  return Center(
                    child: Text(
                      'No booking details found',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }
                return _buildContent(data);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(GetSingleFlightBookingDataEntities data) {
    return RefreshIndicator(
      color: AppColors.seed,
      onRefresh: () async {
        context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(widget.id.toString()));
      },
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleFlightBookingTopActions(data: data, fareNotifier: _fareNotifier),
            SizedBox(height: 14.h),
            SingleFlightBookingFareCard(data: data, fareNotifier: _fareNotifier),
            if (data.segment != null && data.segment!.isNotEmpty) ...[
              SizedBox(height: 14.h),
              SingleFlightBookingSegmentsCard(segments: data.segment!),
            ],
            if (data.traveler != null && data.traveler!.isNotEmpty) ...[
              SizedBox(height: 14.h),
              SingleFlightBookingTravelersCard(travelers: data.traveler!),
            ],
          ],
        ),
      ),
    );
  }
}
