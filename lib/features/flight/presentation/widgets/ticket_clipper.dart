import 'package:flutter/material.dart';

class TicketClipper extends CustomClipper<Path> {
  final double bottomSectionHeight;
  final double notchRadius;
  final double cornerRadius;

  TicketClipper({
    this.bottomSectionHeight = 60.0,
    this.notchRadius = 12.0,
    this.cornerRadius = 16.0,
  });

  @override
  Path getClip(Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(cornerRadius),
    );
    final path = Path()..addRRect(rect);

    final notchY = size.height - bottomSectionHeight;

    final leftNotch = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(0, notchY), radius: notchRadius),
      );

    final rightNotch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width, notchY),
          radius: notchRadius,
        ),
      );

    final combinedPath = Path.combine(
      PathOperation.difference,
      path,
      leftNotch,
    );
    return Path.combine(PathOperation.difference, combinedPath, rightNotch);
  }

  @override
  bool shouldReclip(covariant TicketClipper oldClipper) =>
      oldClipper.bottomSectionHeight != bottomSectionHeight ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.cornerRadius != cornerRadius;
}
