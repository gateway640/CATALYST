import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_tokens.dart';
import 'catalyst_button.dart';
import 'catalyst_card.dart';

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
    final c = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(CatalystSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: c.surfaceRaised,
                  borderRadius: BorderRadius.circular(CatalystRadius.card),
                  border: Border.all(color: c.borderHairline),
                ),
                child: Icon(icon, size: 22, color: c.textMuted),
              ),
              const SizedBox(height: CatalystSpacing.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: CatalystSpacing.s20),
                CatalystButton(
                  label: actionLabel!,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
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
    final c = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: CatalystCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.circleAlert, size: 28, color: c.danger),
              const SizedBox(height: CatalystSpacing.s12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: CatalystSpacing.s8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: CatalystSpacing.s16),
                CatalystButton(
                  label: retryLabel,
                  variant: CatalystButtonVariant.secondary,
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

/// Quiet non-intrusive offline status strip.
class CatalystOfflineBanner extends StatelessWidget {
  const CatalystOfflineBanner({
    this.message = 'You are offline. Queued changes will sync on reconnect.',
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: CatalystSpacing.s16,
        vertical: CatalystSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: c.warning.withValues(alpha: 0.14),
        border: Border(bottom: BorderSide(color: c.warning.withValues(alpha: 0.35))),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.wifiOff, size: 16, color: c.warning),
          const SizedBox(width: CatalystSpacing.s8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 13, color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Monochromatic static skeleton placeholder (no aggressive looping shimmer).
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
    final c = context.colors;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(radius),
      ),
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
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(CatalystSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
            const SizedBox(height: CatalystSpacing.s12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
