import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../catalyst_tokens.dart';
import 'catalyst_card.dart';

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

/// Interactive Jiron-inspired Weekly / Day / Agenda schedule block timeline.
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
    final c = context.colors;
    final today = DateTime.now().weekday;

    return CatalystCard(
      padding: const EdgeInsets.all(CatalystSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ShadcnColors.blue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Iconsax.calendar_2_copy,
                      size: 18,
                      color: ShadcnColors.blue,
                    ),
                  ),
                  const SizedBox(width: CatalystSpacing.s12),
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surfaceCanvas,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.borderHairline),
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
            ],
          ),
          const SizedBox(height: CatalystSpacing.s16),
          if (widget.blocks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: CatalystSpacing.s32,
                horizontal: CatalystSpacing.s20,
              ),
              decoration: BoxDecoration(
                color: c.surfaceCanvas,
                borderRadius: BorderRadius.circular(CatalystRadius.card),
                border: Border.all(color: c.borderHairline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.calendar_tick_copy,
                    size: 32,
                    color: ShadcnColors.blue,
                  ),
                  const SizedBox(height: CatalystSpacing.s12),
                  Text(
                    widget.emptyTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    widget.emptyMessage,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  if (widget.emptyActionLabel != null &&
                      widget.onEmptyAction != null) ...[
                    const SizedBox(height: CatalystSpacing.s12),
                    FilledButton.icon(
                      onPressed: widget.onEmptyAction,
                      icon: const Icon(Iconsax.arrow_right_3_copy, size: 16),
                      label: Text(widget.emptyActionLabel!),
                    ),
                  ],
                ],
              ),
            )
          else if (_viewMode == 1)
            LayoutBuilder(
              builder: (context, constraints) {
                final columnWidth = constraints.maxWidth > 760
                    ? (constraints.maxWidth - 20) / 6
                    : 152.0;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (day, label) in _dayLabels)
                        Container(
                          width: columnWidth,
                          margin: const EdgeInsets.only(right: 4),
                          padding: const EdgeInsets.all(CatalystSpacing.s8),
                          decoration: BoxDecoration(
                            color: day == today
                                ? ShadcnColors.blue.withValues(alpha: 0.05)
                                : c.surfaceCanvas.withValues(alpha: 0.55),
                            borderRadius:
                                BorderRadius.circular(CatalystRadius.card),
                            border: day == today
                                ? Border.all(
                                    color: ShadcnColors.blue
                                        .withValues(alpha: 0.28),
                                  )
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: CatalystSpacing.s8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: day == today
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: day == today
                                            ? ShadcnColors.blue
                                            : c.textSecondary,
                                      ),
                                    ),
                                    if (day == today)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ShadcnColors.blue,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'Today',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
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
                                        vertical: CatalystSpacing.s16,
                                      ),
                                      child: Text(
                                        'No periods',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11,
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
          else if (_viewMode == 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (day, label) in _dayLabels)
                        Padding(
                          padding:
                              const EdgeInsets.only(right: CatalystSpacing.s8),
                          child: ChoiceChip(
                            label: Text(day == today ? '$label (Today)' : label),
                            selected: _selectedDay == day,
                            onSelected: (_) =>
                                setState(() => _selectedDay = day),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: CatalystSpacing.s12),
                Builder(
                  builder: (context) {
                    final dayItems = widget.blocks
                        .where((b) => b.dayOfWeek == _selectedDay)
                        .toList();
                    if (dayItems.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: CatalystSpacing.s16,
                        ),
                        child: Text(
                          'No sessions scheduled for the selected day.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final b in dayItems)
                          _AgendaRowCard(block: b),
                      ],
                    );
                  },
                ),
              ],
            )
          else
            Column(
              children: [
                for (final b in widget.blocks.take(10))
                  _AgendaRowCard(block: b),
              ],
            ),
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
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: CatalystMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? ShadcnColors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? Colors.white : c.textSecondary,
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
    return GestureDetector(
      onTap: block.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: CatalystSpacing.s8),
        padding: const EdgeInsets.all(CatalystSpacing.s12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: block.gradient,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: block.gradient.first.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      block.startTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (block.badgeCount != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      block.badgeCount!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: block.gradient.last,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s8),
            Text(
              block.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.25,
              ),
            ),
            const SizedBox(height: CatalystSpacing.s4),
            Text(
              block.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0.65,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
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
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: CatalystSpacing.s8),
      decoration: BoxDecoration(
        color: c.surfaceCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderHairline),
      ),
      child: ListTile(
        onTap: block.onTap,
        leading: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: block.gradient),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            block.tag,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
        title: Text(
          block.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text('${block.startTime} - ${block.endTime}  |  ${block.subtitle}'),
        trailing: block.onTap != null
            ? const Icon(Iconsax.arrow_right_3_copy, size: 18)
            : null,
      ),
    );
  }
}
