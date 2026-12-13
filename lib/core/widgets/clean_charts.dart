import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Data bucket rendered by [CleanActivityBarChart].
class CleanChartBucket {
  const CleanChartBucket({
    required this.label,
    required this.primaryValue,
    this.secondaryValue = 0,
    this.tooltipTitle,
  });

  final String label;
  final double primaryValue;
  final double secondaryValue;
  final String? tooltipTitle;
}

/// Interactive FinScope-style paired bar chart with hairline horizontal grid lines,
/// tabular Y-axis labels, subtle hover/tap highlight, and compact legend pills.
class CleanActivityBarChart extends StatefulWidget {
  const CleanActivityBarChart({
    required this.buckets,
    required this.primaryLabel,
    this.secondaryLabel,
    this.primaryColor,
    this.secondaryColor,
    this.height = 220,
    super.key,
  });

  final List<CleanChartBucket> buckets;
  final String primaryLabel;
  final String? secondaryLabel;
  final Color? primaryColor;
  final Color? secondaryColor;
  final double height;

  @override
  State<CleanActivityBarChart> createState() => _CleanActivityBarChartState();
}

class _CleanActivityBarChartState extends State<CleanActivityBarChart> {
  int? _hoveredIndex;
  int? _pinnedIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final pColor = widget.primaryColor ?? c.accentBlue;
    final sColor = widget.secondaryColor ?? c.success;
    final hasSecondary = widget.secondaryLabel != null;

    final maxVal = widget.buckets.fold<double>(1.0, (prev, b) {
      final candidate = math.max(b.primaryValue, b.secondaryValue);
      return candidate > prev ? candidate : prev;
    });
    // Round max nicely upward so Y-axis ticks stay clean integers.
    final step = _niceAxisStep(maxVal);
    final axisMax = step * 4;

    final candidateIdx = _hoveredIndex ?? _pinnedIndex;
    final activeIdx = (candidateIdx != null &&
            candidateIdx >= 0 &&
            candidateIdx < widget.buckets.length)
        ? candidateIdx
        : null;
    final activeBucket = activeIdx != null ? widget.buckets[activeIdx] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _ChartLegendDot(color: pColor, label: widget.primaryLabel),
                if (hasSecondary)
                  _ChartLegendDot(
                    color: sColor,
                    label: widget.secondaryLabel!,
                  ),
              ],
            ),
            if (activeBucket != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: c.borderLight),
                ),
                child: Text(
                  hasSecondary
                      ? '${activeBucket.tooltipTitle ?? activeBucket.label}: '
                          '${_fmtNum(activeBucket.primaryValue)} ${widget.primaryLabel.toLowerCase()} • '
                          '${_fmtNum(activeBucket.secondaryValue)} ${widget.secondaryLabel!.toLowerCase()}'
                      : '${activeBucket.tooltipTitle ?? activeBucket.label}: '
                          '${_fmtNum(activeBucket.primaryValue)} ${widget.primaryLabel.toLowerCase()}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: widget.height,
          child: widget.buckets.isEmpty
              ? Center(
                  child: Text(
                    'No activity recorded yet',
                    style: TextStyle(fontSize: 13, color: c.textMuted),
                  ),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tabular Y-axis labels
                    SizedBox(
                      width: 34,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var tick = 4; tick >= 0; tick--)
                              Text(
                                _fmtNum(step * tick),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Stack(
                        children: [
                          // Horizontal hairline gridlines
                          Positioned.fill(
                            bottom: 24,
                            child: CustomPaint(
                              painter: _GridLinesPainter(lineColor: c.borderSubtle),
                            ),
                          ),
                          // Interactive bar columns + X labels
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < widget.buckets.length; i++)
                                Expanded(
                                  child: MouseRegion(
                                    onEnter: (_) =>
                                        setState(() => _hoveredIndex = i),
                                    onExit: (_) =>
                                        setState(() => _hoveredIndex = null),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => setState(() {
                                        _pinnedIndex =
                                            _pinnedIndex == i ? null : i;
                                      }),
                                      child: _BarColumn(
                                        bucket: widget.buckets[i],
                                        axisMax: axisMax,
                                        primaryColor: pColor,
                                        secondaryColor: sColor,
                                        hasSecondary: hasSecondary,
                                        highlighted: activeIdx == i,
                                        highlightBg:
                                            c.surfaceMuted.withValues(alpha: 0.7),
                                        labelColor: activeIdx == i
                                            ? c.textPrimary
                                            : c.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  double _niceAxisStep(double maxVal) {
    if (maxVal <= 4) return 1;
    final raw = (maxVal / 4).ceil();
    if (raw <= 2) return 2;
    if (raw <= 5) return 5;
    if (raw <= 10) return 10;
    if (raw <= 25) return 25;
    if (raw <= 50) return 50;
    return ((raw + 9) ~/ 10) * 10.0;
  }

  String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
}

class _ChartLegendDot extends StatelessWidget {
  const _ChartLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _GridLinesPainter extends CustomPainter {
  const _GridLinesPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = (size.height / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _GridLinesPainter oldDelegate) =>
      lineColor != oldDelegate.lineColor;
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.bucket,
    required this.axisMax,
    required this.primaryColor,
    required this.secondaryColor,
    required this.hasSecondary,
    required this.highlighted,
    required this.highlightBg,
    required this.labelColor,
  });

  final CleanChartBucket bucket;
  final double axisMax;
  final Color primaryColor;
  final Color secondaryColor;
  final bool hasSecondary;
  final bool highlighted;
  final Color highlightBg;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final pRatio = (bucket.primaryValue / axisMax).clamp(0.0, 1.0);
    final sRatio = (bucket.secondaryValue / axisMax).clamp(0.0, 1.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: highlighted ? highlightBg : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final pH = bucket.primaryValue > 0
                    ? math.max(4.0, h * pRatio)
                    : 2.0;
                final sH = bucket.secondaryValue > 0
                    ? math.max(4.0, h * sRatio)
                    : 2.0;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: hasSecondary ? 10 : 16,
                        height: pH,
                        decoration: BoxDecoration(
                          color: bucket.primaryValue > 0
                              ? primaryColor
                              : primaryColor.withValues(alpha: 0.14),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      if (hasSecondary) ...[
                        const SizedBox(width: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 10,
                          height: sH,
                          decoration: BoxDecoration(
                            color: bucket.secondaryValue > 0
                                ? secondaryColor
                                : secondaryColor.withValues(alpha: 0.16),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 16,
            child: Text(
              bucket.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: highlighted ? FontWeight.w600 : FontWeight.w400,
                color: labelColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Segment descriptor for [CleanBreakdownList].
class CleanBreakdownSegment {
  const CleanBreakdownSegment({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    this.trailingLabel,
  });

  final String label;
  final int count;
  final int total;
  final Color color;
  final String? trailingLabel;
}

/// Clean SaaS horizontal distribution meter with stacked summary strip + tabular breakdown rows.
class CleanBreakdownList extends StatelessWidget {
  const CleanBreakdownList({
    required this.items,
    this.showStackedBar = true,
    super.key,
  });

  final List<CleanBreakdownSegment> items;
  final bool showStackedBar;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final stackedTotal = items.fold<int>(0, (s, item) => s + item.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showStackedBar && stackedTotal > 0) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  for (final item in items)
                    if (item.count > 0)
                      Flexible(
                        flex: item.count,
                        child: Container(color: item.color),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _BreakdownRow(item: items[i], trackColor: c.surfaceMuted),
        ],
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.item,
    required this.trackColor,
  });

  final CleanBreakdownSegment item;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final ratio =
        item.total > 0 ? (item.count / item.total).clamp(0.0, 1.0) : 0.0;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: item.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
            ),
            Text(
              item.trailingLabel ?? '${item.count} ($pct%)',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 5,
            backgroundColor: trackColor,
            valueColor: AlwaysStoppedAnimation<Color>(item.color),
          ),
        ),
      ],
    );
  }
}
