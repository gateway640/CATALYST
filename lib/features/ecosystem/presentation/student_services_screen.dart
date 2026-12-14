import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../exams/data/exam_repository.dart';
import '../data/ecosystem_repository.dart';

/// Unified Student Services & Exam Cell Hub:
/// Document Requests, Anonymous Feedback Surveys, Grievance Helpdesk, Seating/Invigilation/Backlogs.
class StudentServicesHubScreen extends StatefulWidget {
  const StudentServicesHubScreen({
    required this.isStaff,
    this.isAdmin = false,
    this.initialTab = 0,
    this.standaloneSection = false,
    super.key,
  });

  final bool isStaff;
  final bool isAdmin;
  final int initialTab;
  final bool standaloneSection;

  @override
  State<StudentServicesHubScreen> createState() =>
      _StudentServicesHubScreenState();
}

class _StudentServicesHubScreenState extends State<StudentServicesHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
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
      _DocumentRequestsTab(isAdmin: widget.isAdmin),
      _FeedbackSurveysTab(isAdmin: widget.isAdmin),
      _HelpdeskTab(isAdmin: widget.isAdmin),
      _ExamCellTab(isStaff: widget.isStaff, isAdmin: widget.isAdmin),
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
              Tab(text: 'Document Requests'),
              Tab(text: 'Feedback Surveys'),
              Tab(text: 'Grievance Helpdesk'),
              Tab(text: 'Exam Seating & Backlogs'),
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

class _DocumentRequestsTab extends ConsumerStatefulWidget {
  const _DocumentRequestsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_DocumentRequestsTab> createState() =>
      _DocumentRequestsTabState();
}

class _DocumentRequestsTabState extends ConsumerState<_DocumentRequestsTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all';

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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchDocumentRequests(schoolId);
      if (mounted) setState(() => _requests = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestPanel(String schoolId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var docType = 'bonafide';
    final purposeCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Request Official Document',
      subtitle: 'Apply for Bonafide, Transfer, or Conduct certificate',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Document Type',
            value: docType,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(
                  value: 'bonafide', label: 'Bonafide Certificate'),
              CleanDropdownOption(
                  value: 'transfer_certificate',
                  label: 'Transfer Certificate (TC)'),
              CleanDropdownOption(
                  value: 'study_conduct',
                  label: 'Study & Conduct Certificate'),
              CleanDropdownOption(
                  value: 'fee_structure', label: 'Bank Loan Fee Structure'),
              CleanDropdownOption(
                  value: 'custodian', label: 'Custodian Certificate'),
              CleanDropdownOption(
                  value: 'migration', label: 'Migration Certificate'),
            ],
            onChanged: (v) => setD(() => docType = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: purposeCtrl,
            label: 'Purpose *',
            hint: 'e.g., Education loan / Passport verification',
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this official document request.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid =
            purposeCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
                            .read(ecosystemRepositoryProvider)
                            .createDocumentRequest(
                              schoolId: schoolId,
                              studentId: stuId,
                              documentType: docType,
                              purpose: purposeCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Document requested.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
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
    purposeCtrl.dispose();
  }

  Future<void> _decideRequestPanel(
    Map<String, dynamic> req,
    String targetStatus,
  ) async {
    final isReject = targetStatus == 'rejected';
    final remarkCtrl = TextEditingController(
      text: isReject ? '' : 'Verified & issued by admin office.',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: isReject ? 'Reject Document Request' : 'Approve & Issue Document',
      subtitle:
          '${req['students']?['pin_number'] ?? ''} ${req['students']?['profiles']?['full_name'] ?? ''}',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  req['document_type']
                      .toString()
                      .replaceAll('_', ' ')
                      .toUpperCase(),
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Purpose: ${req['purpose']}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: remarkCtrl,
            label: isReject ? 'Rejection Reason (optional)' : 'Office Remark',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            danger: isReject,
            text: isReject
                ? 'Confirm rejecting this student document request.'
                : 'Confirm approving and issuing this official document.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: isReject ? 'Confirm Reject' : 'Approve & Issue',
            variant: isReject
                ? CleanButtonVariant.destructive
                : CleanButtonVariant.primary,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .decideDocumentRequest(
                            requestId: req['id'].toString(),
                            status: targetStatus,
                            remark: remarkCtrl.text.trim().isEmpty
                                ? null
                                : remarkCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Request updated.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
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
      ),
    );
    remarkCtrl.dispose();
  }

  CleanStatusTone _statusTone(String st) => switch (st) {
        'issued' || 'approved' => CleanStatusTone.success,
        'rejected' => CleanStatusTone.danger,
        _ => CleanStatusTone.warning,
      };

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _requests.where((req) {
      final st = (req['status'] ?? 'pending').toString();
      if (_statusFilter != 'all' && st != _statusFilter) return false;
      if (q.isEmpty) return true;
      final stu =
          '${req['students']?['pin_number'] ?? ''} ${req['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      final doc = (req['document_type'] ?? '').toString().toLowerCase();
      final purp = (req['purpose'] ?? '').toString().toLowerCase();
      return stu.contains(q) || doc.contains(q) || purp.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final showFilters = _requests.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _statusFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Bonafide, TC & Official Document Desk',
              subtitle:
                  'Process student certificate requests, loan letters, and TC clearances',
              trailing: !widget.isAdmin
                  ? CleanButton(
                      label: 'New Request',
                      icon: LucideIcons.filePlus2,
                      size: CleanButtonSize.compact,
                      onPressed: () => _requestPanel(schoolId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
                    )
                  : _error != null
                      ? CatalystErrorState(message: _error!, onRetry: _load)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showFilters) ...[
                              LayoutBuilder(
                                builder: (_, box) {
                                  final compact = box.maxWidth < 600;
                                  final search = CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint:
                                        'Search student PIN, document type, or purpose...',
                                    onChanged: (_) => setState(() {}),
                                  );
                                  final filter = CleanDropdown<String>(
                                    value: _statusFilter,
                                    height: 36,
                                    expandTrigger: compact,
                                    options: const [
                                      CleanDropdownOption(
                                          value: 'all', label: 'All Statuses'),
                                      CleanDropdownOption(
                                          value: 'pending', label: 'Pending'),
                                      CleanDropdownOption(
                                          value: 'issued', label: 'Issued'),
                                      CleanDropdownOption(
                                          value: 'rejected', label: 'Rejected'),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _statusFilter = v),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        search,
                                        const SizedBox(height: 10),
                                        filter,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      SizedBox(width: 280, child: search),
                                      const SizedBox(width: 10),
                                      SizedBox(width: 165, child: filter),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Document Requests',
                      emptyMessage:
                          'Apply for Bonafide, TC, or Study Conduct letters here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Document & Purpose',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                r['document_type']
                                    .toString()
                                    .replaceAll('_', ' ')
                                    .toUpperCase(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                'Purpose: ${r['purpose']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                r['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                r['students']?['pin_number']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, r) {
                            final st = r['status']?.toString() ?? 'pending';
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: _statusTone(st),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, r) {
                            final st = r['status']?.toString() ?? 'pending';
                            if (widget.isAdmin && st == 'pending') {
                              return Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  CleanButton(
                                    label: 'Approve & Issue',
                                    variant: CleanButtonVariant.successOutline,
                                    icon: LucideIcons.check,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _decideRequestPanel(r, 'issued'),
                                  ),
                                  CleanButton(
                                    label: 'Reject',
                                    variant:
                                        CleanButtonVariant.destructiveOutline,
                                    icon: LucideIcons.x,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _decideRequestPanel(r, 'rejected'),
                                  ),
                                ],
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, r) {
                        final st = r['status']?.toString() ?? 'pending';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${r['document_type'].toString().replaceAll('_', ' ').toUpperCase()} — ${r['students']?['pin_number'] ?? ''} ${r['students']?['profiles']?['full_name'] ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  CleanStatusBadge(
                                    label: st.toUpperCase(),
                                    tone: _statusTone(st),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Purpose: ${r['purpose']}'),
                              if (widget.isAdmin && st == 'pending') ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    CleanButton(
                                      label: 'Approve & Issue',
                                      variant:
                                          CleanButtonVariant.successOutline,
                                      icon: LucideIcons.check,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _decideRequestPanel(r, 'issued'),
                                    ),
                                    CleanButton(
                                      label: 'Reject',
                                      variant:
                                          CleanButtonVariant.destructiveOutline,
                                      icon: LucideIcons.x,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _decideRequestPanel(r, 'rejected'),
                                    ),
                                  ],
                                ),
                              ],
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
      ),
    );
  }
}

class _FeedbackSurveysTab extends ConsumerStatefulWidget {
  const _FeedbackSurveysTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_FeedbackSurveysTab> createState() =>
      _FeedbackSurveysTabState();
}

class _FeedbackSurveysTabState extends ConsumerState<_FeedbackSurveysTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _surveys = [];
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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchFeedbackSurveys(schoolId);
      if (mounted) setState(() => _surveys = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createSurveyPanel(String schoolId) async {
    final titleCtrl = TextEditingController();
    final qCtrl = TextEditingController(
      text:
          'Course clarity and teaching quality\nLab & practical usefulness\nAssessment fairness',
    );
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Feedback Survey',
      subtitle: 'Collect anonymous student & faculty ratings across prompts',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Survey Title *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: qCtrl,
            label: 'Questions (one per line, rated 1-5)',
            minLines: 4,
            maxLines: 6,
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this anonymous campus feedback survey.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = titleCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Publish Survey',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final qs = qCtrl.text
                            .split('\n')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createFeedbackSurvey(
                              schoolId: schoolId,
                              title: titleCtrl.text.trim(),
                              questions: qs,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Survey published.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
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
    titleCtrl.dispose();
    qCtrl.dispose();
  }

  Future<void> _answerSurveyPanel(Map<String, dynamic> survey) async {
    final qs = (survey['questions_json'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    final ratings = <String, int>{for (final q in qs) q: 5};
    final commentCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Anonymous Survey',
      subtitle: survey['title']?.toString() ?? '',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Your identity is cryptographically hashed; duplicate submissions are blocked while keeping feedback anonymous.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
          for (final q in qs) ...[
            Text(q, style: Theme.of(ctx).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var r = 1; r <= 5; r++)
                  CleanButton(
                    label: '$r ★',
                    size: CleanButtonSize.compact,
                    variant: (ratings[q] ?? 5) == r
                        ? CleanButtonVariant.primary
                        : CleanButtonVariant.outline,
                    onPressed: () => setD(() => ratings[q] = r),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          CatalystTextField(
            controller: commentCtrl,
            label: 'Additional Comments',
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this anonymous feedback response.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Submit Anonymously',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .submitFeedbackResponse(
                        surveyId: survey['id'].toString(),
                        answers: {
                          'ratings': ratings,
                          'comment': commentCtrl.text.trim(),
                        },
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Anonymous feedback submitted.',
                          tone: CatalystToastTone.success,
                        );
                      }
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Already submitted or failed: $e',
                          tone: CatalystToastTone.warning,
                        );
                      }
                    }
                  },
          ),
        ],
      ),
    );
    commentCtrl.dispose();
  }

  Future<void> _viewSummaryPanel(Map<String, dynamic> survey) async {
    final res = await ref
        .read(ecosystemRepositoryProvider)
        .fetchSurveyResponses(survey['id'].toString());
    if (!mounted) return;
    await showCleanSidePanel<void>(
      context: context,
      title: 'Anonymous Survey Analytics',
      subtitle: '${survey['title']} (${res.length} responses)',
      width: 500,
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
      builder: (panelCtx) => res.isEmpty
          ? const CatalystEmptyState(
              icon: LucideIcons.barChart3,
              title: 'No Responses Collected',
              message: 'Anonymous responses will appear here once submitted.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: res.map((r) {
                final ans = r['answers_json'] as Map<String, dynamic>? ?? {};
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CleanCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ratings: ${ans['ratings']}',
                          style: Theme.of(panelCtx).textTheme.bodyMedium,
                        ),
                        if ((ans['comment'] ?? '').toString().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Comment: ${ans['comment']}',
                            style: Theme.of(panelCtx).textTheme.bodySmall,
                          ),
                        ],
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
    if (q.isEmpty) return _surveys;
    return _surveys
        .where((s) => (s['title'] ?? '').toString().toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final showFilters = _surveys.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Course & Campus Feedback Surveys',
              subtitle:
                  'Launch anonymous academic & campus quality questionnaires',
              trailing: widget.isAdmin
                  ? CleanButton(
                      label: 'New Survey',
                      icon: LucideIcons.plus,
                      size: CleanButtonSize.compact,
                      onPressed: () => _createSurveyPanel(schoolId),
                    )
                  : null,
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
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
                                  width: 300,
                                  child: CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint: 'Search feedback surveys...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Feedback Surveys Active',
                      emptyMessage: 'Surveys created by School Admin appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Survey Title',
                          sortValue: (s) => (s['title'] ?? '').toString(),
                          cellBuilder: (_, s) => Text(
                            s['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Questions',
                          numeric: true,
                          cellBuilder: (_, s) {
                            final qs = (s['questions_json'] as List? ?? []);
                            return CleanStatusBadge(
                              label: '${qs.length} items',
                              tone: CleanStatusTone.neutral,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, s) => widget.isAdmin
                              ? CleanButton(
                                  label: 'View Analytics',
                                  variant: CleanButtonVariant.outline,
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _viewSummaryPanel(s),
                                )
                              : CleanButton(
                                  label: 'Fill Survey',
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _answerSurveyPanel(s),
                                ),
                        ),
                      ],
                      mobileCardBuilder: (_, s) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                s['title'].toString(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (widget.isAdmin)
                              CleanButton(
                                label: 'Analytics',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _viewSummaryPanel(s),
                              )
                            else
                              CleanButton(
                                label: 'Fill Survey',
                                size: CleanButtonSize.compact,
                                onPressed: () => _answerSurveyPanel(s),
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
      ),
    );
  }
}

class _HelpdeskTab extends ConsumerStatefulWidget {
  const _HelpdeskTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_HelpdeskTab> createState() => _HelpdeskTabState();
}

class _HelpdeskTabState extends ConsumerState<_HelpdeskTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _tickets = [];
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all';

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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchHelpdeskTickets(schoolId);
      if (mounted) setState(() => _tickets = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _newTicketPanel(String schoolId) async {
    var cat = 'academics';
    var prio = 'normal';
    final subCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Raise Support Ticket',
      subtitle: 'Log a grievance, fee inquiry, or IT issue with admin desk',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanResponsiveRow(
            breakpoint: 460,
            children: [
              CleanDropdown<String>(
                label: 'Category',
                value: cat,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(value: 'academics', label: 'Academics'),
                  CleanDropdownOption(value: 'exams', label: 'Examinations'),
                  CleanDropdownOption(
                      value: 'fees', label: 'Fees / Accounts'),
                  CleanDropdownOption(value: 'hostel', label: 'Hostel'),
                  CleanDropdownOption(value: 'transport', label: 'Transport'),
                  CleanDropdownOption(value: 'it', label: 'IT / Portal'),
                ],
                onChanged: (v) => setD(() => cat = v),
              ),
              CleanDropdown<String>(
                label: 'Priority',
                value: prio,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(value: 'low', label: 'Low'),
                  CleanDropdownOption(value: 'normal', label: 'Normal'),
                  CleanDropdownOption(value: 'high', label: 'High'),
                  CleanDropdownOption(value: 'urgent', label: 'Urgent'),
                ],
                onChanged: (v) => setD(() => prio = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: subCtrl,
            label: 'Subject *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: descCtrl,
            label: 'Description *',
            minLines: 3,
            maxLines: 5,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this ticket to the institutional helpdesk.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = subCtrl.text.trim().isNotEmpty &&
            descCtrl.text.trim().isNotEmpty &&
            confirmed &&
            !saving;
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
              label: 'Submit Ticket',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createHelpdeskTicket(
                              schoolId: schoolId,
                              category: cat,
                              subject: subCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              priority: prio,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Support ticket created.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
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
    subCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _resolveTicketPanel(Map<String, dynamic> t) async {
    final noteCtrl = TextEditingController(text: 'Resolved by Admin Desk');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Resolve Helpdesk Ticket',
      subtitle: t['subject']?.toString() ?? '',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(t['description']?.toString() ?? ''),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: noteCtrl,
            label: 'Resolution Note',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm closing this grievance ticket as resolved.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Confirm Resolve',
            variant: CleanButtonVariant.success,
            icon: LucideIcons.checkCheck,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .updateHelpdeskTicket(
                            ticketId: t['id'].toString(),
                            status: 'resolved',
                            resolutionNote: noteCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Ticket resolved.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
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
      ),
    );
    noteCtrl.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _tickets.where((t) {
      final st = (t['status'] ?? 'open').toString();
      if (_statusFilter != 'all' && st != _statusFilter) return false;
      if (q.isEmpty) return true;
      final sub = (t['subject'] ?? '').toString().toLowerCase();
      final cat = (t['category'] ?? '').toString().toLowerCase();
      final desc = (t['description'] ?? '').toString().toLowerCase();
      return sub.contains(q) || cat.contains(q) || desc.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final showFilters = _tickets.isNotEmpty ||
        _searchCtrl.text.isNotEmpty ||
        _statusFilter != 'all';

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Student & Staff Helpdesk',
              subtitle:
                  'Raise grievances, campus support tickets, and track SLA resolution',
              trailing: CleanButton(
                label: 'New Ticket',
                icon: LucideIcons.lifeBuoy,
                size: CleanButtonSize.compact,
                onPressed: () => _newTicketPanel(schoolId),
              ),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: ShadSkeleton(height: 160),
                    )
                  : _error != null
                      ? CatalystErrorState(message: _error!, onRetry: _load)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showFilters) ...[
                              LayoutBuilder(
                                builder: (_, box) {
                                  final compact = box.maxWidth < 600;
                                  final search = CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint:
                                        'Search ticket subject, category, or description...',
                                    onChanged: (_) => setState(() {}),
                                  );
                                  final filter = CleanDropdown<String>(
                                    value: _statusFilter,
                                    height: 36,
                                    expandTrigger: compact,
                                    options: const [
                                      CleanDropdownOption(
                                          value: 'all', label: 'All Tickets'),
                                      CleanDropdownOption(
                                          value: 'open', label: 'Open'),
                                      CleanDropdownOption(
                                          value: 'resolved', label: 'Resolved'),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _statusFilter = v),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        search,
                                        const SizedBox(height: 10),
                                        filter,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      SizedBox(width: 280, child: search),
                                      const SizedBox(width: 10),
                                      SizedBox(width: 155, child: filter),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Helpdesk Tickets',
                      emptyMessage:
                          'Raise a grievance or portal query and track resolution here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Ticket',
                          cellBuilder: (_, t) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                t['subject']?.toString() ?? '',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                t['description']?.toString() ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (t['resolution_note'] != null)
                                Text(
                                  'Resolution: ${t['resolution_note']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Category',
                          cellBuilder: (_, t) => CleanStatusBadge(
                            label:
                                '${t['category']} • ${t['priority']}'.toUpperCase(),
                            tone: t['priority'] == 'urgent'
                                ? CleanStatusTone.danger
                                : CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, t) => CleanStatusBadge(
                            label: t['status'].toString().toUpperCase(),
                            tone: t['status'] == 'resolved'
                                ? CleanStatusTone.success
                                : CleanStatusTone.warning,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, t) {
                            if (widget.isAdmin && t['status'] != 'resolved') {
                              return CleanButton(
                                label: 'Resolve',
                                variant: CleanButtonVariant.successOutline,
                                icon: LucideIcons.checkCheck,
                                size: CleanButtonSize.compact,
                                onPressed: () => _resolveTicketPanel(t),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, t) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${t['subject']} (${t['category']} • ${t['priority']})',
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                CleanStatusBadge(
                                  label: t['status'].toString().toUpperCase(),
                                  tone: t['status'] == 'resolved'
                                      ? CleanStatusTone.success
                                      : CleanStatusTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(t['description'].toString()),
                            if (t['resolution_note'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Resolution: ${t['resolution_note']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (widget.isAdmin && t['status'] != 'resolved') ...[
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: CleanButton(
                                  label: 'Resolve',
                                  variant: CleanButtonVariant.successOutline,
                                  icon: LucideIcons.checkCheck,
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _resolveTicketPanel(t),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExamCellTab extends ConsumerStatefulWidget {
  const _ExamCellTab({required this.isStaff, required this.isAdmin});

  final bool isStaff;
  final bool isAdmin;

  @override
  ConsumerState<_ExamCellTab> createState() => _ExamCellTabState();
}

class _ExamCellTabState extends ConsumerState<_ExamCellTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _seating = [];
  List<Map<String, dynamic>> _invigilation = [];
  List<Map<String, dynamic>> _backlogs = [];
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
      final repo = ref.read(ecosystemRepositoryProvider);
      final seat = await repo.fetchSeatingAllocations(schoolId);
      final inv = await repo.fetchInvigilationDuties(schoolId);
      final bkl = await repo.fetchBacklogRegistrations(schoolId);
      if (mounted) {
        setState(() {
          _seating = seat;
          _invigilation = inv;
          _backlogs = bkl;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assignSeatingPanel(String schoolId) async {
    final exSubs = await ref
        .read(examRepositoryProvider)
        .fetchSchoolExamSubjects(schoolId);
    final rooms = ref.read(roomsProvider).value ?? [];
    final students = ref.read(studentsListProvider).value ?? [];
    if (!mounted) return;
    if (exSubs.isEmpty || rooms.isEmpty || students.isEmpty) {
      CatalystToast.show(
        context,
        'Ensure exam subjects, rooms, and students are configured first.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    var esId = exSubs.first['id'].toString();
    var roomId = rooms.first['id'].toString();
    var stuId = students.first.id;
    final seatCtrl = TextEditingController(text: 'A-01');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Exam Hall Seat',
      subtitle: 'Map student roll/PIN to an examination hall and desk seat',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Exam Subject',
            value: esId,
            expandTrigger: true,
            options: exSubs
                .map((e) => CleanDropdownOption<String>(
                      value: e['id'].toString(),
                      label:
                          '${e['exams']?['name'] ?? ''} - ${e['subjects']?['code'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => esId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Exam Hall / Room',
            value: roomId,
            expandTrigger: true,
            options: rooms
                .map((r) => CleanDropdownOption<String>(
                      value: r['id'].toString(),
                      label: r['name'].toString(),
                    ))
                .toList(),
            onChanged: (v) => setD(() => roomId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Student',
            value: stuId,
            expandTrigger: true,
            options: students
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label:
                          '${s.pinNumber} - ${s.profiles?['full_name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => stuId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: seatCtrl,
            label: 'Seat Number *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm assigning this exam hall seat to the student.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = seatCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Save Seat',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .assignExamSeat(
                              schoolId: schoolId,
                              examSubjectId: esId,
                              roomId: roomId,
                              studentId: stuId,
                              seatNumber: seatCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Exam seat assigned.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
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
    seatCtrl.dispose();
  }

  Future<void> _assignInvigilatorPanel(String schoolId) async {
    final exSubs = await ref
        .read(examRepositoryProvider)
        .fetchSchoolExamSubjects(schoolId);
    final rooms = ref.read(roomsProvider).value ?? [];
    final faculty = ref.read(facultyListProvider).value ?? [];
    if (!mounted) return;
    if (exSubs.isEmpty || rooms.isEmpty || faculty.isEmpty) {
      CatalystToast.show(
        context,
        'Ensure exam subjects, rooms, and faculty are configured first.',
        tone: CatalystToastTone.warning,
      );
      return;
    }

    var esId = exSubs.first['id'].toString();
    var roomId = rooms.first['id'].toString();
    var facId = faculty.first.id;
    var role = 'invigilator';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Assign Invigilation Duty',
      subtitle: 'Schedule faculty hall supervision for exam sessions',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Exam Subject',
            value: esId,
            expandTrigger: true,
            options: exSubs
                .map((e) => CleanDropdownOption<String>(
                      value: e['id'].toString(),
                      label:
                          '${e['exams']?['name'] ?? ''} - ${e['subjects']?['code'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => esId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Room',
            value: roomId,
            expandTrigger: true,
            options: rooms
                .map((r) => CleanDropdownOption<String>(
                      value: r['id'].toString(),
                      label: r['name'].toString(),
                    ))
                .toList(),
            onChanged: (v) => setD(() => roomId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Faculty',
            value: facId,
            expandTrigger: true,
            options: faculty
                .map((f) => CleanDropdownOption<String>(
                      value: f.id,
                      label:
                          '${f.employeeId} - ${f.profiles?['full_name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => facId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Duty Role',
            value: role,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(
                  value: 'chief', label: 'Chief Superintendent'),
              CleanDropdownOption(value: 'invigilator', label: 'Invigilator'),
              CleanDropdownOption(value: 'reliever', label: 'Reliever'),
            ],
            onChanged: (v) => setD(() => role = v),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm assigning this faculty invigilation duty.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Assign Duty',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .assignInvigilationDuty(
                            schoolId: schoolId,
                            examSubjectId: esId,
                            roomId: roomId,
                            facultyId: facId,
                            dutyRole: role,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Invigilator assigned.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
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
      ),
    );
  }

  Future<void> _registerBacklogPanel(String schoolId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    final subjects = ref.read(subjectsProvider).value ?? [];
    final exams = await ref.read(examRepositoryProvider).fetchExams(schoolId);
    if (!mounted) return;
    if (stuId == null || subjects.isEmpty) {
      CatalystToast.show(
          context, 'Student profile or subjects not available.',
          tone: CatalystToastTone.warning);
      return;
    }

    var subId = subjects.first.id;
    var examId = exams.firstOrNull?.id ?? '';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Register Supplementary Exam',
      subtitle: 'Apply for backlog / arrear subject re-examination',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (exams.isNotEmpty) ...[
            CleanDropdown<String>(
              label: 'Exam Cycle',
              value: examId,
              expandTrigger: true,
              options: exams
                  .map((e) => CleanDropdownOption<String>(
                        value: e.id,
                        label: e.name,
                      ))
                  .toList(),
              onChanged: (v) => setD(() => examId = v),
            ),
            const SizedBox(height: 16),
          ],
          CleanDropdown<String>(
            label: 'Backlog Subject',
            value: subId,
            expandTrigger: true,
            options: subjects
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label: '${s.code} - ${s.name}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => subId = v),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this supplementary exam registration.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Apply Supplementary',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .registerBacklogExam(
                            schoolId: schoolId,
                            studentId: stuId,
                            examId: examId.isEmpty ? null : examId,
                            subjectId: subId,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Backlog registered.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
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
      ),
    );
  }

  Future<void> _confirmBacklogApprovePanel(Map<String, dynamic> b) async {
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Approve Backlog Registration',
      subtitle:
          '${b['students']?['pin_number'] ?? ''} • ${b['subjects']?['code'] ?? ''}',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Subject: ${b['subjects']?['code'] ?? ''} ${b['subjects']?['name'] ?? ''}\nCurrent Status: ${b['status']}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
          _ServiceConfirmBox(
            value: confirmed,
            enabled: !saving,
            text:
                'Confirm verifying fee payment and approving hall-ticket eligibility.',
            onChanged: (v) => setD(() => confirmed = v),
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
            label: 'Approve & Verify Fee',
            variant: CleanButtonVariant.success,
            icon: LucideIcons.check,
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .updateBacklogStatus(
                            b['id'].toString(),
                            'approved',
                            feePaid: true,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Backlog approved.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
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
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredSeating {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _seating;
    return _seating.where((s) {
      final stu =
          '${s['students']?['pin_number'] ?? ''} ${s['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      final room = (s['rooms']?['name'] ?? '').toString().toLowerCase();
      final seat = (s['seat_number'] ?? '').toString().toLowerCase();
      return stu.contains(q) || room.contains(q) || seat.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final showFilters = _seating.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleanCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              title: 'Exam Hall Seating Plan',
              subtitle:
                  'Coordinate exam room desk numbers, student seats, and invigilation duties',
              trailing: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (widget.isAdmin) ...[
                    CleanButton(
                      label: 'Assign Seat',
                      size: CleanButtonSize.compact,
                      onPressed: () => _assignSeatingPanel(schoolId),
                    ),
                    CleanButton(
                      label: 'Assign Invigilator',
                      variant: CleanButtonVariant.outline,
                      size: CleanButtonSize.compact,
                      onPressed: () => _assignInvigilatorPanel(schoolId),
                    ),
                  ],
                  if (!widget.isStaff)
                    CleanButton(
                      label: 'Apply Backlog',
                      icon: LucideIcons.fileWarning,
                      size: CleanButtonSize.compact,
                      onPressed: () => _registerBacklogPanel(schoolId),
                    ),
                ],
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
                                  width: 300,
                                  child: CleanSearchInput(
                                    height: 36,
                                    controller: _searchCtrl,
                                    hint:
                                        'Search student PIN, room, or seat...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filteredSeating,
                      embedded: true,
                      emptyTitle: 'No Seating Chart Published',
                      emptyMessage:
                          'Assigned student hall & desk numbers appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student',
                          cellBuilder: (_, s) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                s['students']?['pin_number']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, s) => Text(
                            s['exam_subjects']?['subjects']?['code']
                                    ?.toString() ??
                                '—',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Exam Hall',
                          cellBuilder: (_, s) => Text(
                              'Room ${s['rooms']?['name'] ?? '-'}'),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Seat No',
                          cellBuilder: (_, s) => CleanStatusBadge(
                            label: s['seat_number']?.toString() ?? '-',
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, s) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          '${s['students']?['pin_number'] ?? ''} ${s['students']?['profiles']?['full_name'] ?? ''} → Room ${s['rooms']?['name'] ?? '-'} Seat ${s['seat_number']} (${s['exam_subjects']?['subjects']?['code'] ?? ''})',
                        ),
                      ),
                    ),
                          ],
                        ),
            ),
            if (!_loading && _error == null) ...[
                const SizedBox(height: 16),
                CleanCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  title: 'Invigilation Duty Roster (${_invigilation.length})',
                  subtitle: 'Assigned faculty exam room duties and dates',
                  child: CatalystDataTable<Map<String, dynamic>>(
                      items: _invigilation,
                      embedded: true,
                      emptyTitle: 'No Invigilation Duties Scheduled',
                      emptyMessage: 'Assigned faculty exam room duties appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Faculty',
                          cellBuilder: (_, d) => Text(
                            d['faculty']?['profiles']?['full_name']
                                    ?.toString() ??
                                '-',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Role',
                          cellBuilder: (_, d) => CleanStatusBadge(
                            label:
                                (d['duty_role'] ?? 'invigilator')
                                    .toString()
                                    .toUpperCase(),
                            tone: CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Room',
                          cellBuilder: (_, d) =>
                              Text('Room ${d['rooms']?['name'] ?? '-'}'),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Exam Date',
                          cellBuilder: (_, d) => Text(
                            d['exam_subjects']?['exam_date']?.toString() ?? '—',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, d) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          '${d['faculty']?['profiles']?['full_name'] ?? '-'} (${d['duty_role']}) | Room ${d['rooms']?['name'] ?? '-'} | ${d['exam_subjects']?['exam_date'] ?? ''}',
                        ),
                      ),
                    ),
              ),
              const SizedBox(height: 16),
              CleanCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                title:
                    'Backlog / Supplementary Registrations (${_backlogs.length})',
                subtitle: 'Student supplementary applications and approval desk',
                child: CatalystDataTable<Map<String, dynamic>>(
                      items: _backlogs,
                      embedded: true,
                      emptyTitle: 'No Supplementary Exam Applications',
                      emptyMessage:
                          'Student backlog registrations appear here for verification.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student PIN',
                          cellBuilder: (_, b) => Text(
                            b['students']?['pin_number']?.toString() ?? '—',
                            style: catalystMonoStyle(context, fontSize: 12),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Subject',
                          cellBuilder: (_, b) => Text(
                            '${b['subjects']?['code'] ?? ''} ${b['subjects']?['name'] ?? ''}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, b) {
                            final st = b['status']?.toString() ?? 'registered';
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: st == 'approved'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, b) {
                            if (widget.isAdmin &&
                                b['status'] == 'registered') {
                              return CleanButton(
                                label: 'Approve',
                                variant: CleanButtonVariant.successOutline,
                                icon: LucideIcons.check,
                                size: CleanButtonSize.compact,
                                onPressed: () => _confirmBacklogApprovePanel(b),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, b) {
                        final st = b['status']?.toString() ?? 'registered';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${b['students']?['pin_number'] ?? ''} | ${b['subjects']?['code'] ?? ''} ${b['subjects']?['name'] ?? ''} | $st',
                                ),
                              ),
                              if (widget.isAdmin && st == 'registered') ...[
                                const SizedBox(width: 8),
                                CleanButton(
                                  label: 'Approve',
                                  variant: CleanButtonVariant.successOutline,
                                  icon: LucideIcons.check,
                                  size: CleanButtonSize.compact,
                                  onPressed: () =>
                                      _confirmBacklogApprovePanel(b),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _ServiceConfirmBox extends StatelessWidget {
  const _ServiceConfirmBox({
    required this.value,
    required this.enabled,
    required this.text,
    required this.onChanged,
    this.danger = false,
  });

  final bool value;
  final bool enabled;
  final String text;
  final ValueChanged<bool> onChanged;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Container(
      decoration: BoxDecoration(
        color: danger ? c.destructiveBg : c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: danger ? c.destructiveBorder : c.borderLight),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: CheckboxListTile(
        value: value,
        onChanged: enabled ? (v) => onChanged(v ?? false) : null,
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        contentPadding: EdgeInsets.zero,
        activeColor: danger ? c.destructive : c.primary,
        title: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
