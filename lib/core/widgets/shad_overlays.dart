import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'shad_divider.dart';

Future<T?> showShadDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  String? description,
  List<Widget> actions = const [],
  double maxWidth = 420,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: false,
    builder: (ctx) {
      final c = ctx.shad;
      return Dialog(
        backgroundColor: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          side: BorderSide(color: c.border, width: 1),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(description, style: Theme.of(ctx).textTheme.bodySmall),
                ],
                const SizedBox(height: 16),
                Flexible(child: SingleChildScrollView(child: content)),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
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

Future<T?> showShadBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget body,
  List<Widget> footerActions = const [],
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: false,
    isScrollControlled: true,
    builder: (ctx) {
      final c = ctx.shad;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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
                    color: c.borderStrong,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child:
                          Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                    ),
                    IconButton(
                      icon: Icon(LucideIcons.x, size: 18, color: c.mutedForeground),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              const ShadDivider(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: body,
                ),
              ),
              if (footerActions.isNotEmpty) ...[
                const ShadDivider(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: footerActions,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
