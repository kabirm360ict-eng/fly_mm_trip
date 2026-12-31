import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/utilities/amount_formatter.dart';
import '../pages/baggage_tab.dart';
import '../pages/fare_details_tab.dart';
import '../pages/passenger_step_page.dart';
import '../pages/review_and_payment_step.dart';
import '../widgets/traveler_form.dart';
import '../../../../core/utilities/name_sanitizer.dart';
import '../../../traveler/domain/entities/create_traveler_request_entities.dart';
import '../../../traveler/presentation/bloc/create_traveler/create_traveler_bloc.dart';
import '../../../traveler/presentation/bloc/create_traveler/create_traveler_event.dart';
import '../../../traveler/presentation/bloc/create_traveler/create_traveler_state.dart';
import '../widgets/flight_countdown_timer.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';
import '../bloc/flight_revalidate/flight_revalidate_bloc.dart';
import '../bloc/flight_revalidate/flight_revalidate_event.dart';
import '../bloc/flight_revalidate/flight_revalidate_state.dart';
import '../bloc/flight_search/flight_search_bloc.dart';
import '../bloc/fare_rules/fare_rules_bloc.dart';
import '../bloc/fare_rules/fare_rules_event.dart';
import '../bloc/fare_rules/fare_rules_state.dart';
import 'fare_rules_tab.dart';
import 'flight_details_tab.dart';
import 'policy_tab.dart';
import 'dart:convert';
import '../../../../app/routes/app_routes.dart';
import '../bloc/flight_booking/flight_booking_bloc.dart';
import '../../domain/usecases/flight_booking_usecase.dart';
import '../../../../features/payment/presentation/bloc/payment_bloc.dart';
import '../../../../features/flight/presentation/widgets/booking_loading_overlay.dart';
import '../../../manual_bank_transfer/presentation/pages/booking_request_received_page.dart';

class BookingFlowPageArgs {
  final FlightSearchSseResponseEntities flight;
  final int adultCount;
  final int childCount;
  final int infantCount;
  final List<String>? childTypes;
  final List<int?>? childAges;

  BookingFlowPageArgs({required this.flight, this.adultCount = 1, this.childCount = 0, this.infantCount = 0, this.childTypes, this.childAges});
}

class BookingFlowPage extends StatefulWidget {
  final BookingFlowPageArgs args;

  const BookingFlowPage({super.key, required this.args});

  @override
  State<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends State<BookingFlowPage> {
  final ValueNotifier<int> currentTabIndex = ValueNotifier(0);
  int _currentStep = 0; // 0 = Flight, 1 = Passenger, 2 = Payment

  late final List<GlobalKey<TravelerFormState>> _adultKeys;
  late final List<GlobalKey<TravelerFormState>> _childKeys;
  late final List<GlobalKey<TravelerFormState>> _infantKeys;
  late final List<int?> _childAges;
  late final List<String> _childTypes;

  String _paymentMethod = 'CASH';

  @override
  void initState() {
    super.initState();
    _adultKeys = List.generate(widget.args.adultCount, (_) => GlobalKey<TravelerFormState>());
    _childKeys = List.generate(widget.args.childCount, (_) => GlobalKey<TravelerFormState>());
    _infantKeys = List.generate(widget.args.infantCount, (_) => GlobalKey<TravelerFormState>());

    _childAges = widget.args.childAges ?? List.generate(widget.args.childCount, (_) => null);
    _childTypes = widget.args.childTypes ?? List.generate(widget.args.childCount, (_) => 'CHD');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchRevalidate();
    });
  }

  void _fetchRevalidate() {
    final flightEntity = widget.args.flight;
    final sId = flightEntity.searchId?.toString() ?? flightEntity.apiSearchId?.toString() ?? '';
    final fId = flightEntity.flightId?.toString() ?? flightEntity.flights?.firstOrNull?.id?.toString() ?? '';

    context.read<FlightRevalidateBloc>().add(FetchFlightRevalidateEvent(searchId: sId, flightId: fId));
    if (sId.isNotEmpty && fId.isNotEmpty) {
      context.read<FareRulesBloc>().add(GetFareRulesEvent(searchId: sId, flightId: fId));
    }
  }

  @override
  void dispose() {
    currentTabIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CreateTravelerBloc, CreateTravelerState>(
          listener: (context, createTravelerState) {
            if (createTravelerState is CreateTravelerSuccessState) {
              setState(() {
                _currentStep++;
              });
            } else if (createTravelerState is CreateTravelerFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(createTravelerState.message),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
        ),
        BlocListener<FlightBookingBloc, FlightBookingState>(
          listener: (context, state) {
            if (state is FlightBookingSuccessState) {
              final invoiceId = state.flightBookingEntities.invoiceId;
              final invoiceNumber = state.flightBookingEntities.invoiceNumber;
              final totalAmount = state.flightBookingEntities.totalAmount;
              final bookingRef = state.flightBookingEntities.data?.bookingRef;
              final bookingId = state.flightBookingEntities.data?.bookingId;

              double parsedPayable = 0.0;
              if (totalAmount != null) {
                parsedPayable = double.tryParse(totalAmount.toString()) ?? 0.0;
              }
              if (parsedPayable <= 0) {
                final revalidateState = context.read<FlightRevalidateBloc>().state;
                if (revalidateState is FlightRevalidateSuccessState && revalidateState.flightRevalidateResponse.data != null) {
                  final fareStr = revalidateState.flightRevalidateResponse.data?.fare?.payable?.toString();
                  parsedPayable = double.tryParse(fareStr ?? '0') ?? 0.0;
                }
              }

              Navigator.pushReplacementNamed(
                context,
                AppRoutes.bookingRequestReceivedPage,
                arguments: BookingRequestReceivedArgs(
                  invoiceId: invoiceId?.toString() ?? '',
                  invoiceNumber: invoiceNumber?.toString(),
                  payableAmount: parsedPayable > 0 ? parsedPayable : (double.tryParse(widget.args.flight.fare?.payable?.toString() ?? '0') ?? 0.0),
                  bookingRef: bookingRef?.toString(),
                  bookingId: bookingId,
                ),
              );
            } else if (state is FlightBookingFailureState) {
              String errorMsg = state.message;
              if (state.response?.data != null) {
                final ref = state.response!.data!.bookingRef;
                if (ref != null) {
                  errorMsg += '\nBooking Ref: $ref';
                }
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errorMsg),
                  duration: const Duration(seconds: 4),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
        ),
        BlocListener<PaymentBloc, PaymentState>(
          listener: (context, state) {
            if (state is SslPaymentSuccessState) {
              final redirectUrl = state.sslPaymentResponseEntities.redirectUrl;
              if (redirectUrl != null && redirectUrl.isNotEmpty) {
                Navigator.pushReplacementNamed(context, AppRoutes.sslWebviewPage, arguments: redirectUrl);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Payment initialized but no redirect URL received.'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                );
              }
            } else if (state is SslPaymentFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Payment failed: ${state.message}'),
                  duration: const Duration(seconds: 4),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
              );
            }
          },
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              body: Column(
                children: [
                  _buildDeepNavyHeader(),
                  Expanded(
                    child: BlocBuilder<FlightRevalidateBloc, FlightRevalidateState>(
                      builder: (context, state) {
                        if (state is FlightRevalidateLoadingState || state is FlightRevalidateInitialState) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.seed));
                        } else if (state is FlightRevalidateFailureState) {
                          return _buildFlightUnavailableView();
                        } else if (state is FlightRevalidateSuccessState) {
                          final revalidateData = state.flightRevalidateResponse.data;

                          if (revalidateData == null) {
                            return _buildFlightUnavailableView();
                          }

                          return Column(
                            children: [
                              if (_currentStep == 0) ...[
                                Padding(
                                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                                  child: _buildModernTabs(),
                                ),
                                SizedBox(height: 14.h),
                              ],
                              Expanded(
                                child: SingleChildScrollView(
                                  physics: const DynamicScrollPhysics(),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (_currentStep != 0) SizedBox(height: 14.h),
                                        _buildStepContent(revalidateData),
                                        SizedBox(height: 28.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: BlocBuilder<FlightRevalidateBloc, FlightRevalidateState>(
                builder: (context, state) {
                  if (state is FlightRevalidateSuccessState && state.flightRevalidateResponse.data != null) {
                    final fare =
                        state.flightRevalidateResponse.data?.fare?.payable?.toString() ?? widget.args.flight.fare?.payable?.toString() ?? '0';
                    return _buildBottomBar(fare);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            BlocBuilder<CreateTravelerBloc, CreateTravelerState>(
              builder: (context, createTravelerState) {
                return BlocBuilder<FlightBookingBloc, FlightBookingState>(
                  builder: (context, flightBookingState) {
                    return BlocBuilder<PaymentBloc, PaymentState>(
                      builder: (context, paymentState) {
                        if (createTravelerState is CreateTravelerLoadingState ||
                            flightBookingState is FlightBookingLoadingState ||
                            paymentState is SslPaymentLoadingState) {
                          return const Positioned.fill(
                            child: PopScope(canPop: false, child: AbsorbPointer(child: BookingLoadingOverlay())),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(dynamic revalidateData) {
    final revalidateState = context.read<FlightRevalidateBloc>().state;
    bool isDomestic = false;

    if (revalidateState is FlightRevalidateSuccessState && revalidateState.flightRevalidateResponse.data != null) {
      isDomestic = revalidateState.flightRevalidateResponse.data!.domesticFlight == true;
    } else {
      final firstOption = widget.args.flight.flights?.firstOrNull?.options?.firstOrNull;
      isDomestic = firstOption?.departure?.country?.toLowerCase() == 'bangladesh' && firstOption?.arrival?.country?.toLowerCase() == 'bangladesh';
    }

    final step0 = ValueListenableBuilder<int>(
      valueListenable: currentTabIndex,
      builder: (context, tabIndex, _) {
        switch (tabIndex) {
          case 0:
            return FlightDetailsTab(flight: revalidateData);
          case 1:
            return FareDetailsTab(
              flight: revalidateData,
              adultCount: widget.args.adultCount,
              childCount: widget.args.childCount,
              infantCount: widget.args.infantCount,
            );
          case 2:
            return BaggageTab(flight: revalidateData);
          case 3:
            final sId =
                widget.args.flight.searchId?.toString() ??
                widget.args.flight.apiSearchId?.toString() ??
                (revalidateData?.apiSearchId?.toString()) ??
                '';
            final fId =
                widget.args.flight.flightId?.toString() ??
                (revalidateData?.flightId?.toString()) ??
                widget.args.flight.flights?.firstOrNull?.id?.toString() ??
                '';
            if (sId.isEmpty || fId.isEmpty) {
              return const PolicyTab();
            }

            return BlocBuilder<FareRulesBloc, FareRulesState>(
              builder: (context, state) {
                if (state is FareRulesSuccessState) {
                  final data = state.fareRules.data;
                  final hasData =
                      data != null &&
                      (data is! String || data.trim().isNotEmpty) &&
                      (data is! List || data.isNotEmpty) &&
                      (data is! Map || data.isNotEmpty);

                  if (hasData) {
                    return FareRulesTab(searchId: sId, flightId: fId);
                  }
                  return const PolicyTab();
                }

                if (state is FareRulesLoadingState || state is FareRulesInitialState) {
                  return FareRulesTab(searchId: sId, flightId: fId);
                }

                return const PolicyTab();
              },
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );

    final step1 = PassengerStep(
      key: const ValueKey('PassengerStep'),
      isDomestic: isDomestic,
      adultCount: widget.args.adultCount,
      childCount: widget.args.childCount,
      infantCount: widget.args.infantCount,
      childAges: _childAges,
      childTypes: _childTypes,
      adultKeys: _adultKeys,
      childKeys: _childKeys,
      infantKeys: _infantKeys,
    );

    final step2 = ReviewAndPaymentStep(
      key: const ValueKey('ReviewStep'),
      flight: revalidateData,
      adultCount: widget.args.adultCount,
      childCount: widget.args.childCount,
      infantCount: widget.args.infantCount,
      adultKeys: _adultKeys,
      childKeys: _childKeys,
      infantKeys: _infantKeys,
      onPaymentMethodChanged: (method) {
        _paymentMethod = method;
      },
      onSubmit: _submitBooking,
    );

    return Stack(
      children: [
        Offstage(offstage: _currentStep != 0, child: step0),
        Offstage(offstage: _currentStep != 1, child: step1),
        Offstage(offstage: _currentStep != 2, child: step2),
      ],
    );
  }

  Widget _buildDeepNavyHeader() {
    final stepTitle = _currentStep == 0
        ? 'Flight Details'
        : _currentStep == 1
        ? 'Passenger Details'
        : 'Review & Payment';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: Image.asset(AppImages.bg, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.95, -0.9),
                  radius: 1.15,
                  colors: [
                    AppColors.seed.withValues(alpha: 0.25),
                    AppColors.seed.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Material(
                        color: AppColors.surface.withValues(alpha: 0.14),
                        shape: CircleBorder(
                          side: BorderSide(color: AppColors.surface.withValues(alpha: 0.24), width: 1.0),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            if (_currentStep > 0) {
                              setState(() => _currentStep--);
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          child: SizedBox(
                            width: 36.w,
                            height: 36.w,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.surface,
                              size: 15.sp,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          stepTitle,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            color: AppColors.surface,
                            fontSize: 16.5.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      BlocBuilder<FlightRevalidateBloc, FlightRevalidateState>(
                        builder: (context, state) {
                          if (state is FlightRevalidateFailureState) {
                            return SizedBox(width: 36.w);
                          }
                          return FlightCountdownTimer(
                            onRefresh: () {
                              Navigator.of(context).pop();
                              final bloc = context.read<FlightSearchBloc>();
                              if (bloc.lastSearchEvent != null) {
                                bloc.add(bloc.lastSearchEvent!);
                              }
                            },
                            isDarkTheme: true,
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  _buildStepper(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStepItem(0, Icons.flight_takeoff_rounded, 'FLIGHT'),
          _buildDashedLine(0),
          _buildStepItem(1, Icons.person_outline_rounded, 'PASSENGER'),
          _buildDashedLine(1),
          _buildStepItem(2, Icons.payment_rounded, 'PAYMENT'),
        ],
      ),
    );
  }

  Widget _buildFlightUnavailableView() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(color: Colors.amber.shade50, shape: BoxShape.circle),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 76.w,
                    height: 76.w,
                    decoration: BoxDecoration(color: Colors.amber.shade100.withValues(alpha: 0.6), shape: BoxShape.circle),
                    child: Icon(Icons.flight_rounded, size: 40.sp, color: Colors.amber.shade800),
                  ),
                  Positioned(
                    right: 14.w,
                    bottom: 14.h,
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(color: Colors.red.shade400, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 13.sp, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'This flight is already booked',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.3),
            ),
            SizedBox(height: 10.h),
            Text(
              "Don't worry! There might be other flights available for you",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: Colors.black54, height: 1.5),
            ),
            SizedBox(height: 32.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                label: Text(
                  'Go to Home',
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(int stepIndex, IconData icon, String label) {
    final isActive = _currentStep >= stepIndex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.seed : AppColors.surface.withValues(alpha: 0.14),
            border: Border.all(
              color: isActive ? AppColors.seed : AppColors.surface.withValues(alpha: 0.28),
              width: 1.0,
            ),
          ),
          child: Center(
            child: Icon(
              icon,
              color: isActive ? AppColors.surface : AppColors.surface.withValues(alpha: 0.65),
              size: 17.sp,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 9.sp,
            letterSpacing: 0.6,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AppColors.surface : AppColors.surface.withValues(alpha: 0.60),
          ),
        ),
      ],
    );
  }

  Widget _buildDashedLine(int stepIndex) {
    final isActive = _currentStep > stepIndex;
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(top: 17.w),
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: CustomPaint(
          painter: _DashedLinePainter(
            color: isActive ? AppColors.seed : AppColors.surface.withValues(alpha: 0.28),
            dashWidth: 4,
            dashSpace: 3,
          ),
          child: const SizedBox(height: 1.5),
        ),
      ),
    );
  }

  Widget _buildModernTabs() {
    return ValueListenableBuilder<int>(
      valueListenable: currentTabIndex,
      builder: (context, currentIndex, _) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.borderLight,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          padding: EdgeInsets.all(4.w),
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tabWidth = constraints.maxWidth / 4;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          left: tabWidth * currentIndex,
                          top: 0,
                          bottom: 0,
                          width: tabWidth,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textPrimary.withValues(alpha: 0.06),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                children: [
                  _buildTabItem('Flight', 0, currentIndex),
                  _buildTabItem('Fare Details', 1, currentIndex),
                  _buildTabItem('Baggage', 2, currentIndex),
                  _buildTabItem('Policy', 3, currentIndex),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabItem(String title, int index, int currentIndex) {
    final isSelected = index == currentIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          currentTabIndex.value = index;
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          alignment: Alignment.center,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            style: GoogleFonts.montserrat(
              fontSize: 11.5.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.seed : AppColors.textSecondary,
            ),
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(String fare) {
    final double parsedFare = double.tryParse(fare) ?? 0.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.borderLight, width: 1.0)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h).copyWith(bottom: MediaQuery.of(context).padding.bottom + 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FINAL FARE',
                  style: GoogleFonts.montserrat(
                    fontSize: 9.5.sp,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '৳${amountFormatter(parsedFare.round())}',
                  style: GoogleFonts.montserrat(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
                ),
              onPressed: () {
                if (_currentStep == 0) {
                  setState(() {
                    _currentStep++;
                  });
                } else if (_currentStep == 1) {
                  bool allValid = true;

                  for (final key in _adultKeys) {
                    if (key.currentState?.validate() == false) allValid = false;
                  }
                  for (final key in _childKeys) {
                    if (key.currentState?.validate() == false) allValid = false;
                  }
                  for (final key in _infantKeys) {
                    if (key.currentState?.validate() == false) allValid = false;
                  }

                  if (allValid) {
                    List<CreateTravelerRequestEntities> requests = [];
                    final firstAdultData = _adultKeys.isNotEmpty ? _adultKeys.first.currentState?.getRequestBody() : null;
                    final primaryEmail = firstAdultData?['contact_email'];
                    final primaryPhone = firstAdultData?['contact_number'];

                    DateTime? parseDate(String? dateStr) {
                      if (dateStr == null || dateStr.isEmpty) return null;
                      try {
                        return DateTime.parse(dateStr);
                      } catch (e) {
                        return null;
                      }
                    }

                    void addRequest(GlobalKey<TravelerFormState> key, {String? defaultEmail, String? defaultPhone}) {
                      if (key.currentState?.shouldSaveTraveler == true) {
                        final data = key.currentState?.getRequestBody();
                        if (data != null) {
                          requests.add(
                            CreateTravelerRequestEntities(
                              type: data['type'],
                              reference: data['reference'],
                              midName: NameSanitizer.sanitize(data['first_name']?.toString()),
                              surName: NameSanitizer.sanitize(data['last_name']?.toString()),
                              dateOfBirth: parseDate(data['date_of_birth']),
                              email: data['contact_email'] ?? defaultEmail,
                              phone: data['contact_number'] ?? defaultPhone,
                              passportNumber: data['passport_number'],
                              passportExpireDate: parseDate(data['passport_expiry_date']),
                              country: data['nationality'],
                              gender: data['gender'],
                            ),
                          );
                        }
                      }
                    }

                    for (final key in _adultKeys) {
                      addRequest(key); // Adults use their own info (primaryEmail/Phone is from first adult anyway)
                    }
                    for (final key in _childKeys) {
                      addRequest(key, defaultEmail: primaryEmail, defaultPhone: primaryPhone);
                    }
                    for (final key in _infantKeys) {
                      addRequest(key, defaultEmail: primaryEmail, defaultPhone: primaryPhone);
                    }

                    if (requests.isNotEmpty) {
                      context.read<CreateTravelerBloc>().add(SubmitCreateTravelerEvent(requests: requests));
                    } else {
                      setState(() {
                        _currentStep++;
                      });
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required passenger fields correctly.')));
                  }
                } else if (_currentStep == 2) {
                  _submitBooking();
                }
              },
              child: Text(
                _currentStep == 0
                    ? 'Continue'
                    : _currentStep == 1
                    ? 'Go to Payment'
                    : 'Submit',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }

  void _submitBooking() {
    final revalidateState = context.read<FlightRevalidateBloc>().state;
    if (revalidateState is FlightRevalidateSuccessState && revalidateState.flightRevalidateResponse.data != null) {
      String searchId = widget.args.flight.searchId?.toString().trim() ?? '';
      if (searchId.isEmpty || searchId.toLowerCase() == 'null') {
        searchId = widget.args.flight.apiSearchId?.toString().trim() ?? '';
      }
      if (searchId.isEmpty || searchId.toLowerCase() == 'null') {
        searchId = revalidateState.flightRevalidateResponse.data!.apiSearchId?.toString().trim() ?? '';
      }

      String flightId = revalidateState.flightRevalidateResponse.data!.flightId?.toString() ?? '';
      if (flightId.isEmpty) {
        flightId = widget.args.flight.flightId?.toString() ?? '';
      }
      if (flightId.isEmpty) {
        flightId = widget.args.flight.flights?.firstOrNull?.id?.toString() ?? '';
      }

      List<Map<String, dynamic>> passengerList = [];
      int passengerIndex = 0;
      void addPassenger(GlobalKey<TravelerFormState> key) {
        final data = key.currentState?.getRequestBody();
        if (data != null) {
          data['first_name'] = NameSanitizer.sanitize(data['first_name']?.toString());
          data['last_name'] = NameSanitizer.sanitize(data['last_name']?.toString());
          if (data['issuing_country'] == null) {
            data['issuing_country'] = data['nationality'] ?? 18;
          }
          data['key'] = passengerIndex++;
          passengerList.add(data);
        }
      }

      for (final key in _adultKeys) {
        addPassenger(key);
      }
      for (final key in _childKeys) {
        addPassenger(key);
      }
      for (final key in _infantKeys) {
        addPassenger(key);
      }

      final params = FlightBookingParams(
        flightId: flightId,
        searchId: searchId,
        passengers: jsonEncode(passengerList),
        paymentMethod: _paymentMethod,
      );

      context.read<FlightBookingBloc>().add(SubmitFlightBookingEvent(params: params));
    }
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double dashSpace;

  _DashedLinePainter({required this.color, this.dashWidth = 5.0, this.dashSpace = 3.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    double startX = 0;
    final endX = size.width;

    while (startX < endX) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DynamicScrollPhysics extends ScrollPhysics {
  const DynamicScrollPhysics({super.parent});

  @override
  DynamicScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return DynamicScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) {
    if (position.maxScrollExtent <= 0) {
      return false;
    }
    return super.shouldAcceptUserOffset(position);
  }
}
