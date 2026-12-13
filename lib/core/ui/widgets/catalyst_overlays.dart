import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';

enum CatalystToastTone { info, success, warning, danger }

abstract final class CatalystToast {
  static void show(
    BuildContext context,
    String message, {
    CatalystToastTone tone = CatalystToastTone.info,
  }) {
    final c = context.colors;
    final (accent, icon) = switch (tone) {
      CatalystToastTone.info => (c.accent, LucideIcons.info),
      CatalystToastTone.success => (c.success, LucideIcons.circleCheck),
      CatalystToastTone.warning => (c.warning, LucideIcons.triangleAlert),
      CatalystToastTone.danger => (c.danger, LucideIcons.circleAlert),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: c.surfaceCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CatalystRadius.control),
            side: BorderSide(color: c.borderHairline),
          ),
          content: Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: CatalystSpacing.s12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(fontSize: 13, color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

/// Consistent modal dialog shell.
Future<T?> showCatalystDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> actions = const [],
  double maxWidth = 520,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: false,
    builder: (ctx) => Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: CatalystSpacing.s16),
              Flexible(child: SingleChildScrollView(child: content)),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: CatalystSpacing.s24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: CatalystSpacing.s8),
                      actions[i],
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Consistent bottom sheet shell for phone filters and secondary forms.
Future<T?> showCatalystBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: false,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CatalystSpacing.s20,
          CatalystSpacing.s16,
          CatalystSpacing.s20,
          CatalystSpacing.s20 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            Flexible(child: SingleChildScrollView(child: child)),
          ],
        ),
      ),
    ),
  );
}
