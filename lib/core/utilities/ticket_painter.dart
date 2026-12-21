import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TicketPainter extends CustomPainter {
  final bool isMultiCity;
  final double? cutoutY;
  final double? cutoutRadius;
  final double? radius;
  final Color backgroundColor;
  final Color? shadowColor;

  TicketPainter({
    this.isMultiCity = false,
    this.cutoutY,
    this.cutoutRadius,
    this.radius,
    this.backgroundColor = Colors.white,
    this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final effectiveCutoutRadius = cutoutRadius ?? 14.w;
    final effectiveCutoutY = isMultiCity ? 0.0 : (cutoutY ?? 85.h);
    final effectiveRadius = radius ?? 24.r;

    final path = Path()
      ..moveTo(0, effectiveRadius)
      ..quadraticBezierTo(0, 0, effectiveRadius, 0)
      ..lineTo(size.width - effectiveRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, effectiveRadius);

    if (!isMultiCity) {
      path
        ..lineTo(size.width, effectiveCutoutY - effectiveCutoutRadius)
        ..arcToPoint(
          Offset(size.width, effectiveCutoutY + effectiveCutoutRadius),
          radius: Radius.circular(effectiveCutoutRadius),
          clockwise: false,
        );
    }

    path
      ..lineTo(size.width, size.height - effectiveRadius)
      ..quadraticBezierTo(size.width, size.height, size.width - effectiveRadius, size.height)
      ..lineTo(effectiveRadius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - effectiveRadius);

    if (!isMultiCity) {
      path
        ..lineTo(0, effectiveCutoutY + effectiveCutoutRadius)
        ..arcToPoint(
          Offset(0, effectiveCutoutY - effectiveCutoutRadius),
          radius: Radius.circular(effectiveCutoutRadius),
          clockwise: false,
        );
    }

    path.close();

    canvas.drawShadow(path, shadowColor ?? Colors.black.withValues(alpha: 0.1), 10, true);

    final paint = Paint()..color = backgroundColor;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant TicketPainter oldDelegate) {
    return oldDelegate.isMultiCity != isMultiCity ||
        oldDelegate.cutoutY != cutoutY ||
        oldDelegate.cutoutRadius != cutoutRadius ||
        oldDelegate.radius != radius ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
