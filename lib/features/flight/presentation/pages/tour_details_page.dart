import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_urls.dart';
import '../bloc/single_dream_destination/single_dream_destination_bloc.dart';
import '../bloc/single_dream_destination/single_dream_destination_event.dart';
import '../bloc/single_dream_destination/single_dream_destination_state.dart';

class TourDetailsPage extends StatefulWidget {
  final dynamic id;
  const TourDetailsPage({super.key, required this.id});

  @override
  State<TourDetailsPage> createState() => _TourDetailsPageState();
}

class _TourDetailsPageState extends State<TourDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<SingleDreamDestinationBloc>().add(GetSingleDreamDestinationEvent(id: widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SingleDreamDestinationBloc, SingleDreamDestinationState>(
        builder: (context, state) {
          if (state is SingleDreamDestinationLoadingState || state is SingleDreamDestinationInitialState) {
            return const _LoadingView();
          } else if (state is SingleDreamDestinationFailureState) {
            return _ErrorView(
              message: state.message,
              onRetry: () {
                context.read<SingleDreamDestinationBloc>().add(GetSingleDreamDestinationEvent(id: widget.id));
              },
            );
          } else if (state is SingleDreamDestinationSuccessState) {
            final data = state.destination.data;
            if (data == null) {
              return _ErrorView(
                message: "Destination data not found.",
                onRetry: () {
                  context.read<SingleDreamDestinationBloc>().add(GetSingleDreamDestinationEvent(id: widget.id));
                },
              );
            }
            return _TourDetailsContentView(data: data);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.w),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), shape: BoxShape.circle),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20.sp),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(width: double.infinity, height: 300.h, color: Colors.white),
            ),
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(width: 250.w, height: 24.h, color: Colors.white),
                  ),
                  SizedBox(height: 16.h),
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(width: double.infinity, height: 16.h, color: Colors.white),
                  ),
                  SizedBox(height: 8.h),
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(width: double.infinity, height: 16.h, color: Colors.white),
                  ),
                  SizedBox(height: 8.h),
                  Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(width: 200.w, height: 16.h, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 64.w, color: Colors.redAccent),
              SizedBox(height: 16.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: Colors.black54),
              ),
              SizedBox(height: 24.h),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text("Try Again"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.seed,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourDetailsContentView extends StatelessWidget {
  final dynamic data;
  const _TourDetailsContentView({required this.data});

  @override
  Widget build(BuildContext context) {
    final title = data.title?.toString() ?? 'Dream Destination';
    final details = data.details?.toString() ?? '';
    final imageUrl = data.image != null && data.image.toString().isNotEmpty
        ? (data.image.toString().startsWith('http') ? data.image.toString() : "${AppUrls.imageBaseUrl}/${data.image}")
        : "https://picsum.photos/800/600";

    // final price = data.lowestPrice?.toString() ?? 'N/A';
    final origin = data.originAirport?.toString() ?? '---';
    final destination = data.destinationAirport?.toString() ?? '---';
    final departure = data.departureDateFromNow?.toString() ?? 'Not specified';

    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 350.h,
              pinned: true,
              stretch: true,
              backgroundColor: Colors.white,
              leading: Padding(
                padding: EdgeInsets.all(8.w),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), shape: BoxShape.circle),
                    child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20.sp),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                titlePadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                title: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCollapsed = constraints.maxHeight <= kToolbarHeight + MediaQuery.of(context).padding.top + 20;
                    return AnimatedOpacity(
                      opacity: isCollapsed ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        title,
                        style: TextStyle(color: Colors.black87, fontSize: 18.sp, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.grey.shade300),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported, color: Colors.grey),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black.withValues(alpha: 0.3), Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 40.h,
                      left: 24.w,
                      right: 24.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(color: AppColors.seed, borderRadius: BorderRadius.circular(20.r)),
                            child: Text(
                              "DREAM DESTINATION",
                              style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(32.r), topRight: Radius.circular(32.r)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 32.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Flight Details Card
                        Container(
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24.r),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10)),
                            ],
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildAirportCode(origin, "Origin"),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                                      child: Column(
                                        children: [
                                          Icon(Icons.flight_takeoff_rounded, color: AppColors.seed, size: 24.sp),
                                          SizedBox(height: 8.h),
                                          Row(
                                            children: [
                                              Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                                              Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(color: Colors.grey.shade300, shape: BoxShape.circle),
                                              ),
                                              Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _buildAirportCode(destination, "Destination"),
                                ],
                              ),
                              SizedBox(height: 20.h),
                              Divider(color: Colors.grey.shade100, height: 1),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8.w),
                                    decoration: BoxDecoration(color: AppColors.seed.withValues(alpha: 0.1), shape: BoxShape.circle),
                                    child: Icon(Icons.calendar_month_rounded, color: AppColors.seed, size: 18.sp),
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Departure",
                                        style: TextStyle(color: Colors.grey.shade500, fontSize: 11.sp, fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        departure,
                                        style: TextStyle(color: Colors.black87, fontSize: 14.sp, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 32.h),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: AppColors.seed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(Icons.info_outline_rounded, color: AppColors.seed, size: 20.sp),
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              "About Destination",
                              style: TextStyle(color: Colors.black87, fontSize: 18.sp, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        if (details.isNotEmpty)
                          Text(
                            details,
                            style: TextStyle(fontSize: 15.sp, color: Colors.black54, height: 1.7, fontWeight: FontWeight.w400),
                          )
                        else
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.hourglass_empty, color: Colors.grey.shade400),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    "Detailed information is currently being updated.",
                                    style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAirportCode(String code, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          code.toUpperCase(),
          style: TextStyle(color: Colors.black87, fontSize: 22.sp, fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
