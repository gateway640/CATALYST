import 'package:flutter/material.dart';

/// Stacks [children] into a crisp single-column layout when available width
/// is below [breakpoint] (phone / narrow panel) and renders an evenly spaced
/// horizontal [Row] on tablet, desktop, and web viewports.
class CleanResponsiveRow extends StatelessWidget {
  const CleanResponsiveRow({
    required this.children,
    this.breakpoint = 540,
    this.spacing = 12,
    this.runSpacing = 10,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.flexes,
    super.key,
  });

  final List<Widget> children;
  final double breakpoint;
  final double spacing;
  final double runSpacing;
  final CrossAxisAlignment crossAxisAlignment;
  final List<int>? flexes;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, box) {
        if (box.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: runSpacing),
                children[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              Expanded(
                flex: (flexes != null && i < flexes!.length) ? flexes![i] : 1,
                child: children[i],
              ),
            ],
          ],
        );
      },
    );
  }
}
