import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/services/pdf_generator_service.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';

class AdminTimetableAttendanceScreen extends ConsumerStatefulWidget {
  const AdminTimetableAttendanceScreen({
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<AdminTimetableAttendanceScreen> createState() =>
      _AdminTimetableAttendanceScreenState();
}

class _AdminTimetableAttendanceScreenState
    extends ConsumerState<AdminTimetableAttendanceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 5, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      _TimetableBuilderTab(),
      _SubstitutionsTab(),
      _PeriodSlotsTab(),
      _AttendanceDefaultersTab(),
      _AttendanceCorrectionsTab(),
    ];
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Timetable Builder'),
            Tab(text: 'Substitutions'),
            Tab(text: 'Period Slots'),
            Tab(text: 'Attendance & Defaulters'),
            Tab(text: 'Corrections Queue'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: pages,
          ),
        ),
      ],
    );
  }
}

Future<bool> _confirmTimetableAction(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String summary,
  required String checkboxText,
  required String buttonLabel,
  bool destructive = false,
}) async {
  var checked = false;
  final ok = await showCleanStatefulSidePanel<bool>(
    context: context,
    title: title,
    subtitle: subtitle,
    width: 420,
    builder: (ctx, _) {
      final c = ctx.clean;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: destructive ? c.destructiveBg : c.canvasBackground,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(
            color: destructive ? c.destructiveBorder : c.borderLight,
          ),
        ),
        child: Text(
          summary,
          style: TextStyle(fontSize: 13, color: c.textPrimary),
        ),
      );
    },
    footerBuilder: (panelCtx, setPanel) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: checked,
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            checkboxText,
            style: TextStyle(
                fontSize: 12.5, color: panelCtx.clean.textPrimary),
          ),
          onChanged: (v) => setPanel(() => checked = v ?? false),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Cancel',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              onPressed: () => Navigator.of(panelCtx).pop(false),
            ),
            const SizedBox(width: 8),
            CleanButton(
              label: buttonLabel,
              variant: destructive
                  ? CleanButtonVariant.destructive
                  : CleanButtonVariant.primary,
              size: CleanButtonSize.compact,
              onPressed:
                  checked ? () => Navigator.of(panelCtx).pop(true) : null,
            ),
          ],
        ),
      ],
    ),
  );
  return ok == true;
}

class _PeriodSlotsTab extends ConsumerStatefulWidget {
  const _PeriodSlotsTab();

  @override
  ConsumerState<_PeriodSlotsTab> createState() => _PeriodSlotsTabState();
}

class _PeriodSlotsTabState extends ConsumerState<_PeriodSlotsTab> {
  List<Map<String, dynamic>> _slots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchTimetableSlots(schoolId);
      if (mounted) setState(() => _slots = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCreateSlotPanel(String schoolId) async {
    final nameCtrl =
        TextEditingController(text: 'Period ${_slots.length + 1}');
    final startCtrl = TextEditingController(text: '09:00');
    final endCtrl = TextEditingController(text: '09:50');
    final orderCtrl = TextEditingController(text: '${_slots.length + 1}');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'New Timetable Slot',
      subtitle: 'Bell timings used across weekly class grids',
      width: 440,
      builder: (ctx, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Slot Label'),
          const SizedBox(height: 12),
          CleanResponsiveRow(
            breakpoint: 460,
            spacing: 10,
            children: [
              CatalystTextField(
                  controller: startCtrl, label: 'Start (HH:MM)'),
              CatalystTextField(
                  controller: endCtrl, label: 'End (HH:MM)'),
            ],
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: orderCtrl,
            label: 'Sort Order',
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm adding timetable bell slot.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Create',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(attendanceRepositoryProvider)
                              .createTimetableSlot(
                                schoolId: schoolId,
                                name: nameCtrl.text,
                                startTime: startCtrl.text.trim(),
                                endTime: endCtrl.text.trim(),
                                slotOrder: int.tryParse(orderCtrl.text) ?? 1,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
    orderCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Daily Bell / Period Slots',
            subtitle: 'Ordered instructional periods across school working hours',
            trailing: CleanButton(
              label: 'Add Period Slot',
              icon: LucideIcons.plus,
              size: CleanButtonSize.compact,
              onPressed: () => _openCreateSlotPanel(schoolId),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _slots,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No slots configured',
                    emptyMessage:
                        'Define period timings before building the weekly grid.',
                    columns: [
                      CatalystColumn(
                        label: 'Order',
                        cellBuilder: (_, s) => Text(
                          '#${s['slot_order']}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Period Name',
                        cellBuilder: (_, s) => Text(
                          s['name'].toString(),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Timing',
                        numeric: true,
                        cellBuilder: (_, s) => CleanStatusBadge(
                          label: '${s['start_time']} - ${s['end_time']}',
                          tone: CleanStatusTone.neutral,
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, s) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${s['slot_order']} - ${s['name']}',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary),
                        ),
                        CleanStatusBadge(
                          label: '${s['start_time']} - ${s['end_time']}',
                          tone: CleanStatusTone.neutral,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TimetableBuilderTab extends ConsumerStatefulWidget {
  const _TimetableBuilderTab();

  @override
  ConsumerState<_TimetableBuilderTab> createState() =>
      _TimetableBuilderTabState();
}

class _TimetableBuilderTabState extends ConsumerState<_TimetableBuilderTab> {
  static const _days = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
  };

  List<Map<String, dynamic>> _entries = [];
  List<Map<String, dynamic>> _slots = [];
  String? _filterSectionId;
  bool _gridMode = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final slots = await repo.fetchTimetableSlots(schoolId);
      final entries = await repo.fetchTimetables(schoolId);
      if (mounted) {
        setState(() {
          _slots = slots;
          _entries = entries;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addEntry(String schoolId) async {
    final terms = ref.read(termsProvider).value ?? [];
    final sections = ref.read(sectionsProvider).value ?? [];
    final subjects = ref.read(subjectsProvider).value ?? [];
    final faculty = ref.read(facultyListProvider).value ?? [];
    final rooms = ref.read(roomsProvider).value ?? [];

    if (terms.isEmpty ||
        sections.isEmpty ||
        subjects.isEmpty ||
        faculty.isEmpty ||
        _slots.isEmpty) {
      CatalystToast.show(
        context,
        'Need Term, Section, Subject, Faculty, and Period Slot first.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    var termId = terms.first.id;
    var secId = _filterSectionId ?? sections.first.id;
    var subId = subjects.first.id;
    var facId = faculty.first.id;
    var slotId = _slots.first['id'].toString();
    String? roomId = rooms.isNotEmpty ? rooms.first['id'].toString() : null;
    var day = 1;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Schedule Timetable Slot',
      subtitle: 'Clash detection active for faculty, room, and section',
      width: 460,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<int>(
            label: 'Day of Week',
            height: 40,
            expandTrigger: true,
            value: day,
            options: [
              for (final e in _days.entries)
                CleanDropdownOption(value: e.key, label: e.value),
            ],
            onChanged: (v) => setPanel(() => day = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Period Slot',
            height: 40,
            expandTrigger: true,
            value: slotId,
            options: [
              for (final s in _slots)
                CleanDropdownOption(
                  value: s['id'].toString(),
                  label: '${s['name']} (${s['start_time']})',
                ),
            ],
            onChanged: (v) => setPanel(() => slotId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Section',
            height: 40,
            expandTrigger: true,
            value: secId,
            options: [
              for (final s in sections)
                CleanDropdownOption(value: s.id, label: 'Section ${s.name}'),
            ],
            onChanged: (v) => setPanel(() => secId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Subject',
            height: 40,
            expandTrigger: true,
            value: subId,
            options: [
              for (final s in subjects)
                CleanDropdownOption(
                    value: s.id, label: '${s.code} - ${s.name}'),
            ],
            onChanged: (v) => setPanel(() => subId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Faculty',
            height: 40,
            expandTrigger: true,
            value: facId,
            options: [
              for (final f in faculty)
                CleanDropdownOption(
                  value: f.id,
                  label: '${f.profiles?['full_name'] ?? f.employeeId}',
                ),
            ],
            onChanged: (v) => setPanel(() => facId = v),
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Term',
            height: 40,
            expandTrigger: true,
            value: termId,
            options: [
              for (final t in terms)
                CleanDropdownOption(value: t.id, label: t.name),
            ],
            onChanged: (v) => setPanel(() => termId = v),
          ),
          if (rooms.isNotEmpty) ...[
            const SizedBox(height: 12),
            CleanDropdown<String?>(
              label: 'Room',
              height: 40,
              expandTrigger: true,
              value: roomId,
              options: [
                for (final r in rooms)
                  CleanDropdownOption<String?>(
                    value: r['id'].toString(),
                    label: r['name'].toString(),
                  ),
              ],
              onChanged: (v) => setPanel(() => roomId = v),
            ),
          ],
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm scheduling this slot to the weekly timetable.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Schedule',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(attendanceRepositoryProvider)
                              .createTimetableEntry(
                                schoolId: schoolId,
                                termId: termId,
                                sectionId: secId,
                                subjectId: subId,
                                facultyId: facId,
                                roomId: roomId,
                                slotId: slotId,
                                dayOfWeek: day,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, '$e',
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(BuildContext context, List<Map<String, dynamic>> rows) {
    final c = context.clean;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        border: TableBorder.all(color: c.borderLight),
        headingRowColor: WidgetStatePropertyAll(c.canvasBackground),
        columns: [
          DataColumn(
            label: Text(
              'PERIOD',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.textMuted,
              ),
            ),
          ),
          for (final d in _days.values)
            DataColumn(
              label: Text(
                d.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.textMuted,
                ),
              ),
            ),
        ],
        rows: _slots.map((slot) {
          final slotId = slot['id'].toString();
          return DataRow(
            cells: [
              DataCell(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot['name'].toString(),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary),
                    ),
                    Text(
                      slot['start_time'].toString(),
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              for (final dayNum in _days.keys)
                DataCell(
                  Builder(builder: (_) {
                    final cellRows = rows
                        .where((r) =>
                            r['slot_id'] == slotId &&
                            r['day_of_week'] == dayNum)
                        .toList();
                    if (cellRows.isEmpty) {
                      return Text('—', style: TextStyle(color: c.textMuted));
                    }
                    final first = cellRows.first;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${first['subjects']?['code'] ?? ''} (Sec ${first['sections']?['name'] ?? ''})',
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary),
                        ),
                        Text(
                          '${first['faculty']?['profiles']?['full_name'] ?? ''}',
                          style: TextStyle(
                              fontSize: 11, color: c.textSecondary),
                        ),
                      ],
                    );
                  }),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final schoolName =
        ref.watch(schoolProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final sections = ref.watch(sectionsProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    final visible = _filterSectionId == null
        ? _entries
        : _entries.where((e) => e['section_id'] == _filterSectionId).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (_, constraints) {
                    final compact = constraints.maxWidth < 720;
                    final filter = SizedBox(
                      width: compact ? double.infinity : 230,
                      child: CleanDropdown<String?>(
                        height: 36,
                        expandTrigger: true,
                        value: _filterSectionId,
                        options: [
                          const CleanDropdownOption<String?>(
                              value: null, label: 'All Sections'),
                          for (final s in sections)
                            CleanDropdownOption<String?>(
                                value: s.id, label: 'Section ${s.name}'),
                        ],
                        onChanged: (v) => setState(() => _filterSectionId = v),
                      ),
                    );
                    final actions = Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        CleanButton(
                          label: _gridMode ? 'List View' : 'Grid View',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          icon: _gridMode ? LucideIcons.list : LucideIcons.grid2x2,
                          onPressed: () => setState(() => _gridMode = !_gridMode),
                        ),
                        CleanButton(
                          label: 'Export PDF',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          icon: LucideIcons.printer,
                          onPressed: visible.isEmpty
                              ? null
                              : () async {
                                  final bytes =
                                      await CatalystPdfService.buildTimetablePdf(
                                    collegeName: schoolName,
                                    title: 'Weekly Class Timetable',
                                    entries: visible,
                                  );
                                  await CatalystPdfService.shareOrPrintPdf(
                                    bytes: bytes,
                                    filename: 'Catalyst_Timetable.pdf',
                                  );
                                },
                        ),
                        CleanButton(
                          label: 'Schedule Period',
                          size: CleanButtonSize.compact,
                          icon: LucideIcons.plus,
                          onPressed: () => _addEntry(schoolId),
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          filter,
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: actions,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        filter,
                        const Spacer(),
                        actions,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: ShadSkeleton(height: 220),
                  )
                else if (visible.isEmpty)
                  const CatalystEmptyState(
                    icon: LucideIcons.calendarDays,
                    title: 'No timetable entries',
                    message:
                        'Schedule periods above. Postgres enforces clash rules.',
                  )
                else if (_gridMode && _slots.isNotEmpty)
                  _buildGridView(context, visible)
                else
                  CatalystDataTable<Map<String, dynamic>>(
                    items: visible,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No entries',
                    emptyMessage: 'Schedule a class slot.',
                    columns: [
                      CatalystColumn(
                        label: 'Day & Slot',
                        cellBuilder: (_, row) {
                          final dLabel = _days[row['day_of_week']] ??
                              'Day ${row['day_of_week']}';
                          final slot =
                              row['timetable_slots'] as Map<String, dynamic>?;
                          return Text(
                            '$dLabel • ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Subject & Sec',
                        cellBuilder: (_, row) {
                          final sub = row['subjects'] as Map<String, dynamic>?;
                          final sec = row['sections'] as Map<String, dynamic>?;
                          return Text(
                            '${sub?['code'] ?? ''} ${sub?['name'] ?? ''} • Sec ${sec?['name'] ?? ''}',
                            style: TextStyle(
                                fontSize: 13, color: c.textSecondary),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Faculty & Room',
                        cellBuilder: (_, row) {
                          final fac =
                              row['faculty']?['profiles']?['full_name'] ?? '-';
                          final room = row['rooms']?['name'] ?? '-';
                          return Text(
                            '$fac • Rm $room',
                            style: TextStyle(
                                fontSize: 12.5, color: c.textSecondary),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, row) => IconButton(
                          tooltip: 'Remove slot',
                          icon: Icon(LucideIcons.trash2,
                              size: 15, color: c.destructive),
                          onPressed: () async {
                            final ok = await _confirmTimetableAction(
                              context,
                              title: 'Remove Timetable Slot',
                              subtitle:
                                  '${row['subjects']?['code'] ?? ''} • Sec ${row['sections']?['name'] ?? ''}',
                              summary:
                                  'Remove this scheduled period from the active timetable?',
                              checkboxText: 'Confirm removing slot.',
                              buttonLabel: 'Remove',
                              destructive: true,
                            );
                            if (!ok) return;
                            await ref
                                .read(attendanceRepositoryProvider)
                                .deleteTimetableEntry(row['id'].toString());
                            _load();
                          },
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, row) {
                      final dLabel = _days[row['day_of_week']] ??
                          'Day ${row['day_of_week']}';
                      final slot =
                          row['timetable_slots'] as Map<String, dynamic>?;
                      final sub = row['subjects'] as Map<String, dynamic>?;
                      final sec = row['sections'] as Map<String, dynamic>?;
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$dLabel | ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''})',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary),
                                ),
                                Text(
                                  '${sub?['code'] ?? ''} • Sec ${sec?['name'] ?? ''}',
                                  style: TextStyle(
                                      fontSize: 12.5, color: c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(LucideIcons.trash2,
                                size: 15, color: c.destructive),
                            onPressed: () async {
                              final ok = await _confirmTimetableAction(
                                context,
                                title: 'Remove Slot',
                                subtitle: '${sub?['code'] ?? ''}',
                                summary: 'Remove scheduled timetable period?',
                                checkboxText: 'Confirm remove.',
                                buttonLabel: 'Remove',
                                destructive: true,
                              );
                              if (!ok) return;
                              await ref
                                  .read(attendanceRepositoryProvider)
                                  .deleteTimetableEntry(row['id'].toString());
                              _load();
                            },
                          ),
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
  }
}

class _SubstitutionsTab extends ConsumerStatefulWidget {
  const _SubstitutionsTab();

  @override
  ConsumerState<_SubstitutionsTab> createState() => _SubstitutionsTabState();
}

class _SubstitutionsTabState extends ConsumerState<_SubstitutionsTab> {
  List<Map<String, dynamic>> _subs = [];
  List<Map<String, dynamic>> _slots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final s = await repo.fetchTimetableSubstitutions(schoolId);
      final tt = await repo.fetchTimetables(schoolId);
      if (mounted) {
        setState(() {
          _subs = s;
          _slots = tt;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAssignSubPanel(
      String schoolId, List<dynamic> faculty) async {
    var ttId = _slots.first['id'].toString();
    var origFacId = _slots.first['faculty_id'].toString();
    var subFacId = faculty.first.id.toString();
    final reasonCtrl = TextEditingController(text: 'Faculty on leave');
    var date = DateTime.now();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Period Substitute',
      subtitle: 'Cover an absent faculty slot for a single instructional date',
      width: 460,
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Timetable Slot',
            height: 40,
            expandTrigger: true,
            value: ttId,
            options: [
              for (final r in _slots)
                CleanDropdownOption(
                  value: r['id'].toString(),
                  label:
                      'Day ${r['day_of_week']} | ${r['timetable_slots']?['name'] ?? ''} | Sec ${r['sections']?['name'] ?? ''} (${r['subjects']?['code'] ?? ''})',
                ),
            ],
            onChanged: (v) {
              final matched = _slots.firstWhere((e) => e['id'] == v);
              setPanel(() {
                ttId = v;
                origFacId = matched['faculty_id'].toString();
              });
            },
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Substitute Faculty',
            height: 40,
            expandTrigger: true,
            value: subFacId,
            options: [
              for (final f in faculty)
                CleanDropdownOption(
                  value: f.id.toString(),
                  label: '${f.profiles?['full_name'] ?? f.employeeId}',
                ),
            ],
            onChanged: (v) => setPanel(() => subFacId = v),
          ),
          const SizedBox(height: 12),
          CleanButton(
            label: 'Date: ${date.toIso8601String().split('T').first}',
            variant: CleanButtonVariant.outline,
            size: CleanButtonSize.compact,
            icon: LucideIcons.calendar,
            onPressed: () async {
              final picked = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: date,
                includeTime: false,
                allowPastDates: true,
                title: 'Substitution Date',
                subtitle: 'Choose class date for cover assignment',
              );
              if (picked != null) setPanel(() => date = picked);
            },
          ),
          const SizedBox(height: 12),
          CatalystTextField(
            controller: reasonCtrl,
            label: 'Reason',
            minLines: 2,
            maxLines: 3,
          ),
        ],
      ),
      footerBuilder: (panelCtx, setPanel) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: confirmed,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Confirm assigning substitute faculty for selected date.',
              style: TextStyle(
                  fontSize: 12.5, color: panelCtx.clean.textPrimary),
            ),
            onChanged: (v) => setPanel(() => confirmed = v ?? false),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CleanButton(
                label: 'Cancel',
                variant: CleanButtonVariant.outline,
                size: CleanButtonSize.compact,
                onPressed:
                    saving ? null : () => Navigator.of(panelCtx).pop(),
              ),
              const SizedBox(width: 8),
              CleanButton(
                label: 'Confirm & Assign',
                size: CleanButtonSize.compact,
                isLoading: saving,
                onPressed: confirmed
                    ? () async {
                        setPanel(() => saving = true);
                        try {
                          await ref
                              .read(attendanceRepositoryProvider)
                              .createTimetableSubstitution(
                                schoolId: schoolId,
                                timetableId: ttId,
                                subDate: date,
                                originalFacultyId: origFacId,
                                substituteFacultyId: subFacId,
                                reason: reasonCtrl.text,
                              );
                          if (panelCtx.mounted) Navigator.of(panelCtx).pop();
                          _load();
                        } catch (e) {
                          setPanel(() => saving = false);
                          if (mounted) {
                            CatalystToast.show(context, e.toString(),
                                tone: CatalystToastTone.danger);
                          }
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final schoolId = ref.watch(schoolIdProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (schoolId == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Faculty Substitutions',
            subtitle: 'Assigned cover faculty when scheduled teachers are away',
            trailing: CleanButton(
              label: 'Assign Substitute',
              icon: LucideIcons.userCheck,
              size: CleanButtonSize.compact,
              onPressed: (_slots.isEmpty || faculty.isEmpty)
                  ? null
                  : () => _openAssignSubPanel(schoolId, faculty),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _subs,
                    embedded: true,
                    pageSize: 8,
                    emptyTitle: 'No substitutions assigned',
                    emptyMessage:
                        'Assign cover faculty for absent teachers on any scheduled period.',
                    columns: [
                      CatalystColumn(
                        label: 'Date & Class',
                        cellBuilder: (_, s) => Text(
                          '${s['sub_date']} • ${s['timetables']?['subjects']?['code'] ?? ''} (Sec ${s['timetables']?['sections']?['name'] ?? ''})',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Assignment',
                        cellBuilder: (_, s) => Text(
                          '${s['sub']?['profiles']?['full_name'] ?? '-'} covering ${s['orig']?['profiles']?['full_name'] ?? '-'}',
                          style: TextStyle(
                              fontSize: 12.5, color: c.textSecondary),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Status',
                        numeric: true,
                        cellBuilder: (_, s) => CleanStatusBadge(
                          label: s['status'].toString(),
                          tone: CleanStatusTone.blue,
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, s) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s['sub_date']} | ${s['timetables']?['subjects']?['code'] ?? ''}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                              Text(
                                'Cover: ${s['sub']?['profiles']?['full_name'] ?? '-'}',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        CleanStatusBadge(
                          label: s['status'].toString(),
                          tone: CleanStatusTone.blue,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceDefaultersTab extends ConsumerStatefulWidget {
  const _AttendanceDefaultersTab();

  @override
  ConsumerState<_AttendanceDefaultersTab> createState() =>
      _AttendanceDefaultersTabState();
}

class _AttendanceDefaultersTabState
    extends ConsumerState<_AttendanceDefaultersTab> {
  final _threshCtrl = TextEditingController(text: '75');
  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> _defaulters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _threshCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final t = double.tryParse(_threshCtrl.text) ?? 75.0;
      final sess = await repo.fetchSchoolAttendanceSessions(schoolId);
      final def = await repo.fetchSchoolDefaulters(schoolId, threshold: t);
      if (mounted) {
        setState(() {
          _sessions = sess;
          _defaulters = def;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Attendance Shortage Defaulters (${_defaulters.length})',
            subtitle: 'Students below configured attendance percentage threshold',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 96,
                  child: CatalystTextField(
                    controller: _threshCtrl,
                    label: 'Min %',
                    hint: '75',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                CleanButton(
                  label: 'Filter',
                  variant: CleanButtonVariant.outline,
                  size: CleanButtonSize.compact,
                  icon: LucideIcons.refreshCw,
                  onPressed: _load,
                ),
              ],
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 150),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _defaulters,
                    embedded: true,
                    pageSize: 8,
                    emptyTitle: 'No shortage defaulters',
                    emptyMessage:
                        'No students are currently below the configured threshold.',
                    columns: [
                      CatalystColumn(
                        label: 'Student',
                        cellBuilder: (_, d) => Text(
                          '${d['students']?['profiles']?['full_name'] ?? 'Student'} (${d['students']?['pin_number'] ?? ''})',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Subject',
                        cellBuilder: (_, d) => Text(
                          '${d['subjects']?['code'] ?? ''}',
                          style: TextStyle(
                              fontSize: 12.5, color: c.textSecondary),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Attendance',
                        numeric: true,
                        cellBuilder: (_, d) => CleanStatusBadge(
                          label:
                              '${d['percentage']}% (${d['present_count']}/${d['total_sessions']})',
                          tone: CleanStatusTone.danger,
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, d) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${d['students']?['profiles']?['full_name'] ?? 'Student'} (${d['students']?['pin_number'] ?? ''})',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                              Text(
                                'Subject: ${d['subjects']?['code'] ?? ''}',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        CleanStatusBadge(
                          label: '${d['percentage']}%',
                          tone: CleanStatusTone.danger,
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Recent Attendance Sessions (${_sessions.length})',
            subtitle: 'Latest period attendance logs submitted by faculty',
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 140),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _sessions,
                    embedded: true,
                    pageSize: 8,
                    emptyTitle: 'No sessions recorded yet',
                    emptyMessage: 'Marked faculty attendance sessions appear here.',
                    columns: [
                      CatalystColumn(
                        label: 'Date',
                        cellBuilder: (_, s) => Text(
                          '${s['session_date']}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Subject & Section',
                        cellBuilder: (_, s) => Text(
                          '${s['subjects']?['code'] ?? ''} • Sec ${s['sections']?['name'] ?? ''}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Topic',
                        cellBuilder: (_, s) => Text(
                          s['topic_covered']?.toString() ?? '—',
                          style: TextStyle(
                              fontSize: 12.5, color: c.textSecondary),
                        ),
                      ),
                      CatalystColumn(
                        label: 'Faculty',
                        numeric: true,
                        cellBuilder: (_, s) => Text(
                          s['faculty']?['profiles']?['full_name']?.toString() ??
                              '-',
                          style: TextStyle(
                              fontSize: 12.5, color: c.textSecondary),
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, s) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s['session_date']} • ${s['subjects']?['code'] ?? ''}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary),
                              ),
                              Text(
                                'Sec ${s['sections']?['name'] ?? ''} • ${s['faculty']?['profiles']?['full_name'] ?? ''}',
                                style: TextStyle(
                                    fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCorrectionsTab extends ConsumerStatefulWidget {
  const _AttendanceCorrectionsTab();

  @override
  ConsumerState<_AttendanceCorrectionsTab> createState() =>
      _AttendanceCorrectionsTabState();
}

class _AttendanceCorrectionsTabState
    extends ConsumerState<_AttendanceCorrectionsTab> {
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchSchoolCorrections(schoolId);
      if (mounted) setState(() => _requests = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decideCorrection(Map<String, dynamic> cRow, bool approve) async {
    final stu = cRow['attendance_records']?['students'] as Map<String, dynamic>?;
    final ok = await _confirmTimetableAction(
      context,
      title: approve ? 'Approve Attendance Correction' : 'Reject Correction',
      subtitle:
          '${stu?['pin_number'] ?? '-'} ${stu?['profiles']?['full_name'] ?? ''}',
      summary:
          '${approve ? 'Approve' : 'Reject'} changing attendance status from ${cRow['old_status']} -> ${cRow['new_status']}?\nReason: ${cRow['reason']}',
      checkboxText:
          'Confirm ${approve ? 'approving' : 'rejecting'} this attendance correction.',
      buttonLabel: approve ? 'Confirm Approve' : 'Confirm Reject',
      destructive: !approve,
    );
    if (!ok) return;
    await ref.read(attendanceRepositoryProvider).decideAttendanceCorrection(
          correctionId: cRow['id'].toString(),
          decision: approve ? 'approved' : 'rejected',
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Locked Attendance Correction Requests',
            subtitle:
                'Requests submitted by faculty past the configured edit window',
            trailing: CleanButton(
              label: 'Refresh',
              variant: CleanButtonVariant.outline,
              size: CleanButtonSize.compact,
              icon: LucideIcons.refreshCw,
              onPressed: _load,
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 160),
                  )
                : CatalystDataTable<Map<String, dynamic>>(
                    items: _requests,
                    embedded: true,
                    pageSize: 10,
                    emptyTitle: 'No attendance correction requests',
                    emptyMessage:
                        'Requests submitted by faculty past the edit window appear here.',
                    columns: [
                      CatalystColumn(
                        label: 'Student',
                        cellBuilder: (_, cRow) {
                          final stu = cRow['attendance_records']?['students']
                              as Map<String, dynamic>?;
                          return Text(
                            '${stu?['pin_number'] ?? '-'} ${stu?['profiles']?['full_name'] ?? ''}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Change & Reason',
                        cellBuilder: (_, cRow) {
                          final sess = cRow['attendance_records']
                              ?['attendance_sessions'] as Map<String, dynamic>?;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${cRow['old_status']} -> ${cRow['new_status']} • ${sess?['subjects']?['code'] ?? ''} (${sess?['session_date'] ?? ''})',
                                style: TextStyle(
                                    fontSize: 12.5, color: c.textPrimary),
                              ),
                              Text(
                                '${cRow['profiles']?['full_name'] ?? 'Faculty'}: ${cRow['reason']}',
                                style: TextStyle(
                                    fontSize: 11.5, color: c.textMuted),
                              ),
                            ],
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Status',
                        cellBuilder: (_, cRow) {
                          final st = (cRow['status'] ?? 'pending').toString();
                          return CleanStatusBadge(
                            label: st.toUpperCase(),
                            tone: st == 'approved'
                                ? CleanStatusTone.success
                                : st == 'rejected'
                                    ? CleanStatusTone.danger
                                    : CleanStatusTone.warning,
                          );
                        },
                      ),
                      CatalystColumn(
                        label: 'Actions',
                        numeric: true,
                        cellBuilder: (_, cRow) {
                          final st = (cRow['status'] ?? 'pending').toString();
                          if (st != 'pending') return const SizedBox.shrink();
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CleanButton(
                                label: 'Approve',
                                variant: CleanButtonVariant.successOutline,
                                icon: LucideIcons.check,
                                size: CleanButtonSize.compact,
                                onPressed: () =>
                                    _decideCorrection(cRow, true),
                              ),
                              const SizedBox(width: 6),
                              CleanButton(
                                label: 'Reject',
                                variant: CleanButtonVariant.destructiveOutline,
                                icon: LucideIcons.x,
                                size: CleanButtonSize.compact,
                                onPressed: () =>
                                    _decideCorrection(cRow, false),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                    mobileCardBuilder: (_, cRow) {
                      final st = (cRow['status'] ?? 'pending').toString();
                      final stu = cRow['attendance_records']?['students']
                          as Map<String, dynamic>?;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${stu?['pin_number'] ?? '-'} ${stu?['profiles']?['full_name'] ?? ''}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary),
                                ),
                              ),
                              CleanStatusBadge(
                                label: st.toUpperCase(),
                                tone: st == 'approved'
                                    ? CleanStatusTone.success
                                    : st == 'rejected'
                                        ? CleanStatusTone.danger
                                        : CleanStatusTone.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${cRow['old_status']} -> ${cRow['new_status']} • ${cRow['reason']}',
                            style: TextStyle(
                                fontSize: 12.5, color: c.textSecondary),
                          ),
                          if (st == 'pending') ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                CleanButton(
                                  label: 'Approve',
                                  variant: CleanButtonVariant.successOutline,
                                  icon: LucideIcons.check,
                                  size: CleanButtonSize.compact,
                                  onPressed: () =>
                                      _decideCorrection(cRow, true),
                                ),
                                const SizedBox(width: 8),
                                CleanButton(
                                  label: 'Reject',
                                  variant:
                                      CleanButtonVariant.destructiveOutline,
                                  icon: LucideIcons.x,
                                  size: CleanButtonSize.compact,
                                  onPressed: () =>
                                      _decideCorrection(cRow, false),
                                ),
                              ],
                            ),
                          ],
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
