import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';
import '../../widgets/clean_widgets.dart';

/// Consistent empty state for tables, lists, and dashboards.
class CatalystEmptyState extends StatelessWidget {
  const CatalystEmptyState({
    required this.title,
    required this.message,
    this.icon = LucideIcons.inbox,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ShadEmptyState(
      title: title,
      message: message,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Consistent error state with retry callback.
class CatalystErrorState extends StatelessWidget {
  const CatalystErrorState({
    required this.message,
    this.title = 'Unable to load data',
    this.onRetry,
    this.retryLabel = 'Retry',
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: CleanCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.destructiveBg,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: c.destructiveBorder),
                ),
                child: Icon(
                  LucideIcons.circleAlert,
                  size: 20,
                  color: c.destructive,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                CleanButton(
                  label: retryLabel,
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.refreshCw,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet non-intrusive offline status strip using warm amber pastel tint.
class CatalystOfflineBanner extends StatelessWidget {
  const CatalystOfflineBanner({
    this.message = 'You are offline. Queued changes will sync on reconnect.',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: CatalystSpacing.s16,
        vertical: CatalystSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: c.warningBg,
        border: Border(bottom: BorderSide(color: c.warningBorder)),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.wifiOff, size: 15, color: c.warning),
          const SizedBox(width: CatalystSpacing.s8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle pulse skeleton matching card/table row dimensions.
class CatalystSkeletonLoader extends StatelessWidget {
  const CatalystSkeletonLoader({
    this.height = 16,
    this.width = double.infinity,
    this.radius = CatalystRadius.control,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ShadSkeleton(
      height: height,
      width: width,
      borderRadius: radius,
    );
  }
}

/// Consistent centered loading indicator with caption.
class CatalystLoadingState extends StatelessWidget {
  const CatalystLoadingState({
    this.message = 'Loading...',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return ShadLoadingState(message: message);
  }
}
