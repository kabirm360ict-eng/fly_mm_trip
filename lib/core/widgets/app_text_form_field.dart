import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextFormField extends StatefulWidget {
  final String? label;
  final dynamic placeholder;
  final dynamic prefixIcon;
  final dynamic suffixIcon;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool enableClearButton;
  final bool readOnly;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final int? maxLength;
  final void Function(String)? onChanged;
  final InputDecoration? decoration;
  final AutovalidateMode? autovalidateMode;

  const AppTextFormField({
    super.key,
    this.label,
    this.placeholder,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.enableClearButton = false,
    this.readOnly = false,
    this.controller,
    this.validator,
    this.maxLength,
    this.onChanged,
    this.decoration,
    this.autovalidateMode,
  });

  @override
  State<AppTextFormField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AppTextFormField> {
  late final ValueNotifier<bool> _isObscureNotifier;
  late final ValueNotifier<bool> _suffixIconNotifier;

  @override
  void initState() {
    super.initState();
    _isObscureNotifier = ValueNotifier<bool>(widget.isPassword);

    final hasInitialText = widget.controller?.text.isNotEmpty ?? false;
    _suffixIconNotifier = ValueNotifier<bool>(hasInitialText);

    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isPassword != widget.isPassword) {
      _isObscureNotifier.value = widget.isPassword;
    }

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
      _onControllerChanged();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _isObscureNotifier.dispose();
    _suffixIconNotifier.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;

    final bool currentHasText = widget.controller?.text.isNotEmpty ?? false;

    if (_suffixIconNotifier.value != currentHasText) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _suffixIconNotifier.value = currentHasText;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null && widget.label!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(left: 2.w, bottom: 4.h),
            child: Text(
              widget.label!,
              style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: cs.onSurface.withValues(alpha: 0.65)),
            ),
          ),
        ValueListenableBuilder<bool>(
          valueListenable: _isObscureNotifier,
          builder: (context, isObscure, _) {
            return TextFormField(
              readOnly: widget.readOnly,
              controller: widget.controller,
              validator: widget.validator,
              keyboardType: widget.keyboardType,
              maxLength: widget.maxLength,
              autovalidateMode: widget.autovalidateMode,
              onChanged: widget.onChanged,
              obscureText: widget.isPassword ? isObscure : false,
              style: TextStyle(fontSize: 13.sp, color: cs.onSurface),
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.4), fontSize: 13.sp),
                prefixIcon: widget.prefixIcon != null
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 11.w),
                        child: widget.prefixIcon,
                      )
                    : null,
                prefixIconConstraints: BoxConstraints(minWidth: 44.w),
                suffixIcon: widget.isPassword
                    ? _PasswordVisibilityIcon(
                        isObscure: isObscure,
                        onToggle: () {
                          _isObscureNotifier.value = !_isObscureNotifier.value;
                        },
                      )
                    : widget.enableClearButton
                    ? _ClearButtonIcon(
                        notifier: _suffixIconNotifier,
                        onClear: () {
                          widget.controller?.clear();
                          widget.onChanged?.call('');
                        },
                      )
                    : widget.suffixIcon,
                suffixIconConstraints: BoxConstraints(minWidth: 44.w),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.25)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: BorderSide(color: cs.primary, width: 1.3),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: BorderSide(color: cs.error.withValues(alpha: 0.7)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11.r),
                  borderSide: BorderSide(color: cs.error, width: 1.3),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PasswordVisibilityIcon extends StatelessWidget {
  final bool isObscure;
  final VoidCallback onToggle;

  const _PasswordVisibilityIcon({required this.isObscure, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onToggle,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 11.w),
        child: Icon(isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18.sp, color: cs.onSurface.withValues(alpha: 0.5)),
      ),
    );
  }
}

class _ClearButtonIcon extends StatelessWidget {
  final ValueNotifier<bool> notifier;
  final VoidCallback onClear;

  const _ClearButtonIcon({required this.notifier, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, hasText, _) {
        if (!hasText) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: onClear,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 11.w),
            child: Icon(Icons.close, size: 18.sp, color: cs.onSurface.withValues(alpha: 0.5)),
          ),
        );
      },
    );
  }
}
