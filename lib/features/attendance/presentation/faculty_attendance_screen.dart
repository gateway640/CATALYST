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
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Mark Attendance'),
            Tab(text: 'Session History & Corrections'),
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
    if (_selectedSectionId == null) return;
    final collegeId = ref.read(collegeIdProvider);
    setState(() => _loadingRoster = true);
    try {
      final repo = ref.read(attendanceRepositoryProvider);
      final items = await repo.fetchStudentsForSection(_selectedSectionId!);
      final leaveIds = collegeId != null
          ? await repo.fetchApprovedLeaveStudentIds(collegeId, _selectedDate)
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

  Future<void> _submitAttendance() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null ||
        _selectedSectionId == null ||
        _selectedSubjectId == null ||
        _roster.isEmpty) {
      return;
    }
    if (_facultyId == null) {
      CatalystToast.show(
        context,
        'Your account is not mapped to a Faculty profile in this college.',
        tone: CatalystToastTone.danger,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final syncedNow =
          await ref.read(attendanceRepositoryProvider).submitAttendance(
                collegeId: collegeId,
                sectionId: _selectedSectionId!,
                subjectId: _selectedSubjectId!,
                facultyId: _facultyId!,
                sessionDate: _selectedDate,
                items: _roster,
                topicCovered: _topicController.text.trim().isEmpty
                    ? null
                    : _topicController.text.trim(),
              );
      ref.invalidate(pendingOfflineCountProvider);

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
      if (mounted) {
        CatalystToast.show(context, 'Error saving attendance: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sections = ref.watch(sectionsProvider).value ?? [];
    final subjects = ref.watch(subjectsProvider).value ?? [];
    final pendingSync = ref.watch(pendingOfflineCountProvider).value ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: CatalystSpacing.s12,
            runSpacing: CatalystSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mark Attendance',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Period marking with approved-leave auto-excusal and offline queue.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (pendingSync > 0)
                CatalystButton(
                  label: 'Sync Offline ($pendingSync)',
                  variant: CatalystButtonVariant.secondary,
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
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s16),
          CatalystCard(
            child: Column(
              children: [
                Wrap(
                  spacing: CatalystSpacing.s16,
                  runSpacing: CatalystSpacing.s12,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String>(
                        initialValue: sections
                                .any((s) => s.id == _selectedSectionId)
                            ? _selectedSectionId
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Select Section'),
                        items: sections
                            .map((s) => DropdownMenuItem(
                                value: s.id,
                                child: Text('Section ${s.name}')))
                            .toList(),
                        onChanged: (v) {
                          setState(() => _selectedSectionId = v);
                          _loadRoster();
                        },
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: DropdownButtonFormField<String>(
                        initialValue: subjects
                                .any((s) => s.id == _selectedSubjectId)
                            ? _selectedSubjectId
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Select Subject'),
                        items: subjects
                            .map((sub) => DropdownMenuItem(
                                value: sub.id,
                                child: Text('${sub.code} — ${sub.name}')))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedSubjectId = v),
                      ),
                    ),
                    CatalystButton(
                      label:
                          'Date: ${_selectedDate.toIso8601String().split('T').first}',
                      variant: CatalystButtonVariant.secondary,
                      icon: LucideIcons.calendar,
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 60)),
                          lastDate: DateTime.now(),
                          initialDate: _selectedDate,
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                          _loadRoster();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s12),
                CatalystTextField(
                  controller: _topicController,
                  label: 'Topic Covered (Optional)',
                  hint: 'e.g. Binary Search Trees & Traversal',
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_selectedSectionId == null)
            const CatalystEmptyState(
              icon: LucideIcons.users,
              title: 'Select a section to load roster',
              message:
                  'Approved student leaves on this date will automatically be marked excused.',
            )
          else if (_loadingRoster)
            const CatalystLoadingState(message: 'Loading section roster...')
          else if (_roster.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.userX,
              title: 'No students enrolled',
              message: 'No active enrollments found in this section.',
            )
          else ...[
            Wrap(
              spacing: CatalystSpacing.s12,
              runSpacing: CatalystSpacing.s8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${_roster.length} Students Enrolled (${_excusedByLeaveIds.length} on approved leave)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: CatalystSpacing.s8,
                  children: [
                    CatalystButton(
                      label: 'Mark All Present',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _markAll('present'),
                    ),
                    CatalystButton(
                      label: 'Submit Attendance',
                      icon: LucideIcons.checkCheck,
                      isLoading: _submitting,
                      onPressed: _selectedSubjectId == null
                          ? null
                          : _submitAttendance,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: CatalystSpacing.s12),
            ..._roster.asMap().entries.map((entry) {
              final idx = entry.key;
              final student = entry.value;
              final onLeave = _excusedByLeaveIds.contains(student.studentId);

              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CatalystSpacing.s16,
                    vertical: CatalystSpacing.s12,
                  ),
                  child: Wrap(
                    spacing: CatalystSpacing.s12,
                    runSpacing: CatalystSpacing.s8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                student.fullName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (onLeave) ...[
                                const SizedBox(width: CatalystSpacing.s8),
                                const CatalystBadge(
                                  label: 'APPROVED LEAVE',
                                  tone: CatalystBadgeTone.accent,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'PIN: ${student.pinNumber}',
                            style: catalystMonoStyle(
                              context,
                              fontSize: 12,
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'present', label: Text('P')),
                          ButtonSegment(value: 'absent', label: Text('A')),
                          ButtonSegment(value: 'late', label: Text('L')),
                          ButtonSegment(value: 'excused', label: Text('E')),
                        ],
                        selected: {student.status},
                        onSelectionChanged: (sel) {
                          final updated =
                              List<StudentAttendanceItem>.from(_roster);
                          updated[idx] = student.copyWith(status: sel.first);
                          setState(() => _roster = updated);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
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
  List<Map<String, dynamic>> _sessions = [];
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
          .fetchCollegeAttendanceSessions(collegeId);
      if (mounted) setState(() => _sessions = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _inspectSession(Map<String, dynamic> sess) async {
    final records = await ref
        .read(attendanceRepositoryProvider)
        .fetchSessionRecords(sess['id'].toString());
    if (!mounted) return;

    await showCatalystDialog<void>(
      context: context,
      maxWidth: 620,
      title:
          '${sess['session_date']} — ${sess['subjects']?['code'] ?? ''} (Sec ${sess['sections']?['name'] ?? ''})',
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: records
              .map((rec) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${rec['students']?['pin_number'] ?? '-'} ${rec['students']?['profiles']?['full_name'] ?? ''}',
                    ),
                    trailing: Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                            label: rec['status'].toString().toUpperCase()),
                        CatalystButton(
                          label: 'Correction',
                          size: CatalystButtonSize.compact,
                          variant: CatalystButtonVariant.secondary,
                          onPressed: () async {
                            var newStatus = rec['status'].toString();
                            final reasonCtrl = TextEditingController();
                            final ok = await showCatalystDialog<bool>(
                              context: context,
                              title: 'Request Locked Attendance Correction',
                              content: StatefulBuilder(
                                builder: (ctx, setD) => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    DropdownButtonFormField<String>(
                                      initialValue: newStatus,
                                      decoration: const InputDecoration(
                                          labelText: 'Corrected Status'),
                                      items: const [
                                        DropdownMenuItem(
                                            value: 'present',
                                            child: Text('Present')),
                                        DropdownMenuItem(
                                            value: 'absent',
                                            child: Text('Absent')),
                                        DropdownMenuItem(
                                            value: 'late', child: Text('Late')),
                                        DropdownMenuItem(
                                            value: 'excused',
                                            child: Text('Excused')),
                                      ],
                                      onChanged: (v) =>
                                          setD(() => newStatus = v ?? 'present'),
                                    ),
                                    const SizedBox(height: CatalystSpacing.s8),
                                    CatalystTextField(
                                      controller: reasonCtrl,
                                      label: 'Reason for Admin Review',
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                CatalystButton(
                                    label: 'Cancel',
                                    variant: CatalystButtonVariant.ghost,
                                    onPressed: () => Navigator.pop(context, false)),
                                CatalystButton(
                                    label: 'Submit Request',
                                    onPressed: () => Navigator.pop(context, true)),
                              ],
                            );
                            if (ok == true && reasonCtrl.text.trim().isNotEmpty) {
                              await ref
                                  .read(attendanceRepositoryProvider)
                                  .requestAttendanceCorrection(
                                    recordId: rec['id'].toString(),
                                    newStatus: newStatus,
                                    reason: reasonCtrl.text,
                                  );
                              if (mounted) {
                                CatalystToast.show(
                                  context,
                                  'Correction request sent to College Admin.',
                                  tone: CatalystToastTone.success,
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Close',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Past Sessions & Locked Edit Requests',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'Refresh',
              variant: CatalystButtonVariant.ghost,
              icon: LucideIcons.refreshCw,
              onPressed: _load,
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading sessions...')
        else if (_sessions.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.history,
            title: 'No attendance sessions yet',
            message: 'Submitted attendance sessions appear here.',
          )
        else
          ..._sessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  onTap: () => _inspectSession(s),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${s['session_date']} | Sec ${s['sections']?['name'] ?? ''} | ${s['subjects']?['code'] ?? ''} ${s['topic_covered'] ?? ''}',
                        ),
                      ),
                      const CatalystBadge(label: 'Inspect / Correct'),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
