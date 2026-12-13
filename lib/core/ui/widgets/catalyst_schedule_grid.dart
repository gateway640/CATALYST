import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../catalyst_tokens.dart';
import '../../theme/app_colors.dart';
import '../../widgets/clean_button.dart';
import '../../widgets/clean_card.dart';
import '../../widgets/clean_status_badge.dart';

/// A scheduled class, exam, lab, or campus block item rendered on [CatalystWeeklySchedule].
class CatalystScheduleBlock {
  const CatalystScheduleBlock({
    required this.title,
    required this.subtitle,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.tag,
    required this.gradient,
    this.badgeCount,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final int dayOfWeek; // 1 = Monday .. 7 = Sunday
  final String startTime;
  final String endTime;
  final String tag;
  final List<Color> gradient;
  final String? badgeCount;
  final VoidCallback? onTap;
}

/// Clean FinScope/shadcn Weekly / Day / Agenda schedule panel with pure white event tiles.
class CatalystWeeklySchedule extends StatefulWidget {
  const CatalystWeeklySchedule({
    required this.title,
    required this.blocks,
    this.emptyTitle = 'No scheduled sessions yet',
    this.emptyMessage =
        'Scheduled periods and academic events will appear here automatically.',
    this.emptyActionLabel,
    this.onEmptyAction,
    super.key,
  });

  final String title;
  final List<CatalystScheduleBlock> blocks;
  final String emptyTitle;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  State<CatalystWeeklySchedule> createState() => _CatalystWeeklyScheduleState();
}

class _CatalystWeeklyScheduleState extends State<CatalystWeeklySchedule> {
  // 0 = Day, 1 = Week, 2 = Agenda
  int _viewMode = 1;
  int _selectedDay = DateTime.now().weekday.clamp(1, 6);

  static const _dayLabels = [
    (1, 'Mon'),
    (2, 'Tue'),
    (3, 'Wed'),
    (4, 'Thu'),
    (5, 'Fri'),
    (6, 'Sat'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final today = DateTime.now().weekday;

    return CleanCard(
      padding: const EdgeInsets.all(20),
      title: widget.title,
      subtitle: '${widget.blocks.length} scheduled periods across active week',
      trailing: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: c.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PillButton(
              label: 'Day',
              selected: _viewMode == 0,
              onTap: () => setState(() => _viewMode = 0),
            ),
            _PillButton(
              label: 'Week',
              selected: _viewMode == 1,
              onTap: () => setState(() => _viewMode = 1),
            ),
            _PillButton(
              label: 'Agenda',
              selected: _viewMode == 2,
              onTap: () => setState(() => _viewMode = 2),
            ),
          ],
        ),
      ),
      child: widget.blocks.isEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.borderLight),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.surfaceWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.borderLight),
                    ),
                    child: Icon(
                      Iconsax.calendar_tick_copy,
                      size: 18,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.emptyTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.emptyMessage,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  if (widget.emptyActionLabel != null &&
                      widget.onEmptyAction != null) ...[
                    const SizedBox(height: 14),
                    CleanButton(
                      label: widget.emptyActionLabel!,
                      size: CleanButtonSize.compact,
                      icon: Iconsax.arrow_right_3_copy,
                      onPressed: widget.onEmptyAction,
                    ),
                  ],
                ],
              ),
            )
          : _viewMode == 1
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    final columnWidth = constraints.maxWidth > 760
                        ? (constraints.maxWidth - 40) / 6
                        : 156.0;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (day, label) in _dayLabels)
                            Container(
                              width: columnWidth,
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: c.canvasBackground,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: day == today
                                      ? c.textPrimary.withValues(alpha: 0.25)
                                      : c.borderLight,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          label.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.8,
                                            color: day == today
                                                ? c.textPrimary
                                                : c.textMuted,
                                          ),
                                        ),
                                        if (day == today)
                                          const CleanStatusBadge(
                                            label: 'Today',
                                            tone: CleanStatusTone.blue,
                                          ),
                                      ],
                                    ),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final dayItems = widget.blocks
                                          .where((b) => b.dayOfWeek == day)
                                          .toList();
                                      if (dayItems.isEmpty) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 16),
                                          child: Text(
                                            'Free',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.textMuted,
                                            ),
                                          ),
                                        );
                                      }
                                      return Column(
                                        children: [
                                          for (final b in dayItems)
                                            _ScheduleEventCard(block: b),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                )
              : _viewMode == 0
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final (day, label) in _dayLabels)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                        day == today ? '$label (Today)' : label),
                                    selected: _selectedDay == day,
                                    onSelected: (_) =>
                                        setState(() => _selectedDay = day),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final dayItems = widget.blocks
                                .where((b) => b.dayOfWeek == _selectedDay)
                                .toList();
                            if (dayItems.isEmpty) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  'No sessions scheduled for the selected day.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              );
                            }
                            return Column(
                              children: [
                                for (var i = 0; i < dayItems.length; i++) ...[
                                  if (i > 0)
                                    Divider(height: 1, color: c.borderSubtle),
                                  _AgendaRowCard(block: dayItems[i]),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        for (var i = 0;
                            i < widget.blocks.take(10).length;
                            i++) ...[
                          if (i > 0) Divider(height: 1, color: c.borderSubtle),
                          _AgendaRowCard(block: widget.blocks[i]),
                        ],
                      ],
                    ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: CatalystMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.surfaceWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: selected ? Border.all(color: c.borderLight) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? c.textPrimary : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ScheduleEventCard extends StatelessWidget {
  const _ScheduleEventCard({required this.block});

  final CatalystScheduleBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final accent =
        block.gradient.isNotEmpty ? block.gradient.first : c.accentBlue;

    return GestureDetector(
      onTap: block.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: c.surfaceWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.borderLight),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(7),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              block.startTime,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                          if (block.badgeCount != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: c.surfaceMuted,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                block.badgeCount!,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        block.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        block.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgendaRowCard extends StatelessWidget {
  const _AgendaRowCard({required this.block});

  final CatalystScheduleBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return ListTile(
      onTap: block.onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.borderLight),
        ),
        child: Text(
          block.tag,
          style: TextStyle(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ),
      title: Text(
        block.title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
      ),
      subtitle: Text(
        '${block.startTime} - ${block.endTime}  •  ${block.subtitle}',
        style: TextStyle(
          fontSize: 12.5,
          color: c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      trailing: block.onTap != null
          ? Icon(Iconsax.arrow_right_3_copy, size: 16, color: c.textMuted)
          : null,
    );
  }
}
