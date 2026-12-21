import 'dart:async';
import 'package:flutter/material.dart';

class BookingCountdownService {
  BookingCountdownService._();
  static final BookingCountdownService instance = BookingCountdownService._();

  final ValueNotifier<int> secondsLeft = ValueNotifier(0);
  final ValueNotifier<bool> isRunning = ValueNotifier(false);
  final ValueNotifier<bool> isExpired = ValueNotifier(false);

  Timer? _timer;
  VoidCallback? _onExpiredCallback;
  VoidCallback? _onRefreshCallback;
  int _configuredMinutes = 20;

  /// Starts the countdown if not already running.
  void start({int minutes = 20, VoidCallback? onExpired, VoidCallback? onRefresh, bool forceReset = false}) {
    _configuredMinutes = minutes;
    if (onExpired != null) _onExpiredCallback = onExpired;
    if (onRefresh != null) _onRefreshCallback = onRefresh;

    // If timer is already active and running, continue counting down from remaining seconds
    if (isRunning.value && !forceReset && _timer != null && _timer!.isActive) {
      return;
    }

    _timer?.cancel();
    isExpired.value = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!forceReset && secondsLeft.value > 0) {
        // Keep existing remaining seconds
      } else {
        secondsLeft.value = minutes * 60;
      }
      isRunning.value = true;

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (secondsLeft.value > 1) {
          secondsLeft.value--;
        } else {
          secondsLeft.value = 0;
          _handleExpiry();
        }
      });
    });
  }

  /// Force reset and restart from specified minutes (or last configured minutes)
  void resetAndRestart({int? minutes, VoidCallback? onRefresh}) {
    stop();
    start(minutes: minutes ?? _configuredMinutes, onExpired: _onExpiredCallback, onRefresh: onRefresh, forceReset: true);
  }

  void _handleExpiry() {
    _timer?.cancel();
    _timer = null;
    isRunning.value = false;
    isExpired.value = true;
    _onExpiredCallback?.call();
  }

  /// Stops the timer and resets values (e.g. when returning to Home Page)
  void stop() {
    _timer?.cancel();
    _timer = null;
    secondsLeft.value = 0;
    isRunning.value = false;
    isExpired.value = false;
  }

  /// Show standard session expired dialog
  Future<void> showSessionExpiredDialog(BuildContext context, {VoidCallback? onRefresh}) async {
    final cs = Theme.of(context).colorScheme;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: cs.error.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.timer_off_outlined, color: cs.error, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('Session Expired', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Your booking session timed out after $_configuredMinutes minutes to ensure fare accuracy. Please refresh to get updated prices & availability.',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                resetAndRestart();
                if (onRefresh != null) {
                  onRefresh();
                } else if (_onRefreshCallback != null) {
                  _onRefreshCallback!();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh Search'),
            ),
          ],
        );
      },
    );
  }

  void dispose() {
    _timer?.cancel();
    secondsLeft.dispose();
    isRunning.dispose();
    isExpired.dispose();
  }
}

class CountdownTimerAction extends StatefulWidget {
  final VoidCallback? onRefresh;
  const CountdownTimerAction({super.key, this.onRefresh});

  @override
  State<CountdownTimerAction> createState() => _CountdownTimerActionState();
}

class _CountdownTimerActionState extends State<CountdownTimerAction> {
  @override
  void initState() {
    super.initState();
    BookingCountdownService.instance.isExpired.addListener(_checkExpiry);
  }

  @override
  void dispose() {
    BookingCountdownService.instance.isExpired.removeListener(_checkExpiry);
    super.dispose();
  }

  void _checkExpiry() {
    final service = BookingCountdownService.instance;
    if (service.isExpired.value && mounted) {
      service.showSessionExpiredDialog(context, onRefresh: widget.onRefresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = BookingCountdownService.instance;

    return ValueListenableBuilder<bool>(
      valueListenable: service.isRunning,
      builder: (context, running, _) {
        if (!running) return const SizedBox.shrink();

        return ValueListenableBuilder<int>(
          valueListenable: service.secondsLeft,
          builder: (context, seconds, index) {
            final minutes = seconds ~/ 60;
            final secs = seconds % 60;
            final label = '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

            final isUrgent = seconds <= 180; // 3 minutes or less
            final cs = Theme.of(context).colorScheme;
            final color = isUrgent ? cs.error : cs.primary;

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, size: 15, color: color),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
