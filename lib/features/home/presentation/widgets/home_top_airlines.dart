import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/airline_logo_widget.dart';
import '../../../flight/domain/entities/airlines_response_entities.dart';
import '../../../flight/presentation/bloc/airlines/airlines_bloc.dart';

class HomeTopAirlinesSection extends StatefulWidget {
  const HomeTopAirlinesSection({super.key});

  @override
  State<HomeTopAirlinesSection> createState() => _HomeTopAirlinesSectionState();
}

class _HomeTopAirlinesSectionState extends State<HomeTopAirlinesSection> {
  final ScrollController _scrollController1 = ScrollController();
  final ScrollController _scrollController2 = ScrollController();
  Timer? _autoScrollTimer;
  Timer? _resumeTimer;
  bool _isUserInteracting = false;
  bool _initialPosition2Set = false;
  String? _selectedAirlineKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _initSecondRowScroll();
          _startAutoScroll();
        }
      });
    });
  }

  void _initSecondRowScroll() {
    if (_scrollController2.hasClients && !_initialPosition2Set) {
      final maxScroll = _scrollController2.position.maxScrollExtent;
      if (maxScroll > 500) {
        _scrollController2.jumpTo(maxScroll / 2);
        _initialPosition2Set = true;
      }
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _resumeTimer?.cancel();
    _scrollController1.dispose();
    _scrollController2.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (_isUserInteracting) return;

      // Row 1: Smooth Leftward scrolling (Left -> Right flow)
      if (_scrollController1.hasClients) {
        final maxScroll1 = _scrollController1.position.maxScrollExtent;
        final currentScroll1 = _scrollController1.offset;

        if (currentScroll1 >= maxScroll1 - 20) {
          _scrollController1.jumpTo(0);
        } else {
          _scrollController1.jumpTo(currentScroll1 + 1.0);
        }
      }

      // Row 2: Smooth Rightward scrolling (Right -> Left flow)
      if (_scrollController2.hasClients) {
        final maxScroll2 = _scrollController2.position.maxScrollExtent;
        final currentScroll2 = _scrollController2.offset;

        if (!_initialPosition2Set && maxScroll2 > 500) {
          _scrollController2.jumpTo(maxScroll2 / 2);
          _initialPosition2Set = true;
        } else if (currentScroll2 <= 20) {
          _scrollController2.jumpTo(maxScroll2 / 2);
        } else {
          _scrollController2.jumpTo(currentScroll2 - 1.0);
        }
      }
    });
  }

  void _onPointerDown() {
    _isUserInteracting = true;
    _resumeTimer?.cancel();
  }

  void _onPointerUp() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        _isUserInteracting = false;
      }
    });
  }

  void _onAirlineTapped(String key) {
    setState(() {
      _selectedAirlineKey = _selectedAirlineKey == key ? null : key;
      _isUserInteracting = true;
    });
    _resumeTimer?.cancel();
    _resumeTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        _isUserInteracting = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AirlinesBloc, AirlinesState>(
      builder: (context, state) {
        if (state is AirlinesInitial) {
          context.read<AirlinesBloc>().add(const GetAirlinesEvent(limit: 50));
          return _buildShimmerLoading();
        }

        if (state is AirlinesLoadingState) {
          return _buildShimmerLoading();
        }

        if (state is AirlinesSuccessState) {
          final airlines = state.airlinesResponseEntities.data ?? [];
          if (airlines.isEmpty) {
            return const SizedBox.shrink();
          }

          // Split airlines between Row 1 and Row 2 for diverse display
          final row1Airlines = <AirlinesResponseDataEntities>[];
          final row2Airlines = <AirlinesResponseDataEntities>[];

          if (airlines.length <= 4) {
            row1Airlines.addAll(airlines);
            row2Airlines.addAll(airlines.reversed);
          } else {
            for (int i = 0; i < airlines.length; i++) {
              if (i % 2 == 0) {
                row1Airlines.add(airlines[i]);
              } else {
                row2Airlines.add(airlines[i]);
              }
            }
          }

          // Trigger initial offset for row 2 if needed
          if (!_initialPosition2Set) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _initSecondRowScroll());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(
                  "Top Airlines",
                  style: TextStyle(color: const Color(0xFF0F172A), fontSize: 18.sp, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                ),
              ),

              SizedBox(height: 14.h),

              // Row 1: Running Left to Right
              Listener(
                onPointerDown: (_) => _onPointerDown(),
                onPointerUp: (_) => _onPointerUp(),
                onPointerCancel: (_) => _onPointerUp(),
                child: SizedBox(
                  height: 46.h,
                  child: ListView.separated(
                    controller: _scrollController1,
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: row1Airlines.length * 20,
                    separatorBuilder: (context, index) => SizedBox(width: 10.w),
                    itemBuilder: (context, index) {
                      final airline = row1Airlines[index % row1Airlines.length];
                      return _buildAirlineCard(context, airline);
                    },
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              // Row 2: Running Right to Left (Opposite Direction)
              Listener(
                onPointerDown: (_) => _onPointerDown(),
                onPointerUp: (_) => _onPointerUp(),
                onPointerCancel: (_) => _onPointerUp(),
                child: SizedBox(
                  height: 46.h,
                  child: ListView.separated(
                    controller: _scrollController2,
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: row2Airlines.length * 20,
                    separatorBuilder: (context, index) => SizedBox(width: 10.w),
                    itemBuilder: (context, index) {
                      final airline = row2Airlines[index % row2Airlines.length];
                      return _buildAirlineCard(context, airline);
                    },
                  ),
                ),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildAirlineCard(BuildContext context, AirlinesResponseDataEntities airline) {
    final String code = (airline.code ?? '').toString().trim().toUpperCase();
    final String name = (airline.name ?? '').toString().trim();
    final String logo = (airline.logo ?? '').toString().trim();
    final String key = airline.id != null ? airline.id.toString() : (code.isNotEmpty ? code : name);
    final bool isSelected = _selectedAirlineKey != null && _selectedAirlineKey == key;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onAirlineTapped(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: isSelected ? AppColors.seed : const Color(0xFFE2E8F0), width: 0.8),
          boxShadow: [
            BoxShadow(
              color: isSelected ? AppColors.seed.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Airline Logo
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6.r)),
                alignment: Alignment.center,
                child: logo.isNotEmpty
                    ? AirlineLogoWidget(logoPath: logo, width: 24.w, height: 24.w, fit: BoxFit.contain)
                    : const Icon(Icons.flight_takeoff_rounded, size: 16, color: Color(0xFF64748B)),
              ),
              SizedBox(width: 8.w),

              // Code Tag (if available)
              if (code.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4.r)),
                  child: Text(
                    code,
                    style: TextStyle(color: const Color(0xFF0F172A), fontSize: 10.sp, fontWeight: FontWeight.w800, letterSpacing: 0.4),
                  ),
                ),
                SizedBox(width: 6.w),
              ],

              // Airline Name
              if (name.isNotEmpty)
                Text(
                  name,
                  style: TextStyle(color: const Color(0xFF1E293B), fontSize: 12.sp, fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 120.w,
                  height: 20.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
              Shimmer.fromColors(
                baseColor: Colors.grey.shade200,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 60.w,
                  height: 16.h,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        // Row 1 Shimmer
        SizedBox(
          height: 46.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            separatorBuilder: (context, index) => SizedBox(width: 10.w),
            itemBuilder: (context, index) => Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Container(
                width: 130.w,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        // Row 2 Shimmer
        SizedBox(
          height: 46.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            separatorBuilder: (context, index) => SizedBox(width: 10.w),
            itemBuilder: (context, index) => Shimmer.fromColors(
              baseColor: Colors.grey.shade200,
              highlightColor: Colors.grey.shade100,
              child: Container(
                width: 130.w,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
