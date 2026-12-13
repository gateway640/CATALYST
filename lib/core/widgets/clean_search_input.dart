import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Rounded 8px clean search input (#F8FAFC fill, 1px #E2E8F0 border, 38px height)
/// with optional keyboard shortcut pill (`⌘ K`) or clear button.
class CleanSearchInput extends StatelessWidget {
  const CleanSearchInput({
    this.controller,
    this.hint = 'Search...',
    this.shortcutLabel,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.height = 36,
    super.key,
  });

  final TextEditingController? controller;
  final String hint;
  final String? shortcutLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;

    Widget buildTrailing(String text) {
      if (text.isNotEmpty && controller != null && !readOnly) {
        return IconButton(
          tooltip: 'Clear search',
          icon: Icon(LucideIcons.x, size: 14, color: c.textMuted),
          onPressed: () {
            controller!.clear();
            onChanged?.call('');
          },
        );
      }
      if (shortcutLabel != null && shortcutLabel!.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: c.surfaceWhite,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: c.borderLight),
            ),
            child: Text(
              shortcutLabel!,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final field = SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: TextStyle(fontSize: 13.5, color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
          filled: true,
          fillColor: c.canvasBackground,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          prefixIcon: Icon(LucideIcons.search, size: 15, color: c.textMuted),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 34, minHeight: 34),
          suffixIcon: controller != null
              ? ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller!,
                  builder: (_, val, _) => buildTrailing(val.text),
                )
              : (shortcutLabel != null ? buildTrailing('') : null),
          suffixIconConstraints:
              const BoxConstraints(minWidth: 28, minHeight: 28),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            borderSide: BorderSide(color: c.borderLight, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            borderSide: BorderSide(color: c.borderStrong, width: 1.5),
          ),
        ),
      ),
    );

    return field;
  }
}
