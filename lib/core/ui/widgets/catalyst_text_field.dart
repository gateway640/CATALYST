import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';

/// Standard Clean SaaS labeled form field with top-aligned label and crisp 1px border.
class CatalystTextField extends StatelessWidget {
  const CatalystTextField({
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.minHeight = 40,
    this.autofillHints,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final int maxLines;
  final int? minLines;
  final double minHeight;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          enabled: enabled,
          maxLines: maxLines,
          minLines: minLines,
          autofillHints: autofillHints,
          style: TextStyle(
            fontSize: 14,
            color: c.textPrimary,
            fontWeight: FontWeight.w400,
          ),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 16, color: c.textMuted)
                : null,
            suffixIcon: suffixIcon,
            constraints: maxLines == 1 && minLines == null
                ? BoxConstraints(minHeight: minHeight)
                : null,
          ),
        ),
      ],
    );
  }
}

/// FinScope-styled 38px compact search bar (#F8FAFC fill, 1px #E2E8F0 border).
class CatalystSearchInput extends StatelessWidget {
  const CatalystSearchInput({
    required this.controller,
    this.hint = 'Search...',
    this.onChanged,
    this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return SizedBox(
          height: 38,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyle(fontSize: 13.5, color: c.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: c.surfaceCanvas,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              prefixIcon: Icon(LucideIcons.search, size: 15, color: c.textMuted),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 34, minHeight: 34),
              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: Icon(LucideIcons.x, size: 15, color: c.textMuted),
                      onPressed: () {
                        controller.clear();
                        onClear?.call();
                        onChanged?.call('');
                      },
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
