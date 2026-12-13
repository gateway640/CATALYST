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
    final c = context.clean;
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
              Tab(text: 'Library & Books'),
              Tab(text: 'Clubs & Events'),
              Tab(text: 'Placement Cell'),
              Tab(text: 'Scholarships'),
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

class _LibraryTab extends ConsumerStatefulWidget {
  const _LibraryTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends ConsumerState<_LibraryTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _books = [];
  List<Map<String, dynamic>> _issues = [];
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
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
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addBookPanel(String collegeId) async {
    final titleCtrl = TextEditingController();
    final authCtrl = TextEditingController();
    final isbnCtrl = TextEditingController();
    final shelfCtrl = TextEditingController();
    final copiesCtrl = TextEditingController(text: '5');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Book to Library Catalog',
      subtitle: 'Register textbooks or reference volumes in campus OPAC',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Book Title *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: authCtrl,
            label: 'Author *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: isbnCtrl, label: 'ISBN'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CatalystTextField(
                  controller: shelfCtrl,
                  label: 'Shelf / Rack',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CatalystTextField(
                  controller: copiesCtrl,
                  label: 'Total Copies',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm adding this title and inventory count to OPAC.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = titleCtrl.text.trim().isNotEmpty &&
            authCtrl.text.trim().isNotEmpty &&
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
              label: 'Add Book',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .addLibraryBook(
                              collegeId: collegeId,
                              title: titleCtrl.text.trim(),
                              author: authCtrl.text.trim(),
                              isbn: isbnCtrl.text.trim(),
                              shelfCode: shelfCtrl.text.trim(),
                              totalCopies: int.tryParse(copiesCtrl.text) ?? 1,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Book added to catalog.',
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
    authCtrl.dispose();
    isbnCtrl.dispose();
    shelfCtrl.dispose();
    copiesCtrl.dispose();
  }

  Future<void> _issueBookPanel(Map<String, dynamic> book) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (students.isEmpty) {
      CatalystToast.show(context, 'No students available to issue.',
          tone: CatalystToastTone.warning);
      return;
    }
    var profId = students.first.profileId;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Issue Book',
      subtitle: book['title']?.toString() ?? '',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Borrower Student',
            value: profId,
            expandTrigger: true,
            options: students
                .map((s) => CleanDropdownOption<String>(
                      value: s.profileId,
                      label:
                          '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => profId = v),
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm issuing this book for a standard 14-day loan period.',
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
            label: 'Issue (14 Days)',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref.read(ecosystemRepositoryProvider).issueBook(
                            bookId: book['id'].toString(),
                            borrowerProfileId: profId,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Book issued.',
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

  Future<void> _returnBookPanel(Map<String, dynamic> issue) async {
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Confirm Book Return',
      subtitle: issue['library_books']?['title']?.toString() ?? 'Book',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Borrower: ${issue['profiles']?['full_name'] ?? '—'}',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Due Date: ${issue['due_at'].toString().split('T').first}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm checking this book copy back into library stock.',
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
            label: 'Mark Returned',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .returnBook(issueId: issue['id'].toString());
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Book returned.',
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

  List<Map<String, dynamic>> get _filteredBooks {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _books;
    return _books.where((b) {
      final title = (b['title'] ?? '').toString().toLowerCase();
      final auth = (b['author'] ?? '').toString().toLowerCase();
      final isbn = (b['isbn'] ?? '').toString().toLowerCase();
      return title.contains(q) || auth.contains(q) || isbn.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.libraryEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CleanCard(
          padding: EdgeInsets.all(20),
          child: CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Library Module Disabled',
            message: 'Library catalog & circulation is disabled on your plan.',
          ),
        ),
      );
    }

    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final showFilters = _books.isNotEmpty || _searchCtrl.text.isNotEmpty;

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
              title: 'Library Book Catalog (OPAC)',
              subtitle:
                  'Search book inventory, track shelf codes, and issue copies',
              trailing: widget.isStaff
                  ? CleanButton(
                      label: 'Add Book',
                      icon: LucideIcons.bookPlus,
                      size: CleanButtonSize.compact,
                      onPressed: () => _addBookPanel(collegeId),
                    )
                  : null,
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
                                        'Search books by title, author, or ISBN...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filteredBooks,
                      embedded: true,
                      emptyTitle: 'No Books in Catalog',
                      emptyMessage:
                          'Add reference textbooks and issue copies here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Title & Author',
                          sortValue: (b) => (b['title'] ?? '').toString(),
                          cellBuilder: (_, b) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                b['title'].toString(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                b['author']?.toString() ?? '—',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'ISBN & Shelf',
                          cellBuilder: (_, b) => Text(
                            'ISBN: ${b['isbn'] ?? '-'}  •  Rack: ${b['shelf_code'] ?? '-'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Available',
                          numeric: true,
                          cellBuilder: (_, b) {
                            final avail =
                                (b['available_copies'] as num?)?.toInt() ?? 0;
                            return CleanStatusBadge(
                              label: '$avail / ${b['total_copies']}',
                              tone: avail > 0
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.danger,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, b) {
                            final avail =
                                (b['available_copies'] as num?)?.toInt() ?? 0;
                            if (widget.isStaff && avail > 0) {
                              return CleanButton(
                                label: 'Issue',
                                size: CleanButtonSize.compact,
                                onPressed: () => _issueBookPanel(b),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, b) {
                        final avail =
                            (b['available_copies'] as num?)?.toInt() ?? 0;
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      b['title'].toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${b['author']} • ISBN: ${b['isbn'] ?? '-'} • Shelf: ${b['shelf_code'] ?? '-'} • $avail/${b['total_copies']} left',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.isStaff && avail > 0) ...[
                                const SizedBox(width: 8),
                                CleanButton(
                                  label: 'Issue',
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _issueBookPanel(b),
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
              if (!_loading && _error == null) ...[
                const SizedBox(height: 16),
                CleanCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  title: 'Borrowed Books / Circulation (${_issues.length})',
                  subtitle: 'Active loans and returned copy audit trail',
                  child: CatalystDataTable<Map<String, dynamic>>(
                      items: _issues,
                      embedded: true,
                      emptyTitle: 'No Active Circulation Records',
                      emptyMessage: 'Issued library books will appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Book',
                          cellBuilder: (_, i) => Text(
                            i['library_books']?['title']?.toString() ?? 'Book',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Borrower',
                          cellBuilder: (_, i) =>
                              Text(i['profiles']?['full_name']?.toString() ?? '—'),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Due Date',
                          cellBuilder: (_, i) => Text(
                            i['due_at'].toString().split('T').first,
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, i) {
                            final st = i['status'].toString();
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: st == 'returned'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, i) {
                            final st = i['status'].toString();
                            if (widget.isStaff && st != 'returned') {
                              return CleanButton(
                                label: 'Return',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _returnBookPanel(i),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, i) {
                        final st = i['status'].toString();
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${i['library_books']?['title'] ?? 'Book'} → ${i['profiles']?['full_name'] ?? ''} | Due: ${i['due_at'].toString().split('T').first}',
                                ),
                              ),
                              const SizedBox(width: 8),
                              CleanStatusBadge(
                                label: st.toUpperCase(),
                                tone: st == 'returned'
                                    ? CleanStatusTone.success
                                    : CleanStatusTone.warning,
                              ),
                              if (widget.isStaff && st != 'returned') ...[
                                const SizedBox(width: 8),
                                CleanButton(
                                  label: 'Return',
                                  variant: CleanButtonVariant.outline,
                                  size: CleanButtonSize.compact,
                                  onPressed: () => _returnBookPanel(i),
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

class _ClubsEventsTab extends ConsumerStatefulWidget {
  const _ClubsEventsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_ClubsEventsTab> createState() => _ClubsEventsTabState();
}

class _ClubsEventsTabState extends ConsumerState<_ClubsEventsTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _clubs = [];
  List<Map<String, dynamic>> _events = [];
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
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
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _newClubPanel(String collegeId) async {
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Technical');
    final descCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Create Student Club',
      subtitle: 'Register an official campus technical or cultural chapter',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Club Name *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: catCtrl, label: 'Category'),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: descCtrl,
            label: 'Description',
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm creating this student club.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = nameCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Create Club',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createCampusClub(
                              collegeId: collegeId,
                              name: nameCtrl.text.trim(),
                              category: catCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Club created.',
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
    nameCtrl.dispose();
    catCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _newEventPanel(String collegeId) async {
    final titleCtrl = TextEditingController();
    final venueCtrl = TextEditingController(text: 'Main Auditorium');
    var eventType = 'hackathon';
    var startAt = DateTime.now().add(const Duration(days: 5));
    var confirmed = false;
    var saving = false;

    String fmtStart(DateTime d) {
      final iso = d.toIso8601String();
      return '${iso.split('T').first} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Campus Event',
      subtitle: 'Schedule a workshop, hackathon, seminar, or campus fest',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Event Title *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Event Type',
            value: eventType,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'hackathon', label: 'Hackathon'),
              CleanDropdownOption(value: 'workshop', label: 'Workshop'),
              CleanDropdownOption(value: 'seminar', label: 'Seminar'),
              CleanDropdownOption(value: 'cultural', label: 'Cultural Fest'),
              CleanDropdownOption(value: 'sports', label: 'Sports Meet'),
            ],
            onChanged: (v) => setD(() => eventType = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: venueCtrl, label: 'Venue'),
          const SizedBox(height: 16),
          Text(
            'Event Start Date & Time',
            style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                  color: ctx.clean.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 6),
          CleanButton(
            label: fmtStart(startAt),
            icon: LucideIcons.calendarClock,
            variant: CleanButtonVariant.outline,
            fullWidth: true,
            onPressed: () async {
              final picked = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: startAt,
                title: 'Event Start Schedule',
                subtitle: 'Choose event start date and time',
                includeTime: true,
                applyLabel: 'Set Event Time',
              );
              if (picked != null) setD(() => startAt = picked);
            },
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this event and opening campus RSVPs.',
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
              label: 'Publish Event',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createCampusEvent(
                              collegeId: collegeId,
                              title: titleCtrl.text.trim(),
                              eventType: eventType,
                              venue: venueCtrl.text.trim(),
                              startAt: startAt,
                              endAt: startAt.add(const Duration(hours: 3)),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Event published.',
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
    venueCtrl.dispose();
  }

  Future<void> _confirmRsvpPanel(String collegeId, Map<String, dynamic> e) async {
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Confirm Event RSVP',
      subtitle: e['title']?.toString() ?? '',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              '${e['event_type'].toString().toUpperCase()}  •  Venue: ${e['venue'] ?? '-'}',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm registering your participation for this campus event.',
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
            label: 'Confirm RSVP',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .registerForEvent(
                            collegeId: collegeId,
                            eventId: e['id'].toString(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Event registration confirmed.',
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

  List<Map<String, dynamic>> get _filteredEvents {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _events;
    return _events.where((e) {
      final t = (e['title'] ?? '').toString().toLowerCase();
      final v = (e['venue'] ?? '').toString().toLowerCase();
      final type = (e['event_type'] ?? '').toString().toLowerCase();
      return t.contains(q) || v.contains(q) || type.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final uid = ref.watch(bootControllerProvider).value?.userId;
    final showFilters = _events.isNotEmpty || _searchCtrl.text.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loading)
              const Column(
                children: [
                  CleanCard(
                    padding: EdgeInsets.all(16),
                    child: ShadSkeleton(height: 110),
                  ),
                  SizedBox(height: 16),
                  CleanCard(
                    padding: EdgeInsets.all(16),
                    child: ShadSkeleton(height: 240),
                  ),
                ],
              )
            else if (_error != null)
              CatalystErrorState(message: _error!, onRetry: _load)
            else ...[
              if (_clubs.isNotEmpty) ...[
                CleanCard(
                  padding: const EdgeInsets.all(16),
                  title: 'Active Student Clubs (${_clubs.length})',
                  subtitle: 'Registered campus societies and technical chapters',
                  trailing: widget.isAdmin
                      ? CleanButton(
                          label: 'Add Club',
                          size: CleanButtonSize.compact,
                          variant: CleanButtonVariant.outline,
                          onPressed: () => _newClubPanel(collegeId),
                        )
                      : null,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _clubs
                        .map((c) => CleanStatusBadge(
                              label: '${c['name']} (${c['category'] ?? ''})',
                              tone: CleanStatusTone.neutral,
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              CleanCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                title: 'Campus Events & Hackathons',
                subtitle:
                    'Technical workshops, cultural fests, sports meets, and student RSVPs',
                trailing: widget.isAdmin
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_clubs.isEmpty)
                            CleanButton(
                              label: 'Add Club',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
                              onPressed: () => _newClubPanel(collegeId),
                            ),
                          CleanButton(
                            label: 'Add Event',
                            icon: LucideIcons.plus,
                            size: CleanButtonSize.compact,
                            onPressed: () => _newEventPanel(collegeId),
                          ),
                        ],
                      )
                    : null,
                child: Column(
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
                            hint: 'Search events by title, type, or venue...',
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    CatalystDataTable<Map<String, dynamic>>(
                      items: _filteredEvents,
                      embedded: true,
                      emptyTitle: 'No Upcoming Events',
                      emptyMessage:
                          'Technical workshops, fests, and hackathons appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Event Title',
                          sortValue: (e) => (e['title'] ?? '').toString(),
                          cellBuilder: (_, e) => Text(
                            e['title'].toString(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Type',
                          cellBuilder: (_, e) => CleanStatusBadge(
                            label: e['event_type'].toString().toUpperCase(),
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Venue',
                          cellBuilder: (_, e) =>
                              Text(e['venue']?.toString() ?? '—'),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'RSVPs',
                          numeric: true,
                          cellBuilder: (_, e) {
                            final regs =
                                (e['event_registrations'] as List? ?? []);
                            return Text(
                              '${regs.length}',
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, e) {
                            final regs =
                                (e['event_registrations'] as List? ?? []);
                            final registered = uid != null &&
                                regs.any((r) => r['profile_id'] == uid);
                            if (registered) {
                              return const CleanStatusBadge(
                                label: 'REGISTERED',
                                tone: CleanStatusTone.success,
                              );
                            }
                            return CleanButton(
                              label: 'RSVP / Register',
                              size: CleanButtonSize.compact,
                              onPressed: () => _confirmRsvpPanel(collegeId, e),
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, e) {
                        final regs = (e['event_registrations'] as List? ?? []);
                        final registered = uid != null &&
                            regs.any((r) => r['profile_id'] == uid);
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e['title'].toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${e['event_type'].toString().toUpperCase()} • Venue: ${e['venue'] ?? '-'} • RSVPs: ${regs.length}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (registered)
                                const CleanStatusBadge(
                                  label: 'REGISTERED',
                                  tone: CleanStatusTone.success,
                                )
                              else
                                CleanButton(
                                  label: 'RSVP',
                                  size: CleanButtonSize.compact,
                                  onPressed: () =>
                                      _confirmRsvpPanel(collegeId, e),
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
          ],
        ),
      ),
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
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _drives = [];
  String? _studentId;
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _studentId = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentIdForCurrentUser();
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchPlacementDrives(collegeId);
      if (mounted) setState(() => _drives = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDrivePanel(String collegeId) async {
    final compCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final pkgCtrl = TextEditingController(text: '8.5 LPA');
    final cgpaCtrl = TextEditingController(text: '6.5');
    var driveDate = DateTime.now().add(const Duration(days: 10));
    var confirmed = false;
    var saving = false;

    String fmtDate(DateTime d) => d.toIso8601String().split('T').first;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Post Campus Placement Drive',
      subtitle: 'Publish recruiting company eligibility criteria & drive schedule',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: compCtrl,
            label: 'Company Name *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: roleCtrl,
            label: 'Job Role *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CatalystTextField(
                  controller: pkgCtrl,
                  label: 'Package (CTC / LPA)',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CatalystTextField(
                  controller: cgpaCtrl,
                  label: 'Minimum CGPA Cutoff',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Campus Drive Date',
            style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                  color: ctx.clean.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 6),
          CleanButton(
            label: fmtDate(driveDate),
            icon: LucideIcons.calendar,
            variant: CleanButtonVariant.outline,
            fullWidth: true,
            onPressed: () async {
              final picked = await showCleanDateTimePanel(
                context: ctx,
                initialDateTime: driveDate,
                title: 'Select Drive Date',
                subtitle: 'Choose scheduled campus recruitment date',
                includeTime: false,
                applyLabel: 'Set Drive Date',
              );
              if (picked != null) setD(() => driveDate = picked);
            },
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this placement drive for eligible students.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = compCtrl.text.trim().isNotEmpty &&
            roleCtrl.text.trim().isNotEmpty &&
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
              label: 'Publish Drive',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createPlacementDrive(
                              collegeId: collegeId,
                              companyName: compCtrl.text.trim(),
                              roleTitle: roleCtrl.text.trim(),
                              packageLpa: pkgCtrl.text.trim(),
                              minCgpa: double.tryParse(cgpaCtrl.text) ?? 6.0,
                              driveDate: driveDate,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Placement drive posted.',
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
    compCtrl.dispose();
    roleCtrl.dispose();
    pkgCtrl.dispose();
    cgpaCtrl.dispose();
  }

  Future<void> _confirmApplyPanel(
      String collegeId, Map<String, dynamic> d) async {
    if (_studentId == null) return;
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Apply to Placement Drive',
      subtitle: '${d['company_name']} — ${d['role_title']}',
      width: 420,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Package: ${d['package_lpa'] ?? '-'}  •  Min CGPA: ${d['min_cgpa']}  •  Drive Date: ${d['drive_date']}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting your placement profile for this drive.',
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
            label: 'Confirm Application',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .applyPlacementDrive(
                            collegeId: collegeId,
                            driveId: d['id'].toString(),
                            studentId: _studentId!,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Applied to placement drive.',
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

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _drives;
    return _drives.where((d) {
      final comp = (d['company_name'] ?? '').toString().toLowerCase();
      final role = (d['role_title'] ?? '').toString().toLowerCase();
      return comp.contains(q) || role.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.placementsEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CleanCard(
          padding: EdgeInsets.all(20),
          child: CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Placements Module Disabled',
            message: 'Training & Placement portal is disabled on your plan.',
          ),
        ),
      );
    }

    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final showFilters = _drives.isNotEmpty || _searchCtrl.text.isNotEmpty;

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
              title: 'Training & Placement Cell',
              subtitle:
                  'Campus hiring schedules, eligibility cutoffs, and student drives',
              trailing: widget.isAdmin
                  ? CleanButton(
                      label: 'Post Drive',
                      icon: LucideIcons.briefcase,
                      size: CleanButtonSize.compact,
                      onPressed: () => _createDrivePanel(collegeId),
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
                                    hint:
                                        'Search recruiting company or role...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Active Placement Drives',
                      emptyMessage:
                          'Campus hiring schedules and eligibility drives appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Company & Role',
                          sortValue: (d) =>
                              (d['company_name'] ?? '').toString(),
                          cellBuilder: (_, d) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                d['company_name']?.toString() ?? '',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${d['role_title']}  •  ${d['package_lpa'] ?? ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Cutoff CGPA',
                          numeric: true,
                          cellBuilder: (_, d) => Text(
                            '${d['min_cgpa']}',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Drive Date',
                          cellBuilder: (_, d) => Text(
                            d['drive_date']?.toString() ?? '—',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Applicants',
                          numeric: true,
                          cellBuilder: (_, d) {
                            final apps =
                                (d['placement_applications'] as List? ?? []);
                            return Text(
                              '${apps.length}',
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            );
                          },
                        ),
                        if (_studentId != null)
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'Application',
                            cellBuilder: (_, d) {
                              final apps =
                                  (d['placement_applications'] as List? ?? []);
                              final myApp = apps
                                  .where((a) => a['student_id'] == _studentId)
                                  .firstOrNull;
                              if (myApp != null) {
                                return CleanStatusBadge(
                                  label:
                                      myApp['status'].toString().toUpperCase(),
                                  tone: myApp['status'] == 'selected'
                                      ? CleanStatusTone.success
                                      : CleanStatusTone.blue,
                                );
                              }
                              return CleanButton(
                                label: 'Apply Drive',
                                size: CleanButtonSize.compact,
                                onPressed: () =>
                                    _confirmApplyPanel(collegeId, d),
                              );
                            },
                          ),
                      ],
                      mobileCardBuilder: (_, d) {
                        final apps =
                            (d['placement_applications'] as List? ?? []);
                        final myApp = _studentId != null
                            ? apps
                                .where((a) => a['student_id'] == _studentId)
                                .firstOrNull
                            : null;
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${d['company_name']} — ${d['role_title']} (${d['package_lpa'] ?? ''})',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Min CGPA: ${d['min_cgpa']} • Drive: ${d['drive_date']} • Applicants: ${apps.length}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (_studentId != null) ...[
                                const SizedBox(width: 8),
                                if (myApp != null)
                                  CleanStatusBadge(
                                    label: myApp['status']
                                        .toString()
                                        .toUpperCase(),
                                    tone: myApp['status'] == 'selected'
                                        ? CleanStatusTone.success
                                        : CleanStatusTone.blue,
                                  )
                                else
                                  CleanButton(
                                    label: 'Apply Drive',
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _confirmApplyPanel(collegeId, d),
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

class _ScholarshipsTab extends ConsumerStatefulWidget {
  const _ScholarshipsTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_ScholarshipsTab> createState() => _ScholarshipsTabState();
}

class _ScholarshipsTabState extends ConsumerState<_ScholarshipsTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _items = [];
  String? _studentId;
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
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _studentId = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentIdForCurrentUser();
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchScholarships(collegeId);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createPanel(String collegeId) async {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController(text: '25000');
    final eligCtrl = TextEditingController();
    var provider = 'institutional';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Publish Scholarship Scheme',
      subtitle: 'Configure merit grants, NSP aid, or alumni endowment awards',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Scholarship Name *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Funding Provider',
            value: provider,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(
                  value: 'institutional', label: 'Institutional Grant'),
              CleanDropdownOption(
                  value: 'government', label: 'Government / NSP'),
              CleanDropdownOption(value: 'merit', label: 'Merit Award'),
              CleanDropdownOption(value: 'alumni', label: 'Alumni Fund'),
            ],
            onChanged: (v) => setD(() => provider = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: amtCtrl,
            label: 'Grant Amount (INR)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: eligCtrl,
            label: 'Eligibility Criteria',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this scholarship scheme for students.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = nameCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Publish',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createScholarship(
                              collegeId: collegeId,
                              name: nameCtrl.text.trim(),
                              provider: provider,
                              amount: double.tryParse(amtCtrl.text) ?? 15000,
                              eligibility: eligCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Scholarship published.',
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
    nameCtrl.dispose();
    amtCtrl.dispose();
    eligCtrl.dispose();
  }

  Future<void> _applyPanel(String collegeId, Map<String, dynamic> s) async {
    if (_studentId == null) return;
    final stmtCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Apply for Scholarship',
      subtitle: '${s['name']} (INR ${s['amount']})',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: stmtCtrl,
            label: 'Statement of Need / Merit *',
            minLines: 3,
            maxLines: 5,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _LibraryConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this scholarship application for review.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = stmtCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Submit Application',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .applyScholarship(
                              collegeId: collegeId,
                              scholarshipId: s['id'].toString(),
                              studentId: _studentId!,
                              statement: stmtCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Application submitted.',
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
    stmtCtrl.dispose();
  }

  Future<void> _reviewApplicationsPanel(Map<String, dynamic> s) async {
    final apps = (s['scholarship_applications'] as List? ?? []);
    String? approvingId;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Scholarship Applications',
      subtitle: '${s['name']} (${apps.length} applications)',
      width: 520,
      builder: (ctx, setD) {
        if (apps.isEmpty) {
          return const CatalystEmptyState(
            icon: LucideIcons.inbox,
            title: 'No Applications Yet',
            message: 'Student applications for this grant appear here.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: apps.map((a) {
            final appId = a['id'].toString();
            final st = a['status'].toString();
            final isSaving = approvingId == appId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CleanCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${a['students']?['pin_number'] ?? ''} ${a['students']?['profiles']?['full_name'] ?? ''}',
                            style: Theme.of(ctx).textTheme.titleSmall,
                          ),
                        ),
                        CleanStatusBadge(
                          label: st.toUpperCase(),
                          tone: st == 'approved' || st == 'disbursed'
                              ? CleanStatusTone.success
                              : CleanStatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      a['statement']?.toString() ?? '',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    if (st == 'submitted') ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: CleanButton(
                          label: 'Approve Award',
                          size: CleanButtonSize.compact,
                          isLoading: isSaving,
                          onPressed: approvingId != null
                              ? null
                              : () async {
                                  setD(() => approvingId = appId);
                                  try {
                                    await ref
                                        .read(ecosystemRepositoryProvider)
                                        .decideScholarshipApplication(
                                          appId: appId,
                                          status: 'approved',
                                        );
                                    a['status'] = 'approved';
                                    setD(() => approvingId = null);
                                    if (mounted) {
                                      CatalystToast.show(
                                        context,
                                        'Scholarship approved.',
                                        tone: CatalystToastTone.success,
                                      );
                                    }
                                    _load();
                                  } catch (e) {
                                    setD(() => approvingId = null);
                                    if (mounted) {
                                      CatalystToast.show(context, '$e',
                                          tone: CatalystToastTone.danger);
                                    }
                                  }
                                },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
      footerBuilder: (ctx, _) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Close',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((s) {
      final name = (s['name'] ?? '').toString().toLowerCase();
      final prov = (s['provider'] ?? '').toString().toLowerCase();
      return name.contains(q) || prov.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collegeId = ref.watch(collegeIdProvider) ?? '';
    final showFilters = _items.isNotEmpty || _searchCtrl.text.isNotEmpty;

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
              title: 'Scholarships & Financial Aid',
              subtitle:
                  'Merit grants, government portals, and student aid schemes',
              trailing: widget.isAdmin
                  ? CleanButton(
                      label: 'Add Scholarship',
                      icon: LucideIcons.award,
                      size: CleanButtonSize.compact,
                      onPressed: () => _createPanel(collegeId),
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
                                    hint:
                                        'Search scholarship title or funding provider...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filtered,
                      embedded: true,
                      emptyTitle: 'No Scholarships Open',
                      emptyMessage:
                          'Merit grants and government aid portals appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Scholarship Scheme',
                          sortValue: (s) => (s['name'] ?? '').toString(),
                          cellBuilder: (_, s) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s['name'].toString(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                s['eligibility_criteria']?.toString() ?? '—',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Provider',
                          cellBuilder: (_, s) => CleanStatusBadge(
                            label: (s['provider'] ?? 'grant')
                                .toString()
                                .toUpperCase(),
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Amount',
                          numeric: true,
                          cellBuilder: (_, s) => Text(
                            'INR ${s['amount']}',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Applications',
                          cellBuilder: (_, s) {
                            final apps =
                                (s['scholarship_applications'] as List? ?? []);
                            if (widget.isAdmin) {
                              return CleanButton(
                                label: 'Review (${apps.length})',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _reviewApplicationsPanel(s),
                              );
                            }
                            final myApp = _studentId != null
                                ? apps
                                    .where((a) => a['student_id'] == _studentId)
                                    .firstOrNull
                                : null;
                            if (_studentId == null) {
                              return Text('${apps.length} total');
                            }
                            if (myApp != null) {
                              return CleanStatusBadge(
                                label: myApp['status'].toString().toUpperCase(),
                                tone: myApp['status'] == 'approved' ||
                                        myApp['status'] == 'disbursed'
                                    ? CleanStatusTone.success
                                    : CleanStatusTone.blue,
                              );
                            }
                            return CleanButton(
                              label: 'Apply',
                              size: CleanButtonSize.compact,
                              onPressed: () => _applyPanel(collegeId, s),
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, s) {
                        final apps =
                            (s['scholarship_applications'] as List? ?? []);
                        final myApp = _studentId != null
                            ? apps
                                .where((a) => a['student_id'] == _studentId)
                                .firstOrNull
                            : null;
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s['name']} (INR ${s['amount']})',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s['provider']} • ${s['eligibility_criteria'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (widget.isAdmin)
                                    CleanButton(
                                      label: 'Review (${apps.length})',
                                      variant: CleanButtonVariant.outline,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _reviewApplicationsPanel(s),
                                    )
                                  else if (_studentId != null)
                                    myApp != null
                                        ? CleanStatusBadge(
                                            label: myApp['status']
                                                .toString()
                                                .toUpperCase(),
                                            tone: myApp['status'] == 'approved' ||
                                                    myApp['status'] ==
                                                        'disbursed'
                                                ? CleanStatusTone.success
                                                : CleanStatusTone.blue,
                                          )
                                        : CleanButton(
                                            label: 'Apply',
                                            size: CleanButtonSize.compact,
                                            onPressed: () =>
                                                _applyPanel(collegeId, s),
                                          ),
                                ],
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
      ),
    );
  }
}

class _LibraryConfirmBox extends StatelessWidget {
  const _LibraryConfirmBox({
    required this.value,
    required this.enabled,
    required this.text,
    required this.onChanged,
  });

  final bool value;
  final bool enabled;
  final String text;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: c.borderLight),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: CheckboxListTile(
        value: value,
        onChanged: enabled ? (v) => onChanged(v ?? false) : null,
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        contentPadding: EdgeInsets.zero,
        activeColor: c.primary,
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
