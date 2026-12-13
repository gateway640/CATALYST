import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ecosystem_repository.dart';

/// Unified Campus Life & Library Hub:
/// Library Circulation, Student Clubs & Events, Placement Drives, Scholarships.
class CampusLibraryHubScreen extends StatefulWidget {
  const CampusLibraryHubScreen({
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
  State<CampusLibraryHubScreen> createState() => _CampusLibraryHubScreenState();
}

class _CampusLibraryHubScreenState extends State<CampusLibraryHubScreen>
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
      _LibraryTab(isStaff: widget.isStaff),
      _ClubsEventsTab(isAdmin: widget.isAdmin),
      _PlacementsTab(isAdmin: widget.isAdmin),
      _ScholarshipsTab(isAdmin: widget.isAdmin),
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
            Tab(text: 'Library & Books'),
            Tab(text: 'Clubs & Events'),
            Tab(text: 'Placement Cell'),
            Tab(text: 'Scholarships'),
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

class _LibraryTab extends ConsumerStatefulWidget {
  const _LibraryTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends ConsumerState<_LibraryTab> {
  List<Map<String, dynamic>> _books = [];
  List<Map<String, dynamic>> _issues = [];
  bool _loading = true;
  String _search = '';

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
      final b = await repo.fetchLibraryBooks(collegeId);
      final i = await repo.fetchLibraryIssues(collegeId);
      if (mounted) {
        setState(() {
          _books = b;
          _issues = i;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addBookDialog(String collegeId) async {
    final titleCtrl = TextEditingController();
    final authCtrl = TextEditingController();
    final isbnCtrl = TextEditingController();
    final shelfCtrl = TextEditingController();
    final copiesCtrl = TextEditingController(text: '5');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Add Book to Library Catalog',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(controller: titleCtrl, label: 'Book Title *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: authCtrl, label: 'Author *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: isbnCtrl, label: 'ISBN'),
          const SizedBox(height: CatalystSpacing.s8),
          Row(
            children: [
              Expanded(
                child: CatalystTextField(
                    controller: shelfCtrl, label: 'Shelf / Rack'),
              ),
              const SizedBox(width: CatalystSpacing.s8),
              Expanded(
                child: CatalystTextField(
                  controller: copiesCtrl,
                  label: 'Total Copies',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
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
          label: 'Add Book',
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty || authCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).addLibraryBook(
          collegeId: collegeId,
          title: titleCtrl.text,
          author: authCtrl.text,
          isbn: isbnCtrl.text,
          shelfCode: shelfCtrl.text,
          totalCopies: int.tryParse(copiesCtrl.text) ?? 1,
        );
    _load();
  }

  Future<void> _issueBookDialog(Map<String, dynamic> book) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (students.isEmpty) return;
    var profId = students.first.profileId;
    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Issue Book — ${book['title']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => DropdownButtonFormField<String>(
          initialValue: profId,
          decoration: const InputDecoration(labelText: 'Borrower Student'),
          items: students
              .map((s) => DropdownMenuItem(
                    value: s.profileId,
                    child: Text(
                        '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}'),
                  ))
              .toList(),
          onChanged: (v) => setD(() => profId = v ?? profId),
        ),
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Issue (14 Days)',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    try {
      await ref.read(ecosystemRepositoryProvider).issueBook(
            bookId: book['id'].toString(),
            borrowerProfileId: profId,
          );
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, '$e', tone: CatalystToastTone.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.libraryEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Library Module Disabled',
          message: 'Library catalog & circulation is disabled on your plan.',
        ),
      );
    }

    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final filteredBooks = _books.where((b) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return b['title'].toString().toLowerCase().contains(q) ||
          b['author'].toString().toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          runSpacing: CatalystSpacing.s8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Library OPAC & Circulation',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isStaff)
              CatalystButton(
                label: 'Add Book',
                icon: LucideIcons.bookPlus,
                onPressed: () => _addBookDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s12),
        CatalystTextField(
          label: 'Search Books by Title or Author',
          prefixIcon: LucideIcons.search,
          onChanged: (v) => setState(() => _search = v),
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading catalog...')
        else ...[
          if (filteredBooks.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.library,
              title: 'No books in catalog',
              message: 'Add reference textbooks and issue copies here.',
            )
          else
            ...filteredBooks.map((b) {
              final avail = (b['available_copies'] as num?)?.toInt() ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              '${b['author']} | ISBN: ${b['isbn'] ?? '-'} | Shelf: ${b['shelf_code'] ?? '-'} | Available: $avail/${b['total_copies']}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (widget.isStaff && avail > 0)
                        CatalystButton(
                          label: 'Issue',
                          size: CatalystButtonSize.compact,
                          onPressed: () => _issueBookDialog(b),
                        ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: CatalystSpacing.s20),
          Text('Borrowed Books / Circulation (${_issues.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          ..._issues.map((i) {
            final st = i['status'].toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
              child: CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${i['library_books']?['title'] ?? 'Book'} -> ${i['profiles']?['full_name'] ?? ''} | Due: ${i['due_at'].toString().split('T').first}',
                      ),
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: st.toUpperCase(),
                          tone: st == 'returned'
                              ? CatalystBadgeTone.success
                              : CatalystBadgeTone.warning,
                        ),
                        if (widget.isStaff && st != 'returned')
                          CatalystButton(
                            label: 'Return',
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              await ref
                                  .read(ecosystemRepositoryProvider)
                                  .returnBook(issueId: i['id'].toString());
                              _load();
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _ClubsEventsTab extends ConsumerStatefulWidget {
  const _ClubsEventsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_ClubsEventsTab> createState() => _ClubsEventsTabState();
}

class _ClubsEventsTabState extends ConsumerState<_ClubsEventsTab> {
  List<Map<String, dynamic>> _clubs = [];
  List<Map<String, dynamic>> _events = [];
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
      final c = await repo.fetchCampusClubs(collegeId);
      final e = await repo.fetchCampusEvents(collegeId);
      if (mounted) {
        setState(() {
          _clubs = c;
          _events = e;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _newClubDialog(String collegeId) async {
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Technical');
    final descCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Create Student Club',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(controller: nameCtrl, label: 'Club Name *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: catCtrl, label: 'Category'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: descCtrl, label: 'Description'),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Create Club',
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createCampusClub(
          collegeId: collegeId,
          name: nameCtrl.text,
          category: catCtrl.text,
          description: descCtrl.text,
        );
    _load();
  }

  Future<void> _newEventDialog(String collegeId) async {
    final titleCtrl = TextEditingController();
    final venueCtrl = TextEditingController(text: 'Main Auditorium');
    var eventType = 'hackathon';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Publish Campus Event / Fest',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(controller: titleCtrl, label: 'Event Title *'),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: eventType,
              decoration: const InputDecoration(labelText: 'Event Type'),
              items: const [
                DropdownMenuItem(value: 'hackathon', child: Text('Hackathon')),
                DropdownMenuItem(value: 'workshop', child: Text('Workshop')),
                DropdownMenuItem(value: 'seminar', child: Text('Seminar')),
                DropdownMenuItem(value: 'cultural', child: Text('Cultural Fest')),
                DropdownMenuItem(value: 'sports', child: Text('Sports Meet')),
              ],
              onChanged: (v) => setD(() => eventType = v ?? 'workshop'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: venueCtrl, label: 'Venue'),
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
          label: 'Publish Event',
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    final start = DateTime.now().add(const Duration(days: 5));
    await ref.read(ecosystemRepositoryProvider).createCampusEvent(
          collegeId: collegeId,
          title: titleCtrl.text,
          eventType: eventType,
          venue: venueCtrl.text,
          startAt: start,
          endAt: start.add(const Duration(hours: 3)),
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final uid = ref.watch(bootControllerProvider).value?.userId;

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Clubs, Hackathons & Cultural Events',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                      label: 'Add Club',
                      size: CatalystButtonSize.compact,
                      onPressed: () => _newClubDialog(collegeId)),
                  CatalystButton(
                      label: 'Add Event',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _newEventDialog(collegeId)),
                ],
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading clubs & events...')
        else ...[
          if (_clubs.isNotEmpty) ...[
            Text('Active Clubs (${_clubs.length})',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: CatalystSpacing.s8),
            Wrap(
              spacing: CatalystSpacing.s8,
              runSpacing: CatalystSpacing.s8,
              children: _clubs
                  .map((c) => Chip(
                      label: Text('${c['name']} (${c['category'] ?? ''})')))
                  .toList(),
            ),
            const SizedBox(height: CatalystSpacing.s16),
          ],
          Text('Upcoming Campus Events (${_events.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_events.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.sparkles,
              title: 'No upcoming events',
              message: 'Technical workshops, fests, and hackathons appear here.',
            )
          else
            ..._events.map((e) {
              final regs = (e['event_registrations'] as List? ?? []);
              final registered =
                  uid != null && regs.any((r) => r['profile_id'] == uid);
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              '${e['event_type'].toString().toUpperCase()} | Venue: ${e['venue'] ?? '-'} | Registrations: ${regs.length}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (registered)
                        const CatalystBadge(
                          label: 'REGISTERED',
                          tone: CatalystBadgeTone.success,
                        )
                      else
                        CatalystButton(
                          label: 'RSVP / Register',
                          size: CatalystButtonSize.compact,
                          onPressed: () async {
                            await ref
                                .read(ecosystemRepositoryProvider)
                                .registerForEvent(
                                  collegeId: collegeId,
                                  eventId: e['id'].toString(),
                                );
                            _load();
                          },
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

class _PlacementsTab extends ConsumerStatefulWidget {
  const _PlacementsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_PlacementsTab> createState() => _PlacementsTabState();
}

class _PlacementsTabState extends ConsumerState<_PlacementsTab> {
  List<Map<String, dynamic>> _drives = [];
  String? _studentId;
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
      _studentId = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentIdForCurrentUser();
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchPlacementDrives(collegeId);
      if (mounted) setState(() => _drives = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDrive(String collegeId) async {
    final compCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final pkgCtrl = TextEditingController(text: '8.5 LPA');
    final cgpaCtrl = TextEditingController(text: '6.5');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Post Campus Placement Drive',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(controller: compCtrl, label: 'Company Name *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: roleCtrl, label: 'Job Role *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: pkgCtrl, label: 'Package (CTC / LPA)'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(
              controller: cgpaCtrl,
              label: 'Minimum CGPA Cutoff',
              keyboardType: TextInputType.number),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Publish Drive',
          onPressed: () {
            if (compCtrl.text.trim().isEmpty || roleCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createPlacementDrive(
          collegeId: collegeId,
          companyName: compCtrl.text,
          roleTitle: roleCtrl.text,
          packageLpa: pkgCtrl.text,
          minCgpa: double.tryParse(cgpaCtrl.text) ?? 6.0,
          driveDate: DateTime.now().add(const Duration(days: 10)),
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.placementsEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Placements Module Disabled',
          message: 'Training & Placement portal is disabled on your plan.',
        ),
      );
    }

    final collegeId = ref.watch(collegeIdProvider) ?? '';
    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Training & Placement Cell',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              CatalystButton(
                label: 'Post Drive',
                icon: LucideIcons.briefcase,
                onPressed: () => _createDrive(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading campus drives...')
        else if (_drives.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.briefcase,
            title: 'No active placement drives',
            message: 'Campus hiring schedules and eligibility drives appear here.',
          )
        else
          ..._drives.map((d) {
            final apps = (d['placement_applications'] as List? ?? []);
            final myApp = _studentId != null
                ? apps.where((a) => a['student_id'] == _studentId).firstOrNull
                : null;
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
                          '${d['company_name']} — ${d['role_title']} (${d['package_lpa'] ?? ''})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Min CGPA: ${d['min_cgpa']} | Drive Date: ${d['drive_date']} | Applicants: ${apps.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (_studentId != null)
                      myApp != null
                          ? CatalystBadge(
                              label: myApp['status'].toString().toUpperCase(),
                              tone: myApp['status'] == 'selected'
                                  ? CatalystBadgeTone.success
                                  : CatalystBadgeTone.accent,
                            )
                          : CatalystButton(
                              label: 'Apply Drive',
                              size: CatalystButtonSize.compact,
                              onPressed: () async {
                                await ref
                                    .read(ecosystemRepositoryProvider)
                                    .applyPlacementDrive(
                                      collegeId: collegeId,
                                      driveId: d['id'].toString(),
                                      studentId: _studentId!,
                                    );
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

class _ScholarshipsTab extends ConsumerStatefulWidget {
  const _ScholarshipsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_ScholarshipsTab> createState() => _ScholarshipsTabState();
}

class _ScholarshipsTabState extends ConsumerState<_ScholarshipsTab> {
  List<Map<String, dynamic>> _items = [];
  String? _studentId;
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
      _studentId = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentIdForCurrentUser();
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchScholarships(collegeId);
      if (mounted) setState(() => _items = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDialog(String collegeId) async {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController(text: '25000');
    final eligCtrl = TextEditingController();
    var provider = 'institutional';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Publish Scholarship Scheme',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(controller: nameCtrl, label: 'Scholarship Name *'),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: provider,
              decoration: const InputDecoration(labelText: 'Provider'),
              items: const [
                DropdownMenuItem(
                    value: 'institutional', child: Text('Institutional Grant')),
                DropdownMenuItem(
                    value: 'government', child: Text('Government / NSP')),
                DropdownMenuItem(value: 'merit', child: Text('Merit Award')),
                DropdownMenuItem(value: 'alumni', child: Text('Alumni Fund')),
              ],
              onChanged: (v) => setD(() => provider = v ?? 'institutional'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: amtCtrl,
                label: 'Amount (INR)',
                keyboardType: TextInputType.number),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: eligCtrl, label: 'Eligibility'),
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
          label: 'Publish',
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createScholarship(
          collegeId: collegeId,
          name: nameCtrl.text,
          provider: provider,
          amount: double.tryParse(amtCtrl.text) ?? 15000,
          eligibility: eligCtrl.text,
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
            Text('Scholarships & Financial Aid',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              CatalystButton(
                label: 'Add Scholarship',
                icon: LucideIcons.award,
                onPressed: () => _createDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading scholarships...')
        else if (_items.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.award,
            title: 'No scholarships open',
            message: 'Merit grants and government aid portals appear here.',
          )
        else
          ..._items.map((s) {
            final apps = (s['scholarship_applications'] as List? ?? []);
            final myApp = _studentId != null
                ? apps.where((a) => a['student_id'] == _studentId).firstOrNull
                : null;
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: CatalystCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${s['name']} (INR ${s['amount']})',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                '${s['provider']} | ${s['eligibility_criteria'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (_studentId != null)
                          myApp != null
                              ? CatalystBadge(
                                  label: myApp['status']
                                      .toString()
                                      .toUpperCase(),
                                  tone: myApp['status'] == 'approved' ||
                                          myApp['status'] == 'disbursed'
                                      ? CatalystBadgeTone.success
                                      : CatalystBadgeTone.accent,
                                )
                              : CatalystButton(
                                  label: 'Apply',
                                  size: CatalystButtonSize.compact,
                                  onPressed: () async {
                                    final stmtCtrl = TextEditingController();
                                    final ok = await showCatalystDialog<bool>(
                                      context: context,
                                      title: 'Apply — ${s['name']}',
                                      content: CatalystTextField(
                                        controller: stmtCtrl,
                                        label: 'Statement of Need / Merit *',
                                        maxLines: 3,
                                      ),
                                      actions: [
                                        CatalystButton(
                                          label: 'Cancel',
                                          variant: CatalystButtonVariant.ghost,
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                        ),
                                        CatalystButton(
                                          label: 'Submit',
                                          onPressed: () {
                                            if (stmtCtrl.text.trim().isEmpty) {
                                              return;
                                            }
                                            Navigator.pop(context, true);
                                          },
                                        ),
                                      ],
                                    );
                                    if (ok != true) return;
                                    await ref
                                        .read(ecosystemRepositoryProvider)
                                        .applyScholarship(
                                          collegeId: collegeId,
                                          scholarshipId: s['id'].toString(),
                                          studentId: _studentId!,
                                          statement: stmtCtrl.text,
                                        );
                                    _load();
                                  },
                                ),
                      ],
                    ),
                    if (widget.isAdmin && apps.isNotEmpty) ...[
                      const Divider(height: CatalystSpacing.s16),
                      ...apps.map((a) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${a['students']?['pin_number'] ?? ''} ${a['students']?['profiles']?['full_name'] ?? ''} — ${a['statement']}',
                                ),
                              ),
                              if (a['status'] == 'submitted')
                                CatalystButton(
                                  label: 'Approve',
                                  size: CatalystButtonSize.compact,
                                  onPressed: () async {
                                    await ref
                                        .read(ecosystemRepositoryProvider)
                                        .decideScholarshipApplication(
                                          appId: a['id'].toString(),
                                          status: 'approved',
                                        );
                                    _load();
                                  },
                                )
                              else
                                CatalystBadge(
                                    label: a['status'].toString().toUpperCase()),
                            ],
                          )),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
