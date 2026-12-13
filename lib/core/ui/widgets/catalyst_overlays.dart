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
      CatalystToastTone.info => (const Color(0xFF2563EB), LucideIcons.info),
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
            side: BorderSide(color: c.borderHairline, width: 1),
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

/// Consistent Clean SaaS modal dialog shell (0 elevation, 1px hairline border).
Future<T?> showCatalystDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> actions = const [],
  double maxWidth = 460,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: false,
    builder: (ctx) {
      final c = ctx.colors;
      return Dialog(
        backgroundColor: c.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CatalystRadius.card),
          side: BorderSide(color: c.borderHairline, width: 1),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.all(CatalystSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s16),
                Flexible(child: SingleChildScrollView(child: content)),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: CatalystSpacing.s20),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: CatalystSpacing.s8,
                    runSpacing: CatalystSpacing.s8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Consistent Clean SaaS bottom sheet shell with drag handle and hairline header rule.
Future<T?> showCatalystBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: false,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(CatalystRadius.sheet),
      ),
    ),
    builder: (ctx) {
      final c = ctx.colors;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.borderHairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child:
                          Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: Icon(LucideIcons.x, size: 18, color: c.textMuted),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.borderHairline),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(CatalystSpacing.s20),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
