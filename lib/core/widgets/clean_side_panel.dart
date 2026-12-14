import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Opens a calm right-anchored FinScope slide-over sheet panel.
Future<T?> showCleanSidePanel<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget Function(BuildContext panelContext) builder,
  Widget Function(BuildContext panelContext)? footerBuilder,
  double width = 460,
  bool barrierDismissible = true,
}) {
  return showCleanStatefulSidePanel<T>(
    context: context,
    title: title,
    subtitle: subtitle,
    width: width,
    barrierDismissible: barrierDismissible,
    builder: (ctx, _) => builder(ctx),
    footerBuilder: footerBuilder != null ? (ctx, _) => footerBuilder(ctx) : null,
  );
}

/// Opens a stateful right-anchored FinScope slide-over sheet (on tablet/desktop/web)
/// or a native rounded draggable-feel bottom sheet on `< 600px` mobile devices,
/// where both scrollable body and sticky bottom footer share the same [StateSetter].
Future<T?> showCleanStatefulSidePanel<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget Function(BuildContext panelContext, StateSetter setPanel)
      builder,
  Widget Function(BuildContext panelContext, StateSetter setPanel)?
      footerBuilder,
  double width = 460,
  bool barrierDismissible = true,
}) {
  final isPhone = MediaQuery.sizeOf(context).width < 600;
  if (isPhone) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: barrierDismissible,
      enableDrag: barrierDismissible,
      backgroundColor: context.clean.surfaceWhite,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        final c = sheetCtx.clean;
        final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
        final maxH = MediaQuery.sizeOf(sheetCtx).height * 0.92;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: StatefulBuilder(
              builder: (panelCtx, setPanel) => Column(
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
                    padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.25,
                                  color: c.textPrimary,
                                ),
                              ),
                              if (subtitle != null && subtitle.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: c.surfaceWhite,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          child: InkWell(
                            onTap: () => Navigator.of(panelCtx).pop(),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            child: Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSm),
                                border: Border.all(color: c.borderLight),
                              ),
                              child: Icon(
                                LucideIcons.x,
                                size: 15,
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.borderLight),
                  Flexible(
                    fit: FlexFit.loose,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      child: builder(panelCtx, setPanel),
                    ),
                  ),
                  if (footerBuilder != null) ...[
                    Divider(height: 1, color: c.borderLight),
                    Container(
                      color: c.canvasBackground,
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                      child: SafeArea(
                        top: false,
                        child: footerBuilder(panelCtx, setPanel),
                      ),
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

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Close side panel',
    barrierColor: Colors.black.withValues(alpha: 0.28),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogCtx, _, _) {
      final c = dialogCtx.clean;
      final viewportWidth = MediaQuery.sizeOf(dialogCtx).width;
      final panelWidth = viewportWidth < 600
          ? viewportWidth
          : width.clamp(340.0, viewportWidth * 0.92);

      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: c.surfaceWhite,
          elevation: 0,
          child: Container(
            width: panelWidth,
            height: double.infinity,
            decoration: BoxDecoration(
              color: c.surfaceWhite,
              border: Border(left: BorderSide(color: c.borderLight, width: 1)),
            ),
            child: SafeArea(
              left: false,
              child: StatefulBuilder(
                builder: (panelCtx, setPanel) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.25,
                                    color: c.textPrimary,
                                  ),
                                ),
                                if (subtitle != null &&
                                    subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Tooltip(
                            message: 'Close',
                            child: Material(
                              color: c.surfaceWhite,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusSm),
                              child: InkWell(
                                onTap: () => Navigator.of(panelCtx).pop(),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusSm),
                                    border: Border.all(color: c.borderLight),
                                  ),
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 15,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: c.borderLight),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: builder(panelCtx, setPanel),
                      ),
                    ),
                    if (footerBuilder != null) ...[
                      Divider(height: 1, color: c.borderLight),
                      Container(
                        color: c.canvasBackground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        child: footerBuilder(panelCtx, setPanel),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}
