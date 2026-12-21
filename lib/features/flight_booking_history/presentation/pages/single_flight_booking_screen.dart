import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';
import 'package:fly_mm_trip/core/widgets/app_loader.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/entities/get_single_flight_booking_entities.dart';
import '../bloc/single_flight_booking_bloc.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/notifiers/flight_booking_fare_notifier.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_fare_card.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_segments_card.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_top_actions.dart';
import 'package:fly_mm_trip/features/flight_booking_history/presentation/widgets/single_booking/single_flight_booking_travelers_card.dart';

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
    return Scaffold(
      appBar: const CustomAppBar(title: 'Flight Booking Details'),
      body: SafeArea(
        child: BlocBuilder<SingleFlightBookingBloc, SingleFlightBookingState>(
          builder: (context, state) {
            if (state is SingleFlightBookingLoadingState) {
              return Center(child: AppLoader.showLoadingWidget(context));
            } else if (state is SingleFlightBookingFailureState) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.seed, size: 60),
                    const SizedBox(height: 16),
                    Text(state.message, style: const TextStyle(fontSize: 16, color: Colors.black54)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.seed),
                      onPressed: () {
                        context.read<SingleFlightBookingBloc>().add(FetchSingleFlightBookingEvent(widget.id.toString()));
                      },
                      child: const Text('Retry', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            } else if (state is SingleFlightBookingSuccessState) {
              final data = state.singleFlightBookingEntities.data;
              if (data == null) {
                return const Center(child: Text('No details found'));
              }
              return _buildContent(data);
            }
            return const SizedBox.shrink();
          },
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
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleFlightBookingTopActions(data: data, fareNotifier: _fareNotifier),
            const SizedBox(height: 24),
            SingleFlightBookingFareCard(data: data, fareNotifier: _fareNotifier),
            if (data.segment != null && data.segment!.isNotEmpty) ...[
              const SizedBox(height: 16),
              SingleFlightBookingSegmentsCard(segments: data.segment!),
            ],
            if (data.traveler != null && data.traveler!.isNotEmpty) ...[
              const SizedBox(height: 16),
              SingleFlightBookingTravelersCard(travelers: data.traveler!),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
