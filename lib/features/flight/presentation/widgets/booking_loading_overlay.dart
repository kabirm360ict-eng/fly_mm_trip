import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constant/app_colors.dart';

class BookingLoadingOverlay extends StatefulWidget {
  const BookingLoadingOverlay({super.key});

  @override
  State<BookingLoadingOverlay> createState() => _BookingLoadingOverlayState();
}

class _BookingLoadingOverlayState extends State<BookingLoadingOverlay> {
  final List<String> _loadingMessages = [
    'Securing your seats...',
    'Validating passenger details...',
    'Checking flight availability...',
    'Preparing secure payment gateway...',
    'Please wait, almost there...',
  ];

  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _currentIndex.value = (_currentIndex.value + 1) % _loadingMessages.length;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dark Glassmorphism Blur Effect for the whole screen
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),
          // Central Card Content
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                      boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.15), blurRadius: 30, spreadRadius: 5)],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Lottie Animation inside a subtle decorative circle
                        Container(
                          width: 140.w,
                          height: 140.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.seedLight,
                            boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 2)],
                          ),
                          child: Lottie.asset('assets/lottie/loading.json', width: 120.w, height: 120.w, fit: BoxFit.contain),
                        ),
                        SizedBox(height: 28.h),

                        // Title Text
                        Text(
                          'Processing',
                          style: TextStyle(
                            color: AppColors.seed,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        SizedBox(height: 8.h),

                        // Animated Text Message
                        ValueListenableBuilder<int>(
                          valueListenable: _currentIndex,
                          builder: (context, currentIndex, _) {
                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 600),
                              switchInCurve: Curves.easeOutQuart,
                              switchOutCurve: Curves.easeInQuart,
                              transitionBuilder: (Widget child, Animation<double> animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(begin: const Offset(0.0, 0.4), end: Offset.zero).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: Material(
                                color: Colors.transparent,
                                child: Text(
                                  _loadingMessages[currentIndex],
                                  key: ValueKey<int>(currentIndex),
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                    decoration: TextDecoration.none,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 24.h),
                        // Progress Indicator
                        SizedBox(
                          width: 80.w,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: LinearProgressIndicator(
                              minHeight: 4.h,
                              backgroundColor: AppColors.seedLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.seed),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
