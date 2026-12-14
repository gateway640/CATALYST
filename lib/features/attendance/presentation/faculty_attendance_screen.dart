import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/offline/local_database.dart';
import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_models.dart';

class FacultyAttendanceScreen extends ConsumerStatefulWidget {
  const FacultyAttendanceScreen({
    this.initialSectionId,
    this.initialSubjectId,
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final String? initialSectionId;
  final String? initialSubjectId;
  final int initialTab;
  final bool standaloneSection;

  @override
  ConsumerState<FacultyAttendanceScreen> createState() =>
      _FacultyAttendanceScreenState();
}

class _FacultyAttendanceScreenState
    extends ConsumerState<FacultyAttendanceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final pages = [
      _TakeAttendanceTab(
        initialSectionId: widget.initialSectionId,
        initialSubjectId: widget.initialSubjectId,
      ),
      const _AttendanceHistoryTab(),
    ];
    if (widget.standaloneSection) {
      return pages[widget.initialTab.clamp(0, pages.length - 1)];
    }

    return Column(
      children: [
        Container(
          color: c.surfaceWhite,
          width: double.infinity,
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: c.textPrimary,
            unselectedLabelColor: c.textMuted,
            indicatorColor: c.primary,
            tabs: const [
              Tab(text: 'Mark Attendance'),
              Tab(text: 'Session History & Corrections'),
            ],
          ),
        ),
        const ShadDivider(),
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

class _TakeAttendanceTab extends ConsumerStatefulWidget {
  const _TakeAttendanceTab({this.initialSectionId, this.initialSubjectId});

  final String? initialSectionId;
  final String? initialSubjectId;

  @override
  ConsumerState<_TakeAttendanceTab> createState() => _TakeAttendanceTabState();
}

class _TakeAttendanceTabState extends ConsumerState<_TakeAttendanceTab> {
  String? _selectedSectionId;
  String? _selectedSubjectId;
  String? _facultyId;
  DateTime _selectedDate = DateTime.now();
  final _topicController = TextEditingController();
  final _searchCtrl = TextEditingController();

  List<StudentAttendanceItem> _roster = [];
  Set<String> _excusedByLeaveIds = {};
  bool _loadingRoster = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedSectionId = widget.initialSectionId;
    _selectedSubjectId = widget.initialSubjectId;
    _resolveFaculty();
    if (_selectedSectionId != null && _selectedSectionId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoster());
    }
  }

  @override
  void didUpdateWidget(covariant _TakeAttendanceTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSectionId != null &&
        widget.initialSectionId != oldWidget.initialSectionId) {
      setState(() {
        _selectedSectionId = widget.initialSectionId;
        _selectedSubjectId = widget.initialSubjectId ?? _selectedSubjectId;
      });
      _loadRoster();
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _resolveFaculty() async {
    try {
      final fid = await ref
          .read(attendanceRepositoryProvider)
          .fetchFacultyIdForCurrentUser();
      if (mounted) setState(() => _facultyId = fid);
    } catch (_) {}
  }

  Future<void> _loadRoster() async {
    if (_selectedSectionId == null || _selectedSectionId!.isEmpty) return;
    final schoolId = ref.read(schoolIdProvider);
    setState(() => _loadingRoster = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final items = await repo.fetchStudentsForSection(_selectedSectionId!);
      final leaveIds = schoolId != null
          ? await repo.fetchApprovedLeaveStudentIds(schoolId, _selectedDate)
          : <String>{};

      final merged = items
          .map((s) => leaveIds.contains(s.studentId)
              ? s.copyWith(status: 'excused', remarks: 'Approved Leave')
              : s)
          .toList();

      if (mounted) {
        setState(() {
          _roster = merged;
          _excusedByLeaveIds = leaveIds;
          _loadingRoster = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingRoster = false);
        CatalystToast.show(context, 'Failed to load roster: $e',
            tone: CatalystToastTone.danger);
      }
    }
  }

  void _markAll(String status) {
    setState(() {
      _roster = _roster
          .map((s) => _excusedByLeaveIds.contains(s.studentId)
              ? s
              : s.copyWith(status: status))
          .toList();
    });
  }

  Future<void> _confirmSubmitPanel() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null ||
        _selectedSectionId == null ||
        _selectedSectionId!.isEmpty ||
        _selectedSubjectId == null ||
        _selectedSubjectId!.isEmpty ||
        _roster.isEmpty) {
      return;
    }
    var effectiveFacultyId = _facultyId;
    if (effectiveFacultyId == null) {
      final assignments = ref.read(teachingAssignmentsProvider).value ?? [];
      for (final a in assignments) {
        if (a['section_id']?.toString() == _selectedSectionId &&
            a['subject_id']?.toString() == _selectedSubjectId) {
          effectiveFacultyId = a['faculty_id']?.toString();
          break;
        }
      }
      if (effectiveFacultyId == null) {
        final facs = ref.read(facultyListProvider).value ?? [];
        if (facs.isNotEmpty) effectiveFacultyId = facs.first.id;
      }
    }
    if (effectiveFacultyId == null) {
      CatalystToast.show(
        context,
        'Add or assign a faculty member in this school before recording attendance.',
        tone: CatalystToastTone.danger,
      );
      return;
    }
    final resolvedFacultyId = effectiveFacultyId;

    final presentCount = _roster.where((e) => e.status == 'present').length;
    final absentCount = _roster.where((e) => e.status == 'absent').length;
    final lateCount = _roster.where((e) => e.status == 'late').length;
    final excusedCount = _roster.where((e) => e.status == 'excused').length;

    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Confirm & Submit Attendance',
      subtitle: 'Date: ${_selectedDate.toIso8601String().split('T').first}',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Session Tally (${_roster.length} Students)',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CleanStatusBadge(
                        label: 'Present: $presentCount',
                        tone: CleanStatusTone.success),
                    CleanStatusBadge(
                        label: 'Absent: $absentCount',
                        tone: CleanStatusTone.danger),
                    CleanStatusBadge(
                        label: 'Late: $lateCount',
                        tone: CleanStatusTone.warning),
                    CleanStatusBadge(
                        label: 'Excused: $excusedCount',
                        tone: CleanStatusTone.blue),
                  ],
                ),
                if (_topicController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Topic: ${_topicController.text.trim()}',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm saving this period attendance register (${_roster.length} records).',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: saving ? null : () => Navigator.of(ctx).pop(),
          ),
          const SizedBox(width: 10),
          CleanButton(
            label: 'Confirm & Submit',
            variant: CleanButtonVariant.success,
            icon: LucideIcons.checkCheck,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    setState(() => _submitting = true);
                    try {
                      final syncedNow = await ref
                          .read(attendanceRepositoryProvider)
                          .submitAttendance(
                            schoolId: schoolId,
                            sectionId: _selectedSectionId!,
                            subjectId: _selectedSubjectId!,
                            facultyId: resolvedFacultyId,
                            sessionDate: _selectedDate,
                            items: _roster,
                            topicCovered: _topicController.text.trim().isEmpty
                                ? null
                                : _topicController.text.trim(),
                          );
                      ref.invalidate(pendingOfflineCountProvider);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          syncedNow
                              ? 'Attendance synced atomically (${_roster.length} students).'
                              : 'Offline mode: saved to local queue (will sync automatically).',
                          tone: syncedNow
                              ? CatalystToastTone.success
                              : CatalystToastTone.warning,
                        );
                      }
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Error saving attendance: $e',
                          tone: CatalystToastTone.danger,
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _submitting = false);
                    }
                  },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final sections = ref.watch(sectionsProvider).value ?? [];
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    final sectionVal =
        sections.any((s) => s.id == _selectedSectionId) ? _selectedSectionId! : '';
    final subjectVal =
        subjects.any((s) => s.id == _selectedSubjectId) ? _selectedSubjectId! : '';

    final q = _searchCtrl.text.trim().toLowerCase();
    final visibleRoster = q.isEmpty
        ? _roster
        : _roster
            .where((s) =>
                s.fullName.toLowerCase().contains(q) ||
                s.pinNumber.toLowerCase().contains(q))
            .toList();

    return RefreshIndicator(
      onRefresh: _loadRoster,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: 'Session Configuration',
            subtitle:
                'Choose section, subject, session date, and topic (approved leaves auto-excused)',
            trailing: pendingSync > 0
                ? CleanButton(
                    label: 'Sync Offline ($pendingSync)',
                    variant: CleanButtonVariant.outline,
                    size: CleanButtonSize.compact,
                    icon: LucideIcons.refreshCw,
                    onPressed: () async {
                      final synced = await ref
                          .read(attendanceRepositoryProvider)
                          .processOfflineSyncQueue();
                      ref.invalidate(pendingOfflineCountProvider);
                      if (context.mounted) {
                        CatalystToast.show(
                          context,
                          'Synced $synced queued attendance batch(es).',
                          tone: CatalystToastTone.success,
                        );
                      }
                    },
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (_, box) {
                    final sectionDrop = CleanDropdown<String>(
                      label: 'Section',
                      value: sectionVal,
                      expandTrigger: true,
                      options: [
                        const CleanDropdownOption(
                            value: '', label: 'Select Section...'),
                        ...sections.map(
                          (s) => CleanDropdownOption(
                            value: s.id,
                            label: 'Section ${s.name}',
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        setState(
                            () => _selectedSectionId = v.isEmpty ? null : v);
                        _loadRoster();
                      },
                    );
                    final subjectDrop = CleanDropdown<String>(
                      label: 'Subject',
                      value: subjectVal,
                      expandTrigger: true,
                      options: [
                        const CleanDropdownOption(
                            value: '', label: 'Select Subject...'),
                        ...subjects.map(
                          (sub) => CleanDropdownOption(
                            value: sub.id,
                            label: '${sub.code} — ${sub.name}',
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(
                          () => _selectedSubjectId = v.isEmpty ? null : v),
                    );
                    final datePicker = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Session Date',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 6),
                        CleanButton(
                          label: _selectedDate.toIso8601String().split('T').first,
                          variant: CleanButtonVariant.outline,
                          icon: LucideIcons.calendar,
                          fullWidth: box.maxWidth < 760,
                          onPressed: () async {
                            final picked = await showCleanDateTimePanel(
                              context: context,
                              initialDateTime: _selectedDate,
                              title: 'Select Attendance Date',
                              subtitle: 'Pick date for this period session',
                              includeTime: false,
                              allowPastDates: true,
                              applyLabel: 'Set Date',
                            );
                            if (picked != null) {
                              setState(() => _selectedDate = picked);
                              _loadRoster();
                            }
                          },
                        ),
                      ],
                    );

                    if (box.maxWidth < 760) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          sectionDrop,
                          const SizedBox(height: 12),
                          subjectDrop,
                          const SizedBox(height: 12),
                          datePicker,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: sectionDrop),
                        const SizedBox(width: 12),
                        Expanded(child: subjectDrop),
                        const SizedBox(width: 12),
                        SizedBox(width: 175, child: datePicker),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                CatalystTextField(
                  controller: _topicController,
                  label: 'Topic Covered (Optional)',
                  hint: 'e.g., Binary Search Trees & Traversal',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedSectionId == null)
            const CleanCard(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
              title: 'Class Attendance Roster',
              subtitle:
                  'Approved student leaves are marked excused automatically',
              child: CatalystEmptyState(
                icon: LucideIcons.users,
                title: 'Select a section to load roster',
                message:
                    'Choose a section and subject above to begin marking attendance.',
              ),
            )
          else if (_loadingRoster)
            const CleanCard(
              padding: EdgeInsets.all(16),
              title: 'Class Attendance Roster',
              subtitle: 'Loading enrolled students and leave status',
              child: ShadSkeleton(height: 240),
            )
          else if (_roster.isEmpty)
            const CleanCard(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
              title: 'Class Attendance Roster',
              subtitle: 'No active enrollments found in the selected section',
              child: CatalystEmptyState(
                icon: LucideIcons.userX,
                title: 'No students enrolled',
                message: 'Enroll students into this section before taking attendance.',
              ),
            )
          else
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title:
                  '${_roster.length} Students Enrolled (${_excusedByLeaveIds.length} on approved leave)',
              subtitle: 'Mark P = Present, A = Absent, L = Late, E = Excused',
              trailing: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CleanButton(
                    label: 'Mark All Present',
                    variant: CleanButtonVariant.successOutline,
                    icon: LucideIcons.checkCheck,
                    size: CleanButtonSize.compact,
                    onPressed: () => _markAll('present'),
                  ),
                  CleanButton(
                    label: 'Submit Attendance',
                    variant: CleanButtonVariant.success,
                    icon: LucideIcons.checkCheck,
                    size: CleanButtonSize.compact,
                    isLoading: _submitting,
                    onPressed: (_selectedSubjectId == null ||
                            _selectedSubjectId!.isEmpty)
                        ? null
                        : _confirmSubmitPanel,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 300,
                      child: CleanSearchInput(
                        height: 36,
                        controller: _searchCtrl,
                        hint: 'Filter student by PIN or name...',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CatalystDataTable<StudentAttendanceItem>(
                    items: visibleRoster,
                    embedded: true,
                    pageSize: 50,
                    emptyTitle: 'No Matching Students',
                    emptyMessage: 'Adjust your search query to locate students.',
                    columns: [
                      CatalystColumn<StudentAttendanceItem>(
                        label: 'PIN',
                        sortValue: (s) => s.pinNumber,
                        cellBuilder: (_, s) => Text(
                          s.pinNumber,
                          style: catalystMonoStyle(context, fontSize: 12.5),
                        ),
                      ),
                      CatalystColumn<StudentAttendanceItem>(
                        label: 'Student',
                        sortValue: (s) => s.fullName,
                        cellBuilder: (_, s) {
                          final onLeave =
                              _excusedByLeaveIds.contains(s.studentId);
                          return Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                s.fullName,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              if (onLeave)
                                const CleanStatusBadge(
                                  label: 'APPROVED LEAVE',
                                  tone: CleanStatusTone.blue,
                                ),
                            ],
                          );
                        },
                      ),
                      CatalystColumn<StudentAttendanceItem>(
                        label: 'Mark Status',
                        cellBuilder: (_, s) => _AttendanceStatusSelector(
                          status: s.status,
                          onSelect: (newSt) {
                            final idx = _roster
                                .indexWhere((e) => e.studentId == s.studentId);
                            if (idx < 0) return;
                            final updated =
                                List<StudentAttendanceItem>.from(_roster);
                            updated[idx] = s.copyWith(status: newSt);
                            setState(() => _roster = updated);
                          },
                        ),
                      ),
                    ],
                    mobileCardBuilder: (_, s) {
                      final onLeave = _excusedByLeaveIds.contains(s.studentId);
                      return Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.fullName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                ),
                                if (onLeave)
                                  const CleanStatusBadge(
                                    label: 'LEAVE',
                                    tone: CleanStatusTone.blue,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'PIN: ${s.pinNumber}',
                              style: catalystMonoStyle(
                                context,
                                fontSize: 12,
                                color: c.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _AttendanceStatusSelector(
                              status: s.status,
                              onSelect: (newSt) {
                                final idx = _roster.indexWhere(
                                    (e) => e.studentId == s.studentId);
                                if (idx < 0) return;
                                final updated =
                                    List<StudentAttendanceItem>.from(_roster);
                                updated[idx] = s.copyWith(status: newSt);
                                setState(() => _roster = updated);
                              },
                            ),
                          ],
                        ),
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

class _AttendanceStatusSelector extends StatelessWidget {
  const _AttendanceStatusSelector({
    required this.status,
    required this.onSelect,
  });

  final String status;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    const opts = [
      ('present', 'P'),
      ('absent', 'A'),
      ('late', 'L'),
      ('excused', 'E'),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: opts.map((pair) {
        final selected = status == pair.$1;
        final Color bg;
        final Color border;
        final Color fg;
        if (!selected) {
          bg = c.surfaceWhite;
          border = c.borderLight;
          fg = c.textSecondary;
        } else {
          switch (pair.$1) {
            case 'present':
              bg = c.successBg;
              border = c.successBorder;
              fg = c.success;
            case 'absent':
              bg = c.destructiveBg;
              border = c.destructiveBorder;
              fg = c.destructive;
            case 'late':
              bg = c.warningBg;
              border = c.warningBorder;
              fg = c.warning;
            default:
              bg = c.infoBg;
              border = c.infoBorder;
              fg = c.info;
          }
        }
        return InkWell(
          onTap: () => onSelect(pair.$1),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Container(
            width: 36,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: border),
            ),
            child: Text(
              pair.$2,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AttendanceHistoryTab extends ConsumerStatefulWidget {
  const _AttendanceHistoryTab();

  @override
  ConsumerState<_AttendanceHistoryTab> createState() =>
      _AttendanceHistoryTabState();
}

class _AttendanceHistoryTabState extends ConsumerState<_AttendanceHistoryTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref
          .read(attendanceRepositoryProvider)
          .fetchSchoolAttendanceSessions(schoolId);
      if (mounted) setState(() => _sessions = rows);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCorrectionPanel(Map<String, dynamic> rec) async {
    var newStatus = rec['status'].toString();
    const validStatuses = {'present', 'absent', 'late', 'excused'};
    if (!validStatuses.contains(newStatus)) newStatus = 'present';
    final reasonCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Request Attendance Correction',
      subtitle:
          '${rec['students']?['pin_number'] ?? '-'} ${rec['students']?['profiles']?['full_name'] ?? ''}',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Corrected Status',
            value: newStatus,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'present', label: 'Present'),
              CleanDropdownOption(value: 'absent', label: 'Absent'),
              CleanDropdownOption(value: 'late', label: 'Late'),
              CleanDropdownOption(value: 'excused', label: 'Excused'),
            ],
            onChanged: (v) => setD(() => newStatus = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: reasonCtrl,
            label: 'Reason for Admin Review *',
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: ctx.clean.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: ctx.clean.borderLight),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              value: confirmed,
              onChanged:
                  saving ? null : (v) => setD(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: ctx.clean.primary,
              title: Text(
                'Confirm sending this audited correction request to School Admin.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: ctx.clean.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid =
            reasonCtrl.text.trim().isNotEmpty && confirmed && !saving;
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CleanButton(
              label: 'Cancel',
              variant: CleanButtonVariant.outline,
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
            ),
            const SizedBox(width: 10),
            CleanButton(
              label: 'Submit Request',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(attendanceRepositoryProvider)
                            .requestAttendanceCorrection(
                              recordId: rec['id'].toString(),
                              newStatus: newStatus,
                              reason: reasonCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(
                            context,
                            'Correction request sent to School Admin.',
                            tone: CatalystToastTone.success,
                          );
                        }
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, '$e',
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    reasonCtrl.dispose();
  }

  Future<void> _inspectSessionPanel(Map<String, dynamic> sess) async {
    final records = await ref
        .read(attendanceRepositoryProvider)
        .fetchSessionRecords(sess['id'].toString());
    if (!mounted) return;

    await showCleanSidePanel<void>(
      context: context,
      title: 'Session Roster',
      subtitle:
          '${sess['session_date']} — ${sess['subjects']?['code'] ?? ''} (Sec ${sess['sections']?['name'] ?? ''})',
      width: 540,
      footerBuilder: (panelCtx) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(panelCtx).pop(),
          ),
        ],
      ),
      builder: (panelCtx) => records.isEmpty
          ? const CatalystEmptyState(
              icon: LucideIcons.users,
              title: 'No Records Found',
              message: 'No student entries recorded for this session.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: records.map((rec) {
                final st = rec['status'].toString();
                final tone = st == 'present'
                    ? CleanStatusTone.success
                    : st == 'absent'
                        ? CleanStatusTone.danger
                        : st == 'late'
                            ? CleanStatusTone.warning
                            : CleanStatusTone.blue;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CleanCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rec['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    'Student',
                                style: Theme.of(panelCtx).textTheme.titleSmall,
                              ),
                              Text(
                                rec['students']?['pin_number']?.toString() ??
                                    '-',
                                style:
                                    catalystMonoStyle(panelCtx, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CleanStatusBadge(
                          label: st.toUpperCase(),
                          tone: tone,
                        ),
                        const SizedBox(width: 8),
                        CleanButton(
                          label: 'Correction',
                          size: CleanButtonSize.compact,
                          variant: CleanButtonVariant.outline,
                          onPressed: () => _openCorrectionPanel(rec),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _sessions;
    return _sessions.where((s) {
      final date = (s['session_date'] ?? '').toString().toLowerCase();
      final sec = (s['sections']?['name'] ?? '').toString().toLowerCase();
      final sub = (s['subjects']?['code'] ?? '').toString().toLowerCase();
      final topic = (s['topic_covered'] ?? '').toString().toLowerCase();
      return date.contains(q) ||
          sec.contains(q) ||
          sub.contains(q) ||
          topic.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final showFilters =
        _sessions.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            title: 'Past Sessions & Correction Requests',
            subtitle:
                'Audit historical attendance sessions and submit admin correction requests',
            trailing: CleanStatusBadge(
              label: '${_sessions.length} sessions',
              tone: CleanStatusTone.neutral,
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: ShadSkeleton(height: 180),
                  )
                : _error != null
                    ? CatalystErrorState(message: _error!, onRetry: _load)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showFilters) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 320,
                                child: CleanSearchInput(
                                  height: 36,
                                  controller: _searchCtrl,
                                  hint:
                                      'Search date, subject code, section, or topic...',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Attendance Sessions Yet',
                      emptyMessage: 'Submitted attendance sessions appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Session Date',
                          cellBuilder: (_, s) => Text(
                            s['session_date']?.toString() ?? '—',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject & Topic',
                          cellBuilder: (_, s) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s['subjects']?['code']?.toString() ?? '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                (s['topic_covered'] ?? 'Regular class')
                                    .toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Section',
                          cellBuilder: (_, s) => CleanStatusBadge(
                            label: 'Sec ${s['sections']?['name'] ?? '-'}',
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, s) => CleanButton(
                            label: 'Inspect / Correct',
                            variant: CleanButtonVariant.outline,
                            size: CleanButtonSize.compact,
                            onPressed: () => _inspectSessionPanel(s),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, s) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s['session_date']} • Sec ${s['sections']?['name'] ?? ''}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  Text(
                                    '${s['subjects']?['code'] ?? ''} ${s['topic_covered'] ?? ''}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            CleanButton(
                              label: 'Inspect',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _inspectSessionPanel(s),
                            ),
                          ],
                        ),
                      ),
                    ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
