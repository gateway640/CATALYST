import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'clean_button.dart';
import 'clean_side_panel.dart';

/// Custom FinScope right-side Date & Time selector panel replacing native
/// Material `showDatePicker` and `showTimePicker` popups.
Future<DateTime?> showCleanDateTimePanel({
  required BuildContext context,
  DateTime? initialDateTime,
  String title = 'Select Expected End Time',
  String subtitle = 'Choose maintenance completion date and exact time',
  bool includeTime = true,
  bool allowPastDates = false,
  String? applyLabel,
}) {
  final now = DateTime.now();
  var working = (initialDateTime?.toLocal() ??
      (includeTime ? now.add(const Duration(hours: 1)) : now));
  if (!allowPastDates && working.isBefore(now)) {
    working = includeTime ? now.add(const Duration(hours: 1)) : now;
  }
  var displayedMonth = DateTime(working.year, working.month, 1);

  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  const weekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  return showCleanStatefulSidePanel<DateTime>(
    context: context,
    title: title,
    subtitle: subtitle,
    width: 420,
    builder: (ctx, setPanel) {
        final c = ctx.clean;
        final daysInMonth =
            DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
        final leadingBlanks = displayedMonth.weekday - 1;
        final totalCells = leadingBlanks + daysInMonth;
        final rowCount = (totalCells / 7).ceil();

        final hour24 = working.hour;
        final isPm = hour24 >= 12;
        final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
        final minStr = working.minute.toString().padLeft(2, '0');
        final formattedDate =
            '${working.day.toString().padLeft(2, '0')} ${months[working.month - 1].substring(0, 3)} ${working.year}';
        final formattedTime =
            '${hour12.toString().padLeft(2, '0')}:$minStr ${isPm ? 'PM' : 'AM'}';

        void setHour12(int h12, bool pm) {
          var next24 = h12 % 12;
          if (pm) next24 += 12;
          setPanel(() {
            working = DateTime(
              working.year,
              working.month,
              working.day,
              next24,
              working.minute,
            );
          });
        }

        void applyOffset(Duration d) {
          final target = DateTime.now().add(d);
          setPanel(() {
            working = target;
            displayedMonth = DateTime(target.year, target.month, 1);
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.canvasBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.calendar, size: 15, color: c.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (includeTime) ...[
                    const Spacer(),
                    Icon(LucideIcons.clock, size: 15, color: c.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.accentBlue,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (includeTime) ...[
              const SizedBox(height: 16),
              Text(
                'QUICK DURATION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PresetDurationChip(
                    label: '+30 min',
                    onTap: () => applyOffset(const Duration(minutes: 30)),
                  ),
                  _PresetDurationChip(
                    label: '+1 hour',
                    onTap: () => applyOffset(const Duration(hours: 1)),
                  ),
                  _PresetDurationChip(
                    label: '+2 hours',
                    onTap: () => applyOffset(const Duration(hours: 2)),
                  ),
                  _PresetDurationChip(
                    label: '+6 hours',
                    onTap: () => applyOffset(const Duration(hours: 6)),
                  ),
                  _PresetDurationChip(
                    label: 'Tomorrow 06:00 AM',
                    onTap: () {
                      final tmr = DateTime.now().add(const Duration(days: 1));
                      final next = DateTime(tmr.year, tmr.month, tmr.day, 6, 0);
                      setPanel(() {
                        working = next;
                        displayedMonth = DateTime(next.year, next.month, 1);
                      });
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surfaceWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: c.borderLight),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        '${months[displayedMonth.month - 1]} ${displayedMonth.year}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      _SquareStepButton(
                        icon: LucideIcons.chevronLeft,
                        onTap: () => setPanel(() {
                          displayedMonth = DateTime(
                            displayedMonth.year,
                            displayedMonth.month - 1,
                            1,
                          );
                        }),
                      ),
                      const SizedBox(width: 6),
                      _SquareStepButton(
                        icon: LucideIcons.chevronRight,
                        onTap: () => setPanel(() {
                          displayedMonth = DateTime(
                            displayedMonth.year,
                            displayedMonth.month + 1,
                            1,
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final w in weekdays)
                        Expanded(
                          child: Center(
                            child: Text(
                              w,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var r = 0; r < rowCount; r++)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          for (var col = 0; col < 7; col++)
                            Expanded(
                              child: Builder(
                                builder: (_) {
                                  final idx = r * 7 + col;
                                  final dayNum = idx - leadingBlanks + 1;
                                  if (dayNum < 1 || dayNum > daysInMonth) {
                                    return const SizedBox(height: 32);
                                  }
                                  final date = DateTime(
                                    displayedMonth.year,
                                    displayedMonth.month,
                                    dayNum,
                                  );
                                  final todayStart =
                                      DateTime(now.year, now.month, now.day);
                                  final isPast =
                                      !allowPastDates && date.isBefore(todayStart);
                                  final isSelected =
                                      working.year == date.year &&
                                          working.month == date.month &&
                                          working.day == date.day;
                                  return Material(
                                    color: isSelected
                                        ? c.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusSm),
                                    child: InkWell(
                                      onTap: isPast
                                          ? null
                                          : () => setPanel(() {
                                                working = DateTime(
                                                  date.year,
                                                  date.month,
                                                  date.day,
                                                  working.hour,
                                                  working.minute,
                                                );
                                              }),
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusSm),
                                      child: SizedBox(
                                        height: 32,
                                        child: Center(
                                          child: Text(
                                            '$dayNum',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? c.primaryForeground
                                                  : (isPast
                                                      ? c.borderStrong
                                                      : c.textPrimary),
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (includeTime) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: c.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIME OF DAY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _TimeStepperBox(
                        label: 'Hour',
                        valueText: hour12.toString().padLeft(2, '0'),
                        onDecrement: () {
                          final nextH = hour12 == 1 ? 12 : hour12 - 1;
                          setHour12(nextH, isPm);
                        },
                        onIncrement: () {
                          final nextH = hour12 == 12 ? 1 : hour12 + 1;
                          setHour12(nextH, isPm);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          ':',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      _TimeStepperBox(
                        label: 'Minute',
                        valueText: minStr,
                        onDecrement: () {
                          final nextMin = (working.minute - 5 + 60) % 60;
                          setPanel(() {
                            working = DateTime(
                              working.year,
                              working.month,
                              working.day,
                              working.hour,
                              nextMin,
                            );
                          });
                        },
                        onIncrement: () {
                          final nextMin = (working.minute + 5) % 60;
                          setPanel(() {
                            working = DateTime(
                              working.year,
                              working.month,
                              working.day,
                              working.hour,
                              nextMin,
                            );
                          });
                        },
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Period',
                            style: TextStyle(fontSize: 11, color: c.textMuted),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusSm),
                              border: Border.all(color: c.borderLight),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PeriodPill(
                                  label: 'AM',
                                  selected: !isPm,
                                  onTap: () => setHour12(hour12, false),
                                ),
                                _PeriodPill(
                                  label: 'PM',
                                  selected: isPm,
                                  onTap: () => setHour12(hour12, true),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ],
          ],
        );
    },
    footerBuilder: (panelCtx, setPanel) => Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        CleanButton(
          label: 'Cancel',
          variant: CleanButtonVariant.outline,
          size: CleanButtonSize.compact,
          onPressed: () => Navigator.of(panelCtx).pop(),
        ),
        const SizedBox(width: 8),
        CleanButton(
          label: applyLabel ?? (includeTime ? 'Apply End Time' : 'Apply Date'),
          size: CleanButtonSize.compact,
          onPressed: () => Navigator.of(panelCtx).pop(
            includeTime
                ? working
                : DateTime(working.year, working.month, working.day),
          ),
        ),
      ],
    ),
  );
}

class _PresetDurationChip extends StatelessWidget {
  const _PresetDurationChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: c.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.borderLight),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareStepButton extends StatelessWidget {
  const _SquareStepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Material(
      color: c.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.borderLight),
          ),
          child: Icon(icon, size: 14, color: c.textSecondary),
        ),
      ),
    );
  }
}

class _TimeStepperBox extends StatelessWidget {
  const _TimeStepperBox({
    required this.label,
    required this.valueText,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String valueText;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.textMuted)),
        const SizedBox(height: 4),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: c.canvasBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: c.borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: onDecrement,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(LucideIcons.chevronLeft,
                      size: 13, color: c.textSecondary),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  valueText,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              InkWell(
                onTap: onIncrement,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(LucideIcons.chevronRight,
                      size: 13, color: c.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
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
    return Material(
      color: selected ? c.surfaceWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? c.textPrimary : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
