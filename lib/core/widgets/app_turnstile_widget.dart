import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../env/env.dart';
import '../constant/app_colors.dart';

/// Reusable Cloudflare Turnstile security verification widget.
/// Uses [TurnstileSize.flexible] so Cloudflare's own card fills the parent
/// width cleanly with no awkward inner padding or double borders.
class AppTurnstileWidget extends StatefulWidget {
  final TurnstileController controller;
  final ValueChanged<String> onTokenReceived;
  final VoidCallback onTokenExpired;
  final ValueChanged<String>? onError;

  const AppTurnstileWidget({
    super.key,
    required this.controller,
    required this.onTokenReceived,
    required this.onTokenExpired,
    this.onError,
  });

  @override
  State<AppTurnstileWidget> createState() => _AppTurnstileWidgetState();
}

class _AppTurnstileWidgetState extends State<AppTurnstileWidget> {
  final ValueNotifier<String?> _errorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _errorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          height: 68.h,
          child: CloudflareTurnstile(
            siteKey: Env.turnstileSiteKey,
            baseUrl: Env.turnstileBaseUrl,
            controller: widget.controller,
            options: TurnstileOptions(
              size: TurnstileSize.flexible,
              theme: TurnstileTheme.light,
              retryAutomatically: true,
              refreshExpired: TurnstileRefreshExpired.auto,
            ),
            onTokenReceived: (token) {
              _errorNotifier.value = null;
              widget.onTokenReceived(token);
            },
            onTokenExpired: () {
              widget.onTokenExpired();
            },
            onError: (error) {
              final message = error.message.isNotEmpty
                  ? error.message
                  : 'Security verification failed. Please retry.';
              _errorNotifier.value = message;
              widget.onTokenExpired();
              widget.onError?.call(message);
            },
          ),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _errorNotifier,
          builder: (context, errorMessage, _) {
            if (errorMessage == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, size: 14.sp, color: AppColors.seed),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: GoogleFonts.montserrat(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.seed,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _errorNotifier.value = null;
                      widget.controller.refreshToken();
                    },
                    child: Text(
                      'Retry',
                      style: GoogleFonts.montserrat(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.seed,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
