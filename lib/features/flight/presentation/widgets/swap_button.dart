import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SwapButton extends StatefulWidget {
  final VoidCallback onTap;
  const SwapButton({super.key, required this.onTap});

  @override
  State<SwapButton> createState() => _SwapButtonState();
}

class _SwapButtonState extends State<SwapButton> {
  late final ValueNotifier<double> _turnsNotifier;

  @override
  void initState() {
    super.initState();
    _turnsNotifier = ValueNotifier<double>(0.0);
  }

  @override
  void dispose() {
    _turnsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {
        widget.onTap();
        _turnsNotifier.value += 0.5;
      },
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSecondary,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 6,
              spreadRadius: -1,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 4,
              spreadRadius: -1,
              offset: Offset(0, 2),
            ),
          ],
        ),

        child: ValueListenableBuilder<double>(
          valueListenable: _turnsNotifier,
          builder: (context, turns, _) {
            return AnimatedRotation(
              turns: turns,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Icon(
                Icons.swap_vert_rounded,
                color: cs.primary,
                size: 20.sp,
              ),
            );
          },
        ),
      ),
    );
  }
}
