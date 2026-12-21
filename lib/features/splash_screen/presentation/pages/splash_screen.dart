import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_images.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  static const Duration _splashDuration = Duration(milliseconds: 2800);

  late final AnimationController _entry;
  late final AnimationController _loop;
  late final AnimationController _progress;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _contentFade;

  bool _isNavigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppImages.appLogo), context);
    precacheImage(const AssetImage(AppImages.transparentMap), context);
    precacheImage(const AssetImage(AppImages.greetingImage), context);
  }

  @override
  void initState() {
    super.initState();

    _entry = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

    _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 4000))..repeat();

    _progress = AnimationController(vsync: this, duration: _splashDuration)..forward();

    _logoFade = CurvedAnimation(
      parent: _entry,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
    );

    _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _entry,
        curve: const Interval(0.0, 0.80, curve: Curves.easeOutBack),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _entry,
      curve: const Interval(0.40, 1.0, curve: Curves.easeOut),
    );

    _navigateToHome();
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
    _entry.dispose();
    _loop.dispose();
    _progress.dispose();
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

  Widget _buildModernProgressBar() {
    final double barWidth = 160.w;

    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final double progress = Curves.easeInOutCubic.transform(_progress.value.clamp(0.0, 1.0));
        final String statusText = _getLoadingStatus(progress);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dynamic Status Text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                statusText,
                key: ValueKey(statusText),
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(color: const Color(0xFF64748B), fontSize: 11.5.sp, fontWeight: FontWeight.w500, letterSpacing: 0.2),
              ),
            ),
            SizedBox(height: 12.h),

            // Sleek Progress Capsule
            Container(
              width: barWidth,
              height: 4.h,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10.r)),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: barWidth * progress,
                  height: 4.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), AppColors.seed]),
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [BoxShadow(color: AppColors.seed.withValues(alpha: 0.40), blurRadius: 6, offset: const Offset(0, 1))],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              // Ambient soft radiant blooms in the background
              Positioned(
                top: -size.width * 0.35,
                left: -size.width * 0.30,
                child: _GlowCircle(diameter: size.width * 1.1, color: AppColors.seed.withValues(alpha: 0.08)),
              ),
              Positioned(
                bottom: -size.width * 0.45,
                right: -size.width * 0.35,
                child: _GlowCircle(diameter: size.width * 1.2, color: const Color(0xFFE51B25).withValues(alpha: 0.07)),
              ),

              // Delicate World Map watermark
              Positioned.fill(
                child: Center(
                  child: FadeTransition(
                    opacity: _contentFade,
                    child: Opacity(
                      opacity: 0.07,
                      child: Image.asset(
                        AppImages.transparentMap,
                        width: size.width * 1.1,
                        fit: BoxFit.contain,
                        color: const Color(0xFF475569),
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),

              // Center Hero Area: Animated Orbital Flight Ring + Brand Logo
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 280.w,
                      height: 280.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 1. Animated Orbital Flight Path Painter
                          AnimatedBuilder(
                            animation: _loop,
                            builder: (context, _) {
                              return CustomPaint(
                                size: Size(270.w, 270.w),
                                painter: _OrbitalFlightPathPainter(progress: _loop.value, primaryColor: AppColors.seed),
                              );
                            },
                          ),

                          // 2. Soft Breathing Halo behind the Logo
                          AnimatedBuilder(
                            animation: _loop,
                            builder: (context, _) {
                              final pulse = 0.5 + 0.5 * math.sin(_loop.value * 2 * math.pi);
                              return Container(
                                width: 200.w + (14.w * pulse),
                                height: 200.w + (14.w * pulse),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.seed.withValues(alpha: 0.05 + (0.04 * pulse)),
                                      AppColors.seed.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                          // 3. Crisp, Borderless Hero Logo with gentle floating levitation
                          FadeTransition(
                            opacity: _logoFade,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: AnimatedBuilder(
                                animation: _loop,
                                builder: (context, child) {
                                  final dy = math.sin(_loop.value * 2 * math.pi) * 3.0.h;
                                  return Transform.translate(offset: Offset(0, dy), child: child);
                                },
                                child: Image.asset(AppImages.appLogo, width: 220.w, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 6.h),

                    // Tagline & Travel Module Indicators
                    FadeTransition(
                      opacity: _contentFade,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Your Gateway to the World',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF0F172A),
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                          ),
                          SizedBox(height: 12.h),

                          // Refined Divider with diamond accent
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(width: 36.w, height: 1.h, color: const Color(0xFFCBD5E1)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: Container(
                                  width: 4.w,
                                  height: 4.w,
                                  decoration: const BoxDecoration(color: AppColors.seed, shape: BoxShape.circle),
                                ),
                              ),
                              Container(width: 36.w, height: 1.h, color: const Color(0xFFCBD5E1)),
                            ],
                          ),
                          SizedBox(height: 12.h),

                          // Spaced Luxury Travel Services
                          Text(
                            'FLIGHTS   •   HOTELS   •   VISA   •   TOURS   •   UMRAH',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFF64748B),
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Progress & Status Section
              Positioned(
                left: 0,
                right: 0,
                bottom: size.height * 0.08,
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Center(child: _buildModernProgressBar()),
                ),
              ),

              // Refined Minimalist Footer
              Positioned(
                left: 0,
                right: 0,
                bottom: size.height * 0.03,
                child: FadeTransition(
                  opacity: _contentFade,
                  child: Text(
                    'Fly MM Trip & TOURS  •  v1.0.0',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(color: const Color(0xFF94A3B8), fontSize: 9.sp, fontWeight: FontWeight.w500, letterSpacing: 1.4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter that draws an orbital celestial flight track with a gliding airplane and comet trail
class _OrbitalFlightPathPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;

  _OrbitalFlightPathPainter({required this.progress, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // 1. Draw outer dashed orbit circle
    final orbitPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const int dashCount = 36;
    const double dashAngle = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      if (i % 2 == 0) {
        canvas.drawArc(Rect.fromCircle(center: center, radius: radius), i * dashAngle, dashAngle * 0.55, false, orbitPaint);
      }
    }

    // 2. Draw inner subtle solid concentric orbit ring
    final innerPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius * 0.78, innerPaint);

    // 3. Mini plane & glowing comet head gliding along the orbit
    final angle = progress * 2 * math.pi;
    final planeX = center.dx + radius * math.cos(angle);
    final planeY = center.dy + radius * math.sin(angle);
    final planePos = Offset(planeX, planeY);

    // Trailing comet arc (gradient trailing 45 degrees behind the plane)
    final sweepAngle = 0.8;
    final trailPaint = Paint()
      ..shader = SweepGradient(
        startAngle: angle - sweepAngle,
        endAngle: angle,
        colors: [primaryColor.withValues(alpha: 0.0), primaryColor.withValues(alpha: 0.45)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), angle - sweepAngle, sweepAngle, false, trailPaint);

    // Soft glow behind plane
    final glowPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.40)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(planePos, 5.0, glowPaint);

    // Crisp plane dot
    final dotPaint = Paint()..color = primaryColor;
    canvas.drawCircle(planePos, 3.2, dotPaint);

    // Waypoint dots at compass points (top, bottom, left, right)
    final waypointPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final wpAngle = i * (math.pi / 2);
      final wpX = center.dx + radius * math.cos(wpAngle);
      final wpY = center.dy + radius * math.sin(wpAngle);
      canvas.drawCircle(Offset(wpX, wpY), 2.0, waypointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitalFlightPathPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _GlowCircle extends StatelessWidget {
  final double diameter;
  final Color color;

  const _GlowCircle({required this.diameter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
      ),
    );
  }
}
