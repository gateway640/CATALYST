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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchTimetableSlots(collegeId);
      if (mounted) setState(() => _slots = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Daily Bell / Period Slots',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Add Period Slot',
              icon: LucideIcons.plus,
              onPressed: () async {
                final nameCtrl =
                    TextEditingController(text: 'Period ${_slots.length + 1}');
                final startCtrl = TextEditingController(text: '09:00');
                final endCtrl = TextEditingController(text: '09:50');
                final orderCtrl =
                    TextEditingController(text: '${_slots.length + 1}');
                final ok = await showCatalystDialog<bool>(
                  context: context,
                  title: 'New Timetable Slot',
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CatalystTextField(
                          controller: nameCtrl, label: 'Slot Label'),
                      const SizedBox(height: CatalystSpacing.s12),
                      Row(
                        children: [
                          Expanded(
                            child: CatalystTextField(
                                controller: startCtrl,
                                label: 'Start (HH:MM)'),
                          ),
                          const SizedBox(width: CatalystSpacing.s12),
                          Expanded(
                            child: CatalystTextField(
                                controller: endCtrl, label: 'End (HH:MM)'),
                          ),
                        ],
                      ),
                      const SizedBox(height: CatalystSpacing.s12),
                      CatalystTextField(
                        controller: orderCtrl,
                        label: 'Sort Order',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  actions: [
                    CatalystButton(
                        label: 'Cancel',
                        variant: CatalystButtonVariant.ghost,
                        onPressed: () => Navigator.pop(context, false)),
                    CatalystButton(
                        label: 'Create',
                        onPressed: () => Navigator.pop(context, true)),
                  ],
                );
                if (ok == true) {
                  await ref
                      .read(attendanceRepositoryProvider)
                      .createTimetableSlot(
                        collegeId: collegeId,
                        name: nameCtrl.text,
                        startTime: startCtrl.text.trim(),
                        endTime: endCtrl.text.trim(),
                        slotOrder: int.tryParse(orderCtrl.text) ?? 1,
                      );
                  _load();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading period slots...')
        else if (_slots.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.clock,
            title: 'No slots configured',
            message: 'Define period timings before building the weekly grid.',
          )
        else
          ..._slots.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('#${s['slot_order']} - ${s['name']}',
                          style: Theme.of(context).textTheme.titleMedium),
                      CatalystBadge(
                          label: '${s['start_time']} - ${s['end_time']}'),
                    ],
                  ),
                ),
              )),
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final slots = await repo.fetchTimetableSlots(collegeId);
      final entries = await repo.fetchTimetables(collegeId);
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

  Future<void> _addEntry(String collegeId) async {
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

    await showCatalystDialog<void>(
      context: context,
      title: 'Schedule Timetable Slot (Clash Protected)',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: day,
                decoration: const InputDecoration(labelText: 'Day of Week'),
                items: _days.entries
                    .map((e) =>
                        DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (v) => setD(() => day = v ?? 1),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              DropdownButtonFormField<String>(
                initialValue: slotId,
                decoration: const InputDecoration(labelText: 'Period Slot'),
                items: _slots
                    .map((s) => DropdownMenuItem(
                        value: s['id'].toString(),
                        child: Text('${s['name']} (${s['start_time']})')))
                    .toList(),
                onChanged: (v) => setD(() => slotId = v ?? slotId),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              DropdownButtonFormField<String>(
                initialValue: secId,
                decoration: const InputDecoration(labelText: 'Section'),
                items: sections
                    .map((s) => DropdownMenuItem(
                        value: s.id, child: Text('Section ${s.name}')))
                    .toList(),
                onChanged: (v) => setD(() => secId = v ?? secId),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              DropdownButtonFormField<String>(
                initialValue: subId,
                decoration: const InputDecoration(labelText: 'Subject'),
                items: subjects
                    .map((s) => DropdownMenuItem(
                        value: s.id, child: Text('${s.code} - ${s.name}')))
                    .toList(),
                onChanged: (v) => setD(() => subId = v ?? subId),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              DropdownButtonFormField<String>(
                initialValue: facId,
                decoration: const InputDecoration(labelText: 'Faculty'),
                items: faculty
                    .map((f) => DropdownMenuItem(
                        value: f.id,
                        child: Text(
                            '${f.profiles?['full_name'] ?? f.employeeId}')))
                    .toList(),
                onChanged: (v) => setD(() => facId = v ?? facId),
              ),
              const SizedBox(height: CatalystSpacing.s8),
              DropdownButtonFormField<String>(
                initialValue: termId,
                decoration: const InputDecoration(labelText: 'Term'),
                items: terms
                    .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                    .toList(),
                onChanged: (v) => setD(() => termId = v ?? termId),
              ),
              if (rooms.isNotEmpty) ...[
                const SizedBox(height: CatalystSpacing.s8),
                DropdownButtonFormField<String?>(
                  initialValue: roomId,
                  decoration: const InputDecoration(labelText: 'Room'),
                  items: rooms
                      .map((r) => DropdownMenuItem<String?>(
                          value: r['id'].toString(),
                          child: Text(r['name'].toString())))
                      .toList(),
                  onChanged: (v) => setD(() => roomId = v),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
        CatalystButton(
          label: 'Schedule',
          onPressed: () async {
            try {
              await ref
                  .read(attendanceRepositoryProvider)
                  .createTimetableEntry(
                    collegeId: collegeId,
                    termId: termId,
                    sectionId: secId,
                    subjectId: subId,
                    facultyId: facId,
                    roomId: roomId,
                    slotId: slotId,
                    dayOfWeek: day,
                  );
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.pop(context);
              }
              _load();
            } catch (e) {
              if (mounted) {
                CatalystToast.show(context, '$e',
                    tone: CatalystToastTone.danger);
              }
            }
          },
        ),
      ],
    );
  }

  Widget _buildGridView(BuildContext context, List<Map<String, dynamic>> rows) {
    final c = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        border: TableBorder.all(color: c.borderHairline),
        columns: [
          const DataColumn(label: Text('Period')),
          for (final d in _days.values) DataColumn(label: Text(d)),
        ],
        rows: _slots.map((slot) {
          final slotId = slot['id'].toString();
          return DataRow(
            cells: [
              DataCell(Text('${slot['name']}\n${slot['start_time']}')),
              for (final dayNum in _days.keys)
                DataCell(
                  Builder(builder: (_) {
                    final cellRows = rows
                        .where((r) =>
                            r['slot_id'] == slotId &&
                            r['day_of_week'] == dayNum)
                        .toList();
                    if (cellRows.isEmpty) {
                      return const Text('—');
                    }
                    final first = cellRows.first;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${first['subjects']?['code'] ?? ''} (Sec ${first['sections']?['name'] ?? ''})',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${first['faculty']?['profiles']?['full_name'] ?? ''}',
                          style: const TextStyle(fontSize: 11),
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
    final collegeId = ref.watch(collegeIdProvider);
    final collegeName =
        ref.watch(collegeProfileProvider).value?['name']?.toString() ??
            'Catalyst College';
    final sections = ref.watch(sectionsProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    final visible = _filterSectionId == null
        ? _entries
        : _entries.where((e) => e['section_id'] == _filterSectionId).toList();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<String?>(
                initialValue: _filterSectionId,
                decoration:
                    const InputDecoration(labelText: 'Filter by Section'),
                items: [
                  const DropdownMenuItem<String?>(
                      value: null, child: Text('All Sections')),
                  ...sections.map((s) => DropdownMenuItem<String?>(
                      value: s.id, child: Text('Section ${s.name}'))),
                ],
                onChanged: (v) => setState(() => _filterSectionId = v),
              ),
            ),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                CatalystButton(
                  label: _gridMode ? 'List View' : 'Grid View',
                  variant: CatalystButtonVariant.secondary,
                  icon: _gridMode ? LucideIcons.list : LucideIcons.grid2x2,
                  onPressed: () => setState(() => _gridMode = !_gridMode),
                ),
                CatalystButton(
                  label: 'Export PDF',
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.printer,
                  onPressed: visible.isEmpty
                      ? null
                      : () async {
                          final bytes =
                              await CatalystPdfService.buildTimetablePdf(
                            collegeName: collegeName,
                            title: 'Weekly Class Timetable',
                            entries: visible,
                          );
                          await CatalystPdfService.shareOrPrintPdf(
                            bytes: bytes,
                            filename: 'Catalyst_Timetable.pdf',
                          );
                        },
                ),
                CatalystButton(
                  label: 'Schedule Period',
                  icon: LucideIcons.plus,
                  onPressed: () => _addEntry(collegeId),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading weekly timetable...')
        else if (visible.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.calendarDays,
            title: 'No timetable entries',
            message: 'Schedule periods above. Postgres enforces clash rules.',
          )
        else if (_gridMode && _slots.isNotEmpty)
          CatalystCard(child: _buildGridView(context, visible))
        else
          ...visible.map((row) {
            final dLabel =
                _days[row['day_of_week']] ?? 'Day ${row['day_of_week']}';
            final slot = row['timetable_slots'] as Map<String, dynamic>?;
            final sub = row['subjects'] as Map<String, dynamic>?;
            final sec = row['sections'] as Map<String, dynamic>?;
            final fac = row['faculty']?['profiles']?['full_name'] ?? 'Faculty';
            final room = row['rooms']?['name'] ?? '-';
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$dLabel | ${slot?['name'] ?? ''} (${slot?['start_time'] ?? ''}-${slot?['end_time'] ?? ''})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          '${sub?['code'] ?? ''} ${sub?['name'] ?? ''}  |  Sec ${sec?['name'] ?? ''}  |  $fac  |  Room $room',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    CatalystButton(
                      label: 'Remove',
                      variant: CatalystButtonVariant.ghost,
                      size: CatalystButtonSize.compact,
                      onPressed: () async {
                        await ref
                            .read(attendanceRepositoryProvider)
                            .deleteTimetableEntry(row['id'].toString());
                        _load();
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final s = await repo.fetchTimetableSubstitutions(collegeId);
      final tt = await repo.fetchTimetables(collegeId);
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

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider);
    final faculty = ref.watch(facultyListProvider).value ?? [];
    if (collegeId == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Faculty Substitutions',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Assign Substitute',
              icon: LucideIcons.userCheck,
              onPressed: (_slots.isEmpty || faculty.isEmpty)
                  ? null
                  : () async {
                      var ttId = _slots.first['id'].toString();
                      var origFacId = _slots.first['faculty_id'].toString();
                      var subFacId = faculty.first.id;
                      final reasonCtrl =
                          TextEditingController(text: 'Faculty on leave');
                      var date = DateTime.now();

                      final ok = await showCatalystDialog<bool>(
                        context: context,
                        title: 'Assign Period Substitute',
                        content: StatefulBuilder(
                          builder: (ctx, setD) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: ttId,
                                decoration: const InputDecoration(
                                    labelText: 'Timetable Slot'),
                                items: _slots
                                    .map((r) => DropdownMenuItem(
                                          value: r['id'].toString(),
                                          child: Text(
                                            'Day ${r['day_of_week']} | ${r['timetable_slots']?['name'] ?? ''} | Sec ${r['sections']?['name'] ?? ''} (${r['subjects']?['code'] ?? ''})',
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v == null) return;
                                  final matched = _slots
                                      .firstWhere((e) => e['id'] == v);
                                  setD(() {
                                    ttId = v;
                                    origFacId = matched['faculty_id'].toString();
                                  });
                                },
                              ),
                              const SizedBox(height: CatalystSpacing.s8),
                              DropdownButtonFormField<String>(
                                initialValue: subFacId,
                                decoration: const InputDecoration(
                                    labelText: 'Substitute Faculty'),
                                items: faculty
                                    .map((f) => DropdownMenuItem(
                                          value: f.id,
                                          child: Text(
                                              '${f.profiles?['full_name'] ?? f.employeeId}'),
                                        ))
                                    .toList(),
                                onChanged: (v) =>
                                    setD(() => subFacId = v ?? subFacId),
                              ),
                              const SizedBox(height: CatalystSpacing.s8),
                              CatalystButton(
                                label:
                                    'Date: ${date.toIso8601String().split('T').first}',
                                variant: CatalystButtonVariant.secondary,
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    firstDate: DateTime(2024),
                                    lastDate: DateTime(2030),
                                    initialDate: date,
                                  );
                                  if (picked != null) {
                                    setD(() => date = picked);
                                  }
                                },
                              ),
                              const SizedBox(height: CatalystSpacing.s8),
                              CatalystTextField(
                                  controller: reasonCtrl, label: 'Reason'),
                            ],
                          ),
                        ),
                        actions: [
                          CatalystButton(
                              label: 'Cancel',
                              variant: CatalystButtonVariant.ghost,
                              onPressed: () => Navigator.pop(context, false)),
                          CatalystButton(
                              label: 'Assign',
                              onPressed: () => Navigator.pop(context, true)),
                        ],
                      );
                      if (ok == true) {
                        await ref
                            .read(attendanceRepositoryProvider)
                            .createTimetableSubstitution(
                              collegeId: collegeId,
                              timetableId: ttId,
                              subDate: date,
                              originalFacultyId: origFacId,
                              substituteFacultyId: subFacId,
                              reason: reasonCtrl.text,
                            );
                        _load();
                      }
                    },
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading substitutions...')
        else if (_subs.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.userCog,
            title: 'No substitutions assigned',
            message:
                'Assign cover faculty for absent teachers on any scheduled period.',
          )
        else
          ..._subs.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Wrap(
                    spacing: CatalystSpacing.s12,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s['sub_date']} | ${s['timetables']?['subjects']?['code'] ?? ''} (Sec ${s['timetables']?['sections']?['name'] ?? ''})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Cover: ${s['sub']?['profiles']?['full_name'] ?? '-'} replacing ${s['orig']?['profiles']?['full_name'] ?? '-'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      CatalystBadge(label: s['status'].toString().toUpperCase()),
                    ],
                  ),
                ),
              )),
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final t = double.tryParse(_threshCtrl.text) ?? 75.0;
      final sess = await repo.fetchCollegeAttendanceSessions(collegeId);
      final def = await repo.fetchCollegeDefaulters(collegeId, threshold: t);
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
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: 180,
              child: CatalystTextField(
                controller: _threshCtrl,
                label: 'Defaulter Threshold %',
                keyboardType: TextInputType.number,
              ),
            ),
            CatalystButton(
              label: 'Refresh',
              variant: CatalystButtonVariant.secondary,
              onPressed: _load,
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s20),
        if (_loading)
          const CatalystLoadingState(
              message: 'Loading attendance analytics...')
        else ...[
          Text('Attendance Shortage Defaulters (${_defaulters.length})',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          if (_defaulters.isEmpty)
            const Text('No students currently below the configured threshold.')
          else
            ..._defaulters.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                  child: CatalystCard(
                    child: Wrap(
                      spacing: CatalystSpacing.s12,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          '${d['students']?['profiles']?['full_name'] ?? 'Student'} (${d['students']?['pin_number'] ?? ''}) - ${d['subjects']?['code'] ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        CatalystBadge(
                          label:
                              '${d['percentage']}% (${d['present_count']}/${d['total_sessions']})',
                          tone: CatalystBadgeTone.danger,
                        ),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: CatalystSpacing.s24),
          Text('Recent Attendance Sessions (${_sessions.length})',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s8),
          ..._sessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  padding: const EdgeInsets.all(CatalystSpacing.s12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${s['session_date']} | Sec ${s['sections']?['name'] ?? ''} | ${s['subjects']?['code'] ?? ''} ${s['topic_covered'] ?? ''}',
                        ),
                      ),
                      Text(
                        s['faculty']?['profiles']?['full_name']?.toString() ??
                            '',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    setState(() => _loading = true);
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchCollegeCorrections(collegeId);
      if (mounted) setState(() => _requests = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Text('Locked Attendance Correction Requests',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading correction requests...')
        else if (_requests.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.checkCheck,
            title: 'No attendance correction requests',
            message:
                'Requests submitted by faculty past the edit window appear here.',
          )
        else
          ..._requests.map((cRow) {
            final st = (cRow['status'] ?? 'pending').toString();
            final stu = cRow['attendance_records']?['students']
                as Map<String, dynamic>?;
            final sess = cRow['attendance_records']?['attendance_sessions']
                as Map<String, dynamic>?;
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stu?['pin_number'] ?? '-'} ${stu?['profiles']?['full_name'] ?? ''} | ${cRow['old_status']} -> ${cRow['new_status']}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          '${sess?['session_date'] ?? ''} | ${sess?['subjects']?['code'] ?? ''} | By: ${cRow['profiles']?['full_name'] ?? 'Faculty'} | Reason: ${cRow['reason']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: st.toUpperCase(),
                          tone: st == 'approved'
                              ? CatalystBadgeTone.success
                              : st == 'rejected'
                                  ? CatalystBadgeTone.danger
                                  : CatalystBadgeTone.warning,
                        ),
                        if (st == 'pending') ...[
                          CatalystButton(
                            label: 'Approve',
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(attendanceRepositoryProvider)
                                  .decideAttendanceCorrection(
                                    correctionId: cRow['id'].toString(),
                                    decision: 'approved',
                                  );
                              _load();
                            },
                          ),
                          CatalystButton(
                            label: 'Reject',
                            variant: CatalystButtonVariant.destructive,
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(attendanceRepositoryProvider)
                                  .decideAttendanceCorrection(
                                    correctionId: cRow['id'].toString(),
                                    decision: 'rejected',
                                  );
                              _load();
                            },
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
