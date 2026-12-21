// import 'package:flutter/material.dart';
// import '../../../../core/constant/app_images.dart';

// class BookingStepIndicator extends StatelessWidget {
//   final int currentStep;
//   const BookingStepIndicator({super.key, required this.currentStep});

//   static const _steps = [
//     (image: AppImages.flight, label: 'FLIGHT'),
//     (image: AppImages.person, label: 'PASSENGER'),
//     (image: AppImages.payment, label: 'PAYMENT'),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       child: Row(
//         children: List.generate(_steps.length * 2 - 1, (i) {
//           if (i.isOdd) {
//             final lineIndex = i ~/ 2;
//             final isLineActive = lineIndex < currentStep;

//             return Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: _DashedLine(
//                   color: isLineActive ? colorScheme.primary : colorScheme.outline.withValues(alpha: 0.4),
//                   dashWidth: 4.0,
//                   dashGap: 3.0,
//                   height: 2.0,
//                 ),
//               ),
//             );
//           }

//           final stepIndex = i ~/ 2;
//           final isActive = stepIndex <= currentStep;
//           return _StepItem(image: _steps[stepIndex].image, label: _steps[stepIndex].label, isActive: isActive, colorScheme: colorScheme);
//         }),
//       ),
//     );
//   }
// }

// class _StepItem extends StatelessWidget {
//   final String image;
//   final String label;
//   final bool isActive;
//   final ColorScheme colorScheme;

//   const _StepItem({required this.image, required this.label, required this.isActive, required this.colorScheme});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           width: 36,
//           height: 36,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: isActive ? colorScheme.primary : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
//             border: Border.all(color: isActive ? colorScheme.primary : colorScheme.outline.withValues(alpha: 0.4), width: 1.5),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(7),
//             child: Image.asset(image, color: isActive ? Colors.white : Colors.grey.shade500, fit: BoxFit.contain),
//           ),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 10,
//             letterSpacing: 0.5,
//             fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
//             color: isActive ? colorScheme.primary : Colors.grey.shade500,
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _DashedLine extends StatelessWidget {
//   final Color color;
//   final double dashWidth;
//   final double dashGap;
//   final double height;

//   const _DashedLine({required this.color, this.dashWidth = 4.0, this.dashGap = 3.0, this.height = 2.0});

//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//       size: Size(double.infinity, height),
//       painter: _DashedLinePainter(color: color, dashWidth: dashWidth, dashGap: dashGap, strokeWidth: height),
//     );
//   }
// }

// class _DashedLinePainter extends CustomPainter {
//   final Color color;
//   final double dashWidth;
//   final double dashGap;
//   final double strokeWidth;

//   _DashedLinePainter({required this.color, required this.dashWidth, required this.dashGap, required this.strokeWidth});

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = strokeWidth
//       ..strokeCap = StrokeCap.round;

//     double startX = 0;
//     while (startX < size.width) {
//       canvas.drawLine(Offset(startX, size.height / 2), Offset(startX + dashWidth, size.height / 2), paint);
//       startX += dashWidth + dashGap;
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
//     return oldDelegate.color != color ||
//         oldDelegate.dashWidth != dashWidth ||
//         oldDelegate.dashGap != dashGap ||
//         oldDelegate.strokeWidth != strokeWidth;
//   }
// }
