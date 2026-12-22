import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';
import '../../../../core/constant/app_urls.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  static const Duration _splashDuration = Duration(milliseconds: 2600);

  late final AnimationController _entryController;
  late final AnimationController _orbitController;
  late final AnimationController _progressController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _contentFade;

  bool _isNavigated = false;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: _splashDuration,
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
    );

    _logoScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.80, curve: Curves.easeOutCubic),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );

    _navigateToHome();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppImages.splashIcon), context);
    precacheImage(const AssetImage(AppImages.appLogo), context);
    precacheImage(const AssetImage(AppImages.headerBg), context);
    precacheImage(const AssetImage(AppImages.greetingImage), context);
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(_splashDuration + const Duration(milliseconds: 150));
    if (!mounted || _isNavigated) return;
    _isNavigated = true;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
      arguments: {'showGreeting': true},
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    _orbitController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  String _getLoadingStatus(double value) {
    if (value < 0.38) {
      return 'Connecting to global flight routes...';
    } else if (value < 0.78) {
      return 'Curating exclusive travel packages...';
    } else {
      return 'Welcome to Fly MM Trip';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.heroDarkStart,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.heroDarkStart,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.heroDarkStart, AppColors.heroDarkEnd],
              ),
            ),
            child: Stack(
              children: [
                // Subtle world map atmospheric texture
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.11,
                    child: Image.asset(
                      AppImages.bg,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Smooth crimson ambient glow matching AuthHeader
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.9, -0.85),
                        radius: 1.15,
                        colors: [
                          AppColors.seed.withValues(alpha: 0.28),
                          AppColors.seed.withValues(alpha: 0.07),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),

                // Soft bottom vignette for footer legibility
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.heroDarkStart.withValues(alpha: 0.45),
                        ],
                        stops: const [0.6, 1.0],
                      ),
                    ),
                  ),
                ),

                // Main Foreground Content
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                    child: Column(
                      children: [
                        const Spacer(flex: 5),

                        // Logo with dashed orbital circle & rotating crimson dot
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: SizedBox(
                              width: 248.w,
                              height: 248.w,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedBuilder(
                                    animation: _orbitController,
                                    builder: (context, _) {
                                      return CustomPaint(
                                        size: Size(248.w, 248.w),
                                        painter: _SplashOrbitPainter(
                                          progress: _orbitController.value,
                                          accentColor: AppColors.seed,
                                          ringColor: AppColors.surface,
                                        ),
                                      );
                                    },
                                  ),
                                  Container(
                                    width: 142.w,
                                    height: 142.w,
                                    padding: EdgeInsets.all(20.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface.withValues(alpha: 0.98),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.24),
                                          blurRadius: 24,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Image.asset(
                                      AppImages.splashIcon,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) => Image.asset(
                                        AppImages.appLogo,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 18.h),

                        // Brand name, tagline, dot divider, and services row
                        FadeTransition(
                          opacity: _contentFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Fly MM Trip',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Your Gateway to the World',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface.withValues(alpha: 0.88),
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 34.w,
                                    height: 1.h,
                                    color: AppColors.surface.withValues(alpha: 0.25),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                                    child: Container(
                                      width: 5.w,
                                      height: 5.w,
                                      decoration: const BoxDecoration(
                                        color: AppColors.seed,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 34.w,
                                    height: 1.h,
                                    color: AppColors.surface.withValues(alpha: 0.25),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'FLIGHTS  •  HOTELS  •  VISA  •  TOURS  •  UMRAH',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface.withValues(alpha: 0.68),
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(flex: 5),

                        // Dynamic Loading Status, Progress Bar & Version Footer
                        FadeTransition(
                          opacity: _contentFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildLoadingSection(),
                              SizedBox(height: 20.h),
                              Text(
                                'Fly MM Trip  •  v${AppUrls.currentVersion}',
                                style: GoogleFonts.montserrat(
                                  color: AppColors.surface.withValues(alpha: 0.50),
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSection() {
    final double barWidth = 170.w;

    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, _) {
        final double progress = Curves.easeInOutCubic.transform(_progressController.value.clamp(0.0, 1.0));
        final String statusText = _getLoadingStatus(progress);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: Text(
                statusText,
                key: ValueKey(statusText),
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  color: AppColors.surface.withValues(alpha: 0.78),
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              width: barWidth,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: barWidth * progress,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.seed,
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.seed.withValues(alpha: 0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final Color ringColor;

  _SplashOrbitPainter({
    required this.progress,
    required this.accentColor,
    required this.ringColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.48;
    final innerRadius = size.width * 0.37;

    // Subtle inner continuous ring
    final innerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, innerRadius, innerPaint);

    // Outer dashed orbital ring
    final dashPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    const int dashCount = 32;
    const double sweepPerDash = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * sweepPerDash + (progress * 0.5);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        startAngle,
        sweepPerDash * 0.38,
        false,
        dashPaint,
      );
    }

    // Orbiting crimson trail arc
    final headAngle = progress * 2 * math.pi - (math.pi / 2);
    const double trailSweep = 0.65;

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: headAngle - trailSweep,
        endAngle: headAngle,
        colors: [
          Colors.transparent,
          accentColor.withValues(alpha: 0.85),
        ],
        transform: GradientRotation(headAngle - trailSweep),
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      headAngle - trailSweep,
      trailSweep,
      false,
      arcPaint,
    );

    // Glowing head dot
    final dotOffset = Offset(
      center.dx + outerRadius * math.cos(headAngle),
      center.dy + outerRadius * math.sin(headAngle),
    );
    canvas.drawCircle(
      dotOffset,
      6.0,
      Paint()..color = accentColor.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      dotOffset,
      3.0,
      Paint()..color = accentColor,
    );
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
