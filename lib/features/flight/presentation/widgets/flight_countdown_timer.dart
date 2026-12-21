import 'package:flutter/material.dart';
import '../../../../core/constant/app_colors.dart';
import '../../../../core/widgets/booking_countdown_service.dart';

class FlightCountdownTimer extends StatefulWidget {
  final VoidCallback onRefresh;
  final int initialSeconds;
  final bool isDarkTheme;
  final bool autoStart;

  const FlightCountdownTimer({
    super.key,
    required this.onRefresh,
    this.initialSeconds = 20 * 60,
    this.isDarkTheme = true,
    this.autoStart = true,
  });

  @override
  State<FlightCountdownTimer> createState() => _FlightCountdownTimerState();
}

class _FlightCountdownTimerState extends State<FlightCountdownTimer> {
  @override
  void initState() {
    super.initState();
    // Start global timer if not already running and autoStart is true
    if (widget.autoStart) {
      BookingCountdownService.instance.start(
        minutes: 20,
        onRefresh: widget.onRefresh,
      );
    }
    BookingCountdownService.instance.isExpired.addListener(_checkExpiry);
  }

  @override
  void dispose() {
    BookingCountdownService.instance.isExpired.removeListener(_checkExpiry);
    super.dispose();
  }

  void _checkExpiry() {
    if (BookingCountdownService.instance.isExpired.value && mounted) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        BookingCountdownService.instance.showSessionExpiredDialog(
          context,
          onRefresh: widget.onRefresh,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: BookingCountdownService.instance.secondsLeft,
      builder: (context, seconds, _) {
        final minutes = (seconds / 60).floor();
        final remainingSeconds = seconds % 60;
        final timeStr =
            '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: widget.isDarkTheme
                ? Colors.white.withValues(alpha: 0.2)
                : AppColors.seed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            timeStr,
            style: TextStyle(
              color: widget.isDarkTheme ? Colors.white : AppColors.seed,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}
