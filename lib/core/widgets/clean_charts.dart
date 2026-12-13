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
    final step = _niceChartAxisStep(maxVal);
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
                          '${_fmtChartNum(activeBucket.primaryValue)} ${widget.primaryLabel.toLowerCase()} • '
                          '${_fmtChartNum(activeBucket.secondaryValue)} ${widget.secondaryLabel!.toLowerCase()}'
                      : '${activeBucket.tooltipTitle ?? activeBucket.label}: '
                          '${_fmtChartNum(activeBucket.primaryValue)} ${widget.primaryLabel.toLowerCase()}',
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
                                _fmtChartNum(step * tick),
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
}

double _niceChartAxisStep(double maxVal) {
  if (maxVal <= 4) return 1;
  final raw = (maxVal / 4).ceil();
  if (raw <= 2) return 2;
  if (raw <= 5) return 5;
  if (raw <= 10) return 10;
  if (raw <= 25) return 25;
  if (raw <= 50) return 50;
  return ((raw + 9) ~/ 10) * 10.0;
}

String _fmtChartNum(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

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

/// Shared slice/category data item for dashboard charts.
class CleanChartSlice {
  const CleanChartSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

/// Hollow ring donut chart with center total metric and compact dot legend.
class CleanDonutChart extends StatelessWidget {
  const CleanDonutChart({
    required this.slices,
    required this.centerValue,
    required this.centerLabel,
    this.diameter = 118,
    this.thickness = 16,
    super.key,
  });

  final List<CleanChartSlice> slices;
  final String centerValue;
  final String centerLabel;
  final double diameter;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final total = slices.fold<double>(0, (sum, s) => sum + math.max(0, s.value));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: diameter,
          height: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(diameter),
                painter: _DonutChartPainter(
                  slices: slices,
                  total: total,
                  thickness: thickness,
                  trackColor: c.surfaceMuted,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    centerLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final s in slices)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: s.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${s.label} ${_fmtChartNum(s.value)} (${total > 0 ? ((s.value / total) * 100).round() : 0}%)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: c.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.slices,
    required this.total,
    required this.thickness,
    required this.trackColor,
  });

  final List<CleanChartSlice> slices;
  final double total;
  final double thickness;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - thickness) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      final track = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness;
      canvas.drawArc(rect, 0, math.pi * 2, false, track);
      return;
    }

    final nonZero = slices.where((s) => s.value > 0).toList();
    final gap = nonZero.length > 1 ? 0.045 : 0.0;
    var startAngle = -math.pi / 2;

    for (final s in nonZero) {
      final rawSweep = (s.value / total) * math.pi * 2;
      final drawSweep = math.max(0.02, rawSweep - gap);
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle + gap / 2, drawSweep, false, paint);
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.slices != slices;
}

/// Vertical rounded column chart with numeric labels centered directly above each bar.
class CleanStepBarChart extends StatelessWidget {
  const CleanStepBarChart({
    required this.slices,
    this.height = 176,
    this.barWidth = 22,
    super.key,
  });

  final List<CleanChartSlice> slices;
  final double height;
  final double barWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final maxVal = slices.fold<double>(1, (m, s) => math.max(m, s.value));
    final step = _niceChartAxisStep(maxVal);
    final axisMax = step * 4;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var t = 4; t >= 0; t--)
                    Text(
                      _fmtChartNum(step * t),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: c.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  top: 22,
                  bottom: 24,
                  child: CustomPaint(
                    painter: _GridLinesPainter(lineColor: c.borderSubtle),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final s in slices)
                      Expanded(
                        child: LayoutBuilder(
                          builder: (_, colConstraints) {
                            final usableBarH =
                                math.max(12.0, colConstraints.maxHeight - 48);
                            final ratio =
                                (s.value / axisMax).clamp(0.0, 1.0);
                            final barH = s.value > 0
                                ? math.max(4.0, usableBarH * ratio)
                                : 2.0;

                            return Column(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        height: 16,
                                        child: Center(
                                          child: Text(
                                            _fmtChartNum(s.value),
                                            style: TextStyle(
                                              fontSize: 11,
                                              height: 1.1,
                                              fontWeight: FontWeight.w600,
                                              color: c.textPrimary,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: barWidth,
                                        height: barH,
                                        decoration: BoxDecoration(
                                          color: s.value > 0
                                              ? s.color
                                              : s.color.withValues(alpha: 0.16),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(5),
                                            bottom: Radius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 18,
                                  child: Center(
                                    child: Text(
                                      s.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.1,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 180-degree semi-circular gauge with active/inactive counts and dot legend.
class CleanSemiGaugeChart extends StatelessWidget {
  const CleanSemiGaugeChart({
    required this.primaryLabel,
    required this.primaryCount,
    required this.secondaryLabel,
    required this.secondaryCount,
    this.primaryColor = const Color(0xFF10B981),
    this.secondaryColor = const Color(0xFFEF4444),
    super.key,
  });

  final String primaryLabel;
  final int primaryCount;
  final String secondaryLabel;
  final int secondaryCount;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final total = primaryCount + secondaryCount;
    final ratio = total > 0 ? (primaryCount / total).clamp(0.0, 1.0) : 1.0;
    final pct = total > 0 ? (ratio * 100).round() : 100;
    final secPct = total > 0 ? 100 - pct : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 178,
          height: 98,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CustomPaint(
                size: const Size(178, 98),
                painter: _SemiGaugePainter(
                  ratio: ratio,
                  hasSecondary: secondaryCount > 0,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                  trackColor: c.surfaceMuted,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$pct%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.05,
                        color: c.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      primaryLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _GaugeLegendLine(
          color: primaryColor,
          text: '$primaryLabel $primaryCount ($pct%)',
        ),
        const SizedBox(height: 4),
        _GaugeLegendLine(
          color: secondaryColor,
          text: '$secondaryLabel $secondaryCount ($secPct%)',
        ),
      ],
    );
  }
}

class _GaugeLegendLine extends StatelessWidget {
  const _GaugeLegendLine({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: c.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SemiGaugePainter extends CustomPainter {
  const _SemiGaugePainter({
    required this.ratio,
    required this.hasSecondary,
    required this.primaryColor,
    required this.secondaryColor,
    required this.trackColor,
  });

  final double ratio;
  final bool hasSecondary;
  final Color primaryColor;
  final Color secondaryColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 20.0;
    final radius = math.min(size.width / 2 - stroke / 2 - 4, size.height - stroke / 2 - 4);
    final center = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    final gap = (hasSecondary && ratio > 0 && ratio < 1) ? 0.055 : 0.0;
    final primarySweep = math.max(0.0, ratio * math.pi - gap / 2);
    if (primarySweep > 0) {
      final pPaint = Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, math.pi, primarySweep, false, pPaint);
    }

    if (hasSecondary && ratio < 1) {
      final secStart = math.pi + ratio * math.pi + gap / 2;
      final secSweep = math.max(0.02, (1 - ratio) * math.pi - gap / 2);
      final sPaint = Paint()
        ..color = secondaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, secStart, secSweep, false, sPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SemiGaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio ||
      oldDelegate.hasSecondary != hasSecondary;
}

/// Solid pie chart with crisp white slice borders, percentage labels, and dot legend.
class CleanPieChart extends StatelessWidget {
  const CleanPieChart({
    required this.slices,
    this.diameter = 124,
    super.key,
  });

  final List<CleanChartSlice> slices;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final total = slices.fold<double>(0, (sum, s) => sum + math.max(0, s.value));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(diameter),
          painter: _PieChartPainter(
            slices: slices,
            total: total,
            dividerColor: c.surfaceWhite,
            emptyColor: c.surfaceMuted,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            for (final s in slices)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: s.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${s.label} ${_fmtChartNum(s.value)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: c.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  const _PieChartPainter({
    required this.slices,
    required this.total,
    required this.dividerColor,
    required this.emptyColor,
  });

  final List<CleanChartSlice> slices;
  final double total;
  final Color dividerColor;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      canvas.drawCircle(center, radius, Paint()..color = emptyColor);
      return;
    }

    final nonZero = slices.where((s) => s.value > 0).toList();
    var startAngle = -math.pi / 2;
    final borderPaint = Paint()
      ..color = dividerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (final s in nonZero) {
      final sweep = (s.value / total) * math.pi * 2;
      final fill = Paint()
        ..color = s.color
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, startAngle, sweep, true, fill);
      if (nonZero.length > 1) {
        canvas.drawArc(rect, startAngle, sweep, true, borderPaint);
      }

      final pct = ((s.value / total) * 100).round();
      if (pct >= 8) {
        final mid = startAngle + sweep / 2;
        final labelPos = Offset(
          center.dx + radius * 0.56 * math.cos(mid),
          center.dy + radius * 0.56 * math.sin(mid),
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '$pct%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2),
        );
      }
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.slices != slices;
}

/// Soft gradient area line trend chart for activity & warning time series.
class CleanAreaTrendChart extends StatelessWidget {
  const CleanAreaTrendChart({
    required this.values,
    required this.labels,
    required this.lineColor,
    this.height = 122,
    this.showYAxis = true,
    super.key,
  });

  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final double height;
  final bool showYAxis;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final maxVal = values.fold<double>(1, math.max);
    final step = _niceChartAxisStep(maxVal);
    final axisMax = step * 2;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showYAxis) ...[
                  SizedBox(
                    width: 22,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _fmtChartNum(axisMax),
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          _fmtChartNum(axisMax / 2),
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '0',
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: CustomPaint(
                    painter: _AreaTrendPainter(
                      values: values,
                      axisMax: axisMax,
                      lineColor: lineColor,
                      gridColor: c.borderSubtle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (labels.length >= 2) ...[
            const SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(left: showYAxis ? 30 : 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    labels.first,
                    style: TextStyle(fontSize: 10, color: c.textMuted),
                  ),
                  if (labels.length >= 5)
                    Text(
                      labels[labels.length ~/ 2],
                      style: TextStyle(fontSize: 10, color: c.textMuted),
                    ),
                  Text(
                    labels.last,
                    style: TextStyle(fontSize: 10, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AreaTrendPainter extends CustomPainter {
  const _AreaTrendPainter({
    required this.values,
    required this.axisMax,
    required this.lineColor,
    required this.gridColor,
  });

  final List<double> values;
  final double axisMax;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = (size.height / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gPaint);
    }

    if (values.isEmpty) return;
    final pts = <Offset>[];
    final count = values.length;
    for (var i = 0; i < count; i++) {
      final x = count == 1 ? size.width / 2 : (size.width / (count - 1)) * i;
      final ratio = axisMax > 0 ? (values[i] / axisMax).clamp(0.0, 1.0) : 0.0;
      final y = size.height - (ratio * (size.height - 6)) - 3;
      pts.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.24),
          lineColor.withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(areaPath, areaPaint);

    final stroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, stroke);
  }

  @override
  bool shouldRepaint(covariant _AreaTrendPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.lineColor != lineColor;
}

/// Segmented circular progress gauge matching clean SaaS verification/delivery cards.
class CleanSegmentedRingChart extends StatelessWidget {
  const CleanSegmentedRingChart({
    required this.ratio,
    required this.statusLabel,
    this.activeColor = const Color(0xFFF59E0B),
    this.diameter = 116,
    this.caption,
    super.key,
  });

  final double ratio;
  final String statusLabel;
  final Color activeColor;
  final double diameter;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final clamped = ratio.clamp(0.0, 1.0);
    final pct = (clamped * 100).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: diameter,
          height: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(diameter),
                painter: _SegmentedRingPainter(
                  ratio: clamped,
                  activeColor: activeColor,
                  trackColor: c.borderLight,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: activeColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 10),
          Text(
            caption!,
            style: TextStyle(
              fontSize: 11.5,
              color: c.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentedRingPainter extends CustomPainter {
  const _SegmentedRingPainter({
    required this.ratio,
    required this.activeColor,
    required this.trackColor,
  });

  final double ratio;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 18;
    const stroke = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final filled = (ratio * count).round();
    const stepAngle = (math.pi * 2) / count;
    const sweepAngle = stepAngle * 0.64;

    for (var i = 0; i < count; i++) {
      final start = -math.pi / 2 + i * stepAngle;
      final paint = Paint()
        ..color = i < filled ? activeColor : trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweepAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedRingPainter oldDelegate) =>
      oldDelegate.ratio != ratio || oldDelegate.activeColor != activeColor;
}

/// Horizontal rounded bar ranking list (matching Top Districts / Campuses cards).
class CleanHorizontalRankBars extends StatelessWidget {
  const CleanHorizontalRankBars({
    required this.items,
    this.emptyLabel = 'No records yet',
    super.key,
  });

  final List<CleanChartSlice> items;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            emptyLabel,
            style: TextStyle(fontSize: 12.5, color: c.textMuted),
          ),
        ),
      );
    }

    final maxVal = items.fold<double>(1, (m, i) => math.max(m, i.value));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 84,
                child: Text(
                  items[i].label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, constraints) {
                    final ratio =
                        (items[i].value / maxVal).clamp(0.0, 1.0);
                    final w = items[i].value > 0
                        ? math.max(8.0, constraints.maxWidth * ratio)
                        : 4.0;
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: w,
                        height: 11,
                        decoration: BoxDecoration(
                          color: items[i].value > 0
                              ? items[i].color
                              : c.surfaceMuted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _fmtChartNum(items[i].value),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
