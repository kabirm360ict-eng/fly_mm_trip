import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fly_mm_trip/core/constant/app_colors.dart';

class CopyButton extends StatefulWidget {
  final String textToCopy;
  final String? label;
  final Color? iconColor;
  final Color? copiedColor;

  const CopyButton({super.key, required this.textToCopy, this.label, this.iconColor, this.copiedColor});

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  final ValueNotifier<bool> _copiedNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _copiedNotifier.dispose();
    super.dispose();
  }

  void _handleCopy() {
    Clipboard.setData(ClipboardData(text: widget.textToCopy));
    _copiedNotifier.value = true;
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _copiedNotifier.value = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _copiedNotifier,
      builder: (context, copied, _) {
        return GestureDetector(
          onTap: copied ? null : _handleCopy,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: copied
                ? Row(
                    key: const ValueKey('copied'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: widget.copiedColor ?? AppColors.seed),
                      if (widget.label != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          'Copied',
                          style: TextStyle(fontSize: 12, color: widget.copiedColor ?? AppColors.seed, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  )
                : Row(
                    key: const ValueKey('copy'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.copy, size: 14, color: widget.iconColor ?? (widget.label != null ? AppColors.seed : Colors.grey.shade500)),
                      if (widget.label != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          widget.label!,
                          style: TextStyle(fontSize: 12, color: widget.iconColor ?? AppColors.seed, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }
}
