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
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Document Requests'),
            Tab(text: 'Feedback Surveys'),
            Tab(text: 'Grievance Helpdesk'),
            Tab(text: 'Exam Seating & Backlogs'),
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

class _DocumentRequestsTab extends ConsumerStatefulWidget {
  const _DocumentRequestsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_DocumentRequestsTab> createState() =>
      _DocumentRequestsTabState();
}

class _DocumentRequestsTabState extends ConsumerState<_DocumentRequestsTab> {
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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchDocumentRequests(collegeId);
      if (mounted) setState(() => _requests = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestDialog(String collegeId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var docType = 'bonafide';
    final purposeCtrl = TextEditingController();
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Request Official Document / Certificate',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: docType,
              decoration: const InputDecoration(labelText: 'Document Type'),
              items: const [
                DropdownMenuItem(
                    value: 'bonafide', child: Text('Bonafide Certificate')),
                DropdownMenuItem(
                    value: 'transfer_certificate',
                    child: Text('Transfer Certificate (TC)')),
                DropdownMenuItem(
                    value: 'study_conduct',
                    child: Text('Study & Conduct Certificate')),
                DropdownMenuItem(
                    value: 'fee_structure',
                    child: Text('Bank Loan Fee Structure')),
                DropdownMenuItem(
                    value: 'custodian', child: Text('Custodian Certificate')),
                DropdownMenuItem(
                    value: 'migration', child: Text('Migration Certificate')),
              ],
              onChanged: (v) => setD(() => docType = v ?? 'bonafide'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
              controller: purposeCtrl,
              label: 'Purpose *',
              hint: 'e.g. Education loan / Passport verification',
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Submit Request',
          onPressed: () {
            if (purposeCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createDocumentRequest(
          collegeId: collegeId,
          studentId: stuId,
          documentType: docType,
          purpose: purposeCtrl.text,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Bonafide, TC & Official Document Desk',
                style: Theme.of(context).textTheme.headlineSmall),
            if (!widget.isAdmin)
              CatalystButton(
                label: 'New Request',
                icon: LucideIcons.filePlus2,
                onPressed: () => _requestDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading document requests...')
        else if (_requests.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.fileBadge,
            title: 'No document requests',
            message: 'Apply for Bonafide, TC, or Study Conduct letters here.',
          )
        else
          ..._requests.map((req) {
            final st = req['status']?.toString() ?? 'pending';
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
                          '${req['document_type'].toString().replaceAll('_', ' ').toUpperCase()} — ${req['students']?['pin_number'] ?? ''} ${req['students']?['profiles']?['full_name'] ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text('Purpose: ${req['purpose']}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: st.toUpperCase(),
                          tone: st == 'issued' || st == 'approved'
                              ? CatalystBadgeTone.success
                              : st == 'rejected'
                                  ? CatalystBadgeTone.danger
                                  : CatalystBadgeTone.warning,
                        ),
                        if (widget.isAdmin && st == 'pending') ...[
                          CatalystButton(
                            label: 'Approve & Issue',
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(ecosystemRepositoryProvider)
                                  .decideDocumentRequest(
                                    requestId: req['id'].toString(),
                                    status: 'issued',
                                    remark: 'Verified & issued by admin office.',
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
                                  .read(ecosystemRepositoryProvider)
                                  .decideDocumentRequest(
                                    requestId: req['id'].toString(),
                                    status: 'rejected',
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

class _FeedbackSurveysTab extends ConsumerStatefulWidget {
  const _FeedbackSurveysTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_FeedbackSurveysTab> createState() =>
      _FeedbackSurveysTabState();
}

class _FeedbackSurveysTabState extends ConsumerState<_FeedbackSurveysTab> {
  List<Map<String, dynamic>> _surveys = [];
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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchFeedbackSurveys(collegeId);
      if (mounted) setState(() => _surveys = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createSurveyDialog(String collegeId) async {
    final titleCtrl = TextEditingController();
    final qCtrl = TextEditingController(
      text: 'Course clarity and teaching quality\nLab & practical usefulness\nAssessment fairness',
    );
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Publish Anonymous Feedback Survey',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(controller: titleCtrl, label: 'Survey Title *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(
            controller: qCtrl,
            label: 'Questions (one per line, rated 1-5)',
            maxLines: 4,
          ),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Publish Survey',
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    final qs = qCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    await ref.read(ecosystemRepositoryProvider).createFeedbackSurvey(
          collegeId: collegeId,
          title: titleCtrl.text,
          questions: qs,
        );
    _load();
  }

  Future<void> _answerSurvey(Map<String, dynamic> survey) async {
    final qs = (survey['questions_json'] as List? ?? []).map((e) => e.toString()).toList();
    final ratings = <String, int>{for (final q in qs) q: 5};
    final commentCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Anonymous Survey — ${survey['title']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                  'Your identity is cryptographically hashed; duplicate submissions are blocked while keeping feedback anonymous.'),
              const SizedBox(height: CatalystSpacing.s12),
              for (final q in qs) ...[
                Text(q, style: Theme.of(context).textTheme.titleSmall),
                Slider(
                  value: (ratings[q] ?? 5).toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: '${ratings[q]} / 5',
                  onChanged: (v) => setD(() => ratings[q] = v.round()),
                ),
              ],
              CatalystTextField(
                  controller: commentCtrl, label: 'Additional Comments', maxLines: 2),
            ],
          ),
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Submit Anonymously',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    try {
      await ref.read(ecosystemRepositoryProvider).submitFeedbackResponse(
            surveyId: survey['id'].toString(),
            answers: {
              'ratings': ratings,
              'comment': commentCtrl.text.trim(),
            },
          );
      if (mounted) {
        CatalystToast.show(context, 'Anonymous feedback submitted.',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Already submitted or failed: $e',
            tone: CatalystToastTone.warning);
      }
    }
  }

  Future<void> _viewSummary(Map<String, dynamic> survey) async {
    final res = await ref
        .read(ecosystemRepositoryProvider)
        .fetchSurveyResponses(survey['id'].toString());
    if (!mounted) return;
    await showCatalystDialog<void>(
      context: context,
      title: 'Anonymous Responses (${res.length}) — ${survey['title']}',
      content: res.isEmpty
          ? const Text('No responses collected yet.')
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: res.map((r) {
                  final ans = r['answers_json'] as Map<String, dynamic>? ?? {};
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                    child: Text(
                      'Ratings: ${ans['ratings']} | Comment: ${ans['comment'] ?? '-'}',
                    ),
                  );
                }).toList(),
              ),
            ),
      actions: [
        CatalystButton(label: 'Close', onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Course & Campus Feedback Surveys',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              CatalystButton(
                label: 'New Survey',
                icon: LucideIcons.plus,
                onPressed: () => _createSurveyDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading feedback surveys...')
        else if (_surveys.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.messageSquareHeart,
            title: 'No feedback surveys active',
            message: 'Surveys created by College Admin appear here.',
          )
        else
          ..._surveys.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(s['title'].toString(),
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      if (widget.isAdmin)
                        CatalystButton(
                          label: 'View Analytics',
                          size: CatalystButtonSize.compact,
                          onPressed: () => _viewSummary(s),
                        )
                      else
                        CatalystButton(
                          label: 'Fill Survey',
                          size: CatalystButtonSize.compact,
                          onPressed: () => _answerSurvey(s),
                        ),
                    ],
                  ),
                ),
              )),
      ],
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
  List<Map<String, dynamic>> _tickets = [];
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
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchHelpdeskTickets(collegeId);
      if (mounted) setState(() => _tickets = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _newTicket(String collegeId) async {
    var cat = 'academics';
    var prio = 'normal';
    final subCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Raise Grievance / Support Ticket',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: cat,
              decoration: const InputDecoration(labelText: 'Category'),
              items: const [
                DropdownMenuItem(value: 'academics', child: Text('Academics')),
                DropdownMenuItem(value: 'exams', child: Text('Examinations')),
                DropdownMenuItem(value: 'fees', child: Text('Fees / Accounts')),
                DropdownMenuItem(value: 'hostel', child: Text('Hostel')),
                DropdownMenuItem(value: 'transport', child: Text('Transport')),
                DropdownMenuItem(value: 'it', child: Text('IT / Portal')),
              ],
              onChanged: (v) => setD(() => cat = v ?? 'academics'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: prio,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: const [
                DropdownMenuItem(value: 'low', child: Text('Low')),
                DropdownMenuItem(value: 'normal', child: Text('Normal')),
                DropdownMenuItem(value: 'high', child: Text('High')),
                DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
              ],
              onChanged: (v) => setD(() => prio = v ?? 'normal'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: subCtrl, label: 'Subject *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: descCtrl, label: 'Description *', maxLines: 3),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Submit Ticket',
          onPressed: () {
            if (subCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createHelpdeskTicket(
          collegeId: collegeId,
          category: cat,
          subject: subCtrl.text,
          description: descCtrl.text,
          priority: prio,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Student & Staff Helpdesk',
                style: Theme.of(context).textTheme.headlineSmall),
            CatalystButton(
              label: 'New Ticket',
              icon: LucideIcons.lifeBuoy,
              onPressed: () => _newTicket(collegeId),
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading tickets...')
        else if (_tickets.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.lifeBuoy,
            title: 'No helpdesk tickets',
            message: 'Raise a grievance or portal query and track resolution here.',
          )
        else
          ..._tickets.map((t) => Padding(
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
                            '${t['subject']} (${t['category']} | ${t['priority']})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(t['description'].toString(),
                              style: Theme.of(context).textTheme.bodySmall),
                          if (t['resolution_note'] != null)
                            Text('Resolution: ${t['resolution_note']}',
                                style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      Wrap(
                        spacing: CatalystSpacing.s8,
                        children: [
                          CatalystBadge(
                            label: t['status'].toString().toUpperCase(),
                            tone: t['status'] == 'resolved'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.warning,
                          ),
                          if (widget.isAdmin && t['status'] != 'resolved')
                            CatalystButton(
                              label: 'Resolve',
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                await ref
                                    .read(ecosystemRepositoryProvider)
                                    .updateHelpdeskTicket(
                                      ticketId: t['id'].toString(),
                                      status: 'resolved',
                                      resolutionNote: 'Resolved by Admin Desk',
                                    );
                                _load();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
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
  List<Map<String, dynamic>> _seating = [];
  List<Map<String, dynamic>> _invigilation = [];
  List<Map<String, dynamic>> _backlogs = [];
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
      final repo = ref.read(ecosystemRepositoryProvider);
      final seat = await repo.fetchSeatingAllocations(collegeId);
      final inv = await repo.fetchInvigilationDuties(collegeId);
      final bkl = await repo.fetchBacklogRegistrations(collegeId);
      if (mounted) {
        setState(() {
          _seating = seat;
          _invigilation = inv;
          _backlogs = bkl;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assignSeatingDialog(String collegeId) async {
    final exSubs =
        await ref.read(examRepositoryProvider).fetchCollegeExamSubjects(collegeId);
    final rooms = ref.read(roomsProvider).value ?? [];
    final students = ref.read(studentsListProvider).value ?? [];
    if (!mounted || exSubs.isEmpty || rooms.isEmpty || students.isEmpty) return;

    var esId = exSubs.first['id'].toString();
    var roomId = rooms.first['id'].toString();
    var stuId = students.first.id;
    final seatCtrl = TextEditingController(text: 'A-01');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Assign Exam Hall Seat',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: esId,
              decoration: const InputDecoration(labelText: 'Exam Subject'),
              items: exSubs
                  .map((e) => DropdownMenuItem(
                        value: e['id'].toString(),
                        child: Text(
                            '${e['exams']?['name'] ?? ''} - ${e['subjects']?['code'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => esId = v ?? esId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: roomId,
              decoration: const InputDecoration(labelText: 'Exam Hall / Room'),
              items: rooms
                  .map((r) => DropdownMenuItem(
                        value: r['id'].toString(),
                        child: Text(r['name'].toString()),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => roomId = v ?? roomId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: stuId,
              decoration: const InputDecoration(labelText: 'Student'),
              items: students
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.pinNumber} - ${s.profiles?['full_name'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => stuId = v ?? stuId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: seatCtrl, label: 'Seat Number *'),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Save Seat',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).assignExamSeat(
          collegeId: collegeId,
          examSubjectId: esId,
          roomId: roomId,
          studentId: stuId,
          seatNumber: seatCtrl.text,
        );
    _load();
  }

  Future<void> _assignInvigilatorDialog(String collegeId) async {
    final exSubs =
        await ref.read(examRepositoryProvider).fetchCollegeExamSubjects(collegeId);
    final rooms = ref.read(roomsProvider).value ?? [];
    final faculty = ref.read(facultyListProvider).value ?? [];
    if (!mounted || exSubs.isEmpty || rooms.isEmpty || faculty.isEmpty) return;
    var esId = exSubs.first['id'].toString();
    var roomId = rooms.first['id'].toString();
    var facId = faculty.first.id;
    var role = 'invigilator';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Assign Invigilation Duty',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: esId,
              decoration: const InputDecoration(labelText: 'Exam Subject'),
              items: exSubs
                  .map((e) => DropdownMenuItem(
                        value: e['id'].toString(),
                        child: Text(
                            '${e['exams']?['name'] ?? ''} - ${e['subjects']?['code'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => esId = v ?? esId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: roomId,
              decoration: const InputDecoration(labelText: 'Room'),
              items: rooms
                  .map((r) => DropdownMenuItem(
                        value: r['id'].toString(),
                        child: Text(r['name'].toString()),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => roomId = v ?? roomId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: facId,
              decoration: const InputDecoration(labelText: 'Faculty'),
              items: faculty
                  .map((f) => DropdownMenuItem(
                        value: f.id,
                        child: Text(
                            '${f.employeeId} - ${f.profiles?['full_name'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => facId = v ?? facId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(labelText: 'Duty Role'),
              items: const [
                DropdownMenuItem(value: 'chief', child: Text('Chief Superintendent')),
                DropdownMenuItem(value: 'invigilator', child: Text('Invigilator')),
                DropdownMenuItem(value: 'reliever', child: Text('Reliever')),
              ],
              onChanged: (v) => setD(() => role = v ?? 'invigilator'),
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Assign Duty',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).assignInvigilationDuty(
          collegeId: collegeId,
          examSubjectId: esId,
          roomId: roomId,
          facultyId: facId,
          dutyRole: role,
        );
    _load();
  }

  Future<void> _registerBacklogDialog(String collegeId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    final subjects = ref.read(subjectsProvider).value ?? [];
    final exams = await ref.read(examRepositoryProvider).fetchExams(collegeId);
    if (!mounted || stuId == null || subjects.isEmpty) return;

    var subId = subjects.first.id;
    String? examId = exams.firstOrNull?.id;
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Register Backlog / Supplementary Exam',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exams.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: examId,
                decoration: const InputDecoration(labelText: 'Exam Cycle'),
                items: exams
                    .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
                    .toList(),
                onChanged: (v) => setD(() => examId = v),
              ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: subId,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: subjects
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.code} - ${s.name}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => subId = v ?? subId),
            ),
          ],
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Apply Supplementary',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).registerBacklogExam(
          collegeId: collegeId,
          studentId: stuId,
          examId: examId,
          subjectId: subId,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Exam Seating, Invigilation & Backlogs',
                style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              spacing: CatalystSpacing.s8,
              children: [
                if (widget.isAdmin) ...[
                  CatalystButton(
                    label: 'Assign Seat',
                    size: CatalystButtonSize.compact,
                    onPressed: () => _assignSeatingDialog(collegeId),
                  ),
                  CatalystButton(
                    label: 'Assign Invigilator',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    onPressed: () => _assignInvigilatorDialog(collegeId),
                  ),
                ],
                if (!widget.isStaff)
                  CatalystButton(
                    label: 'Apply Backlog',
                    icon: LucideIcons.fileWarning,
                    size: CatalystButtonSize.compact,
                    onPressed: () => _registerBacklogDialog(collegeId),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading exam cell schedules...')
        else ...[
          Text('Seating Plan Allocations (${_seating.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_seating.isEmpty)
            const Text('No seating chart published yet.')
          else
            ..._seating.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                  child: CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s12),
                    child: Text(
                      '${s['students']?['pin_number'] ?? ''} ${s['students']?['profiles']?['full_name'] ?? ''}  ->  Room ${s['rooms']?['name'] ?? '-'}  Seat ${s['seat_number']}  (${s['exam_subjects']?['subjects']?['code'] ?? ''})',
                    ),
                  ),
                )),
          const SizedBox(height: CatalystSpacing.s16),
          Text('Invigilation Duty Roster (${_invigilation.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_invigilation.isEmpty)
            const Text('No invigilation duties scheduled yet.')
          else
            ..._invigilation.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                  child: CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s12),
                    child: Text(
                      '${d['faculty']?['profiles']?['full_name'] ?? '-'} (${d['duty_role']})  |  Room ${d['rooms']?['name'] ?? '-'}  |  ${d['exam_subjects']?['exam_date'] ?? ''}',
                    ),
                  ),
                )),
          const SizedBox(height: CatalystSpacing.s16),
          Text('Backlog / Supplementary Registrations (${_backlogs.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_backlogs.isEmpty)
            const Text('No supplementary exam applications.')
          else
            ..._backlogs.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                  child: CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${b['students']?['pin_number'] ?? ''} | ${b['subjects']?['code'] ?? ''} ${b['subjects']?['name'] ?? ''} | Status: ${b['status']}',
                          ),
                        ),
                        if (widget.isAdmin && b['status'] == 'registered')
                          CatalystButton(
                            label: 'Approve',
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(ecosystemRepositoryProvider)
                                  .updateBacklogStatus(
                                      b['id'].toString(), 'approved',
                                      feePaid: true);
                              _load();
                            },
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
