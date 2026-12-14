import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ecosystem_repository.dart';

/// Unified Hostel & Live Transport Tracking Hub.
class HostelTransportHubScreen extends StatefulWidget {
  const HostelTransportHubScreen({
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
  State<HostelTransportHubScreen> createState() =>
      _HostelTransportHubScreenState();
}

class _HostelTransportHubScreenState extends State<HostelTransportHubScreen>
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
      _HostelMessTab(isAdmin: widget.isAdmin),
      _GatePassTab(isStaff: widget.isStaff),
      _HostelFeedbackTab(isAdmin: widget.isAdmin),
      _LiveTransportTab(isStaff: widget.isStaff, isAdmin: widget.isAdmin),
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
              Tab(text: 'Hostel & Mess'),
              Tab(text: 'Gate Pass (QR)'),
              Tab(text: 'Hostel Feedback'),
              Tab(text: 'Live Bus Tracking'),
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

class _HostelMessTab extends ConsumerStatefulWidget {
  const _HostelMessTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_HostelMessTab> createState() => _HostelMessTabState();
}

class _HostelMessTabState extends ConsumerState<_HostelMessTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _hostels = [];
  List<Map<String, dynamic>> _allocations = [];
  List<Map<String, dynamic>> _mess = [];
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
      final h = await repo.fetchHostels(schoolId);
      final a = await repo.fetchHostelAllocations(schoolId);
      final m = await repo.fetchMessMenus(schoolId);
      if (mounted) {
        setState(() {
          _hostels = h;
          _allocations = a;
          _mess = m;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createHostelPanel(String schoolId) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final wardenCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var gender = 'boys';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Hostel Block',
      subtitle: 'Register a residential hostel block and warden contact',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: nameCtrl,
            label: 'Hostel Name *',
            hint: 'e.g., Vivekananda Boys Hostel',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CleanResponsiveRow(
            breakpoint: 460,
            children: [
              CatalystTextField(
                controller: codeCtrl,
                label: 'Block Code *',
                hint: 'e.g., BH1',
                onChanged: (_) => setD(() {}),
              ),
              CleanDropdown<String>(
                label: 'Block Type',
                value: gender,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(value: 'boys', label: 'Boys Hostel'),
                  CleanDropdownOption(value: 'girls', label: 'Girls Hostel'),
                  CleanDropdownOption(value: 'coed', label: 'Co-Ed Block'),
                ],
                onChanged: (v) => setD(() => gender = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: wardenCtrl, label: 'Warden Name'),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: phoneCtrl,
            label: 'Warden Phone',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm creating this hostel block for the campus.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = nameCtrl.text.trim().isNotEmpty &&
            codeCtrl.text.trim().isNotEmpty &&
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
              label: 'Save Hostel',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createHostel(
                              schoolId: schoolId,
                              name: nameCtrl.text.trim(),
                              code: codeCtrl.text.trim(),
                              genderType: gender,
                              wardenName: wardenCtrl.text.trim(),
                              wardenPhone: phoneCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Hostel block added.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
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
    codeCtrl.dispose();
    wardenCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _addRoomPanel(String schoolId) async {
    if (_hostels.isEmpty) {
      CatalystToast.show(context, 'Add a hostel block first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var hostelId = _hostels.first['id'].toString();
    final roomCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '4500');
    var roomType = 'non_ac';
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add Hostel Room',
      subtitle: 'Create a room inventory unit with monthly fee rate',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Hostel Block',
            value: hostelId,
            expandTrigger: true,
            options: _hostels
                .map((h) => CleanDropdownOption<String>(
                      value: h['id'].toString(),
                      label: h['name'].toString(),
                    ))
                .toList(),
            onChanged: (v) => setD(() => hostelId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: roomCtrl,
            label: 'Room Number *',
            hint: 'e.g., 101',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CleanResponsiveRow(
            breakpoint: 460,
            children: [
              CleanDropdown<String>(
                label: 'Room Category',
                value: roomType,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(value: 'non_ac', label: 'Non-AC'),
                  CleanDropdownOption(value: 'ac', label: 'AC Room'),
                  CleanDropdownOption(value: 'single', label: 'Single Room'),
                  CleanDropdownOption(value: 'dorm', label: 'Dormitory'),
                ],
                onChanged: (v) => setD(() => roomType = v),
              ),
              CatalystTextField(
                controller: feeCtrl,
                label: 'Monthly Fee (INR)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm adding this room to the selected hostel block.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = roomCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Add Room',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createHostelRoom(
                              schoolId: schoolId,
                              hostelId: hostelId,
                              roomNumber: roomCtrl.text.trim(),
                              roomType: roomType,
                              monthlyFee: double.tryParse(feeCtrl.text) ?? 4500,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Hostel room added.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    roomCtrl.dispose();
    feeCtrl.dispose();
  }

  Future<void> _allocatePanel(String schoolId) async {
    final rooms = <Map<String, dynamic>>[
      for (final h in _hostels)
        for (final r in (h['hostel_rooms'] as List? ?? []))
          {
            ...Map<String, dynamic>.from(r as Map),
            'hostel_name': h['name'],
          },
    ];
    final students = ref.read(studentsListProvider).value ?? [];
    if (rooms.isEmpty || students.isEmpty) {
      CatalystToast.show(context, 'Create hostel rooms and students first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var room = rooms.first;
    var stuId = students.first.id;
    final bedCtrl = TextEditingController(text: 'Bed-A');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Allocate Hostel Bed',
      subtitle: 'Assign a student resident to a hostel room and bed',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Student Resident',
            value: stuId,
            expandTrigger: true,
            options: students
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label:
                          '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => stuId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Hostel Room',
            value: room['id'].toString(),
            expandTrigger: true,
            options: rooms
                .map((r) => CleanDropdownOption<String>(
                      value: r['id'].toString(),
                      label:
                          '${r['hostel_name']} - Room ${r['room_number']}',
                    ))
                .toList(),
            onChanged: (v) => setD(() {
              room = rooms.firstWhere((e) => e['id'].toString() == v);
            }),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: bedCtrl, label: 'Bed Code'),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm allocating this bed and activating resident billing.',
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
            label: 'Allocate Bed',
            isLoading: saving,
            onPressed: (!confirmed || saving)
                ? null
                : () async {
                    setD(() => saving = true);
                    try {
                      await ref
                          .read(ecosystemRepositoryProvider)
                          .allocateHostelRoom(
                            schoolId: schoolId,
                            hostelId: room['hostel_id'].toString(),
                            roomId: room['id'].toString(),
                            studentId: stuId,
                            bedNo: bedCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Bed allocated.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(context, e.toString(),
                            tone: CatalystToastTone.danger);
                      }
                    }
                  },
          ),
        ],
      ),
    );
    bedCtrl.dispose();
  }

  Future<void> _editMessPanel(String schoolId) async {
    var dow = DateTime.now().weekday;
    var meal = 'breakfast';
    final itemsCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '07:30 AM - 09:00 AM');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Update Weekly Mess Menu',
      subtitle: 'Set daily meal items and dining hall serving windows',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanResponsiveRow(
            breakpoint: 460,
            children: [
              CleanDropdown<int>(
                label: 'Day of Week',
                value: dow,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(value: 1, label: 'Monday'),
                  CleanDropdownOption(value: 2, label: 'Tuesday'),
                  CleanDropdownOption(value: 3, label: 'Wednesday'),
                  CleanDropdownOption(value: 4, label: 'Thursday'),
                  CleanDropdownOption(value: 5, label: 'Friday'),
                  CleanDropdownOption(value: 6, label: 'Saturday'),
                  CleanDropdownOption(value: 7, label: 'Sunday'),
                ],
                onChanged: (v) => setD(() => dow = v),
              ),
              CleanDropdown<String>(
                label: 'Meal Slot',
                value: meal,
                expandTrigger: true,
                options: const [
                  CleanDropdownOption(
                      value: 'breakfast', label: 'Breakfast'),
                  CleanDropdownOption(value: 'lunch', label: 'Lunch'),
                  CleanDropdownOption(
                      value: 'snacks', label: 'Evening Snacks'),
                  CleanDropdownOption(value: 'dinner', label: 'Dinner'),
                ],
                onChanged: (v) => setD(() => meal = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: itemsCtrl,
            label: 'Menu Items *',
            hint: 'Idli, Sambar, Chutney, Boiled Egg / Tea',
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(controller: timeCtrl, label: 'Mess Timings'),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this updated weekly mess schedule.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = itemsCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Save Menu',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .upsertMessMenu(
                              schoolId: schoolId,
                              dayOfWeek: dow,
                              mealType: meal,
                              menuItems: itemsCtrl.text.trim(),
                              timings: timeCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Mess menu updated.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    itemsCtrl.dispose();
    timeCtrl.dispose();
  }

  List<Map<String, dynamic>> get _filteredAllocations {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _allocations;
    return _allocations.where((a) {
      final stu =
          '${a['students']?['pin_number'] ?? ''} ${a['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      final hostel = (a['hostels']?['name'] ?? '').toString().toLowerCase();
      final room =
          (a['hostel_rooms']?['room_number'] ?? '').toString().toLowerCase();
      return stu.contains(q) || hostel.contains(q) || room.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.hostelEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CleanCard(
          padding: EdgeInsets.all(20),
          child: CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Hostel Module Disabled',
            message: 'Hostel management is disabled on your subscription plan.',
          ),
        ),
      );
    }

    final schoolId = ref.watch(schoolIdProvider) ?? '';
    const days = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun'
    };

    final showFilters =
        _allocations.isNotEmpty || _searchCtrl.text.isNotEmpty;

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
              title: 'Hostel Accommodation & Allocations',
              subtitle:
                  'Residential blocks, room/bed allotments, and warden contacts',
              trailing: widget.isAdmin
                  ? Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        CleanButton(
                          label: 'Add Hostel',
                          icon: LucideIcons.building,
                          size: CleanButtonSize.compact,
                          onPressed: () => _createHostelPanel(schoolId),
                        ),
                        CleanButton(
                          label: 'Add Room',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _addRoomPanel(schoolId),
                        ),
                        CleanButton(
                          label: 'Allocate Bed',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _allocatePanel(schoolId),
                        ),
                        CleanButton(
                          label: 'Set Mess Menu',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _editMessPanel(schoolId),
                        ),
                      ],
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
                                        'Search PIN, resident, hostel, or room...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filteredAllocations,
                      embedded: true,
                      emptyTitle: 'No Room Allocations Yet',
                      emptyMessage:
                          'Allocate hostel rooms and beds to students to see them here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student',
                          cellBuilder: (_, a) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                a['students']?['profiles']?['full_name']
                                        ?.toString() ??
                                    '—',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                a['students']?['pin_number']?.toString() ?? '',
                                style: catalystMonoStyle(context, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Hostel & Room',
                          cellBuilder: (_, a) => Text(
                            '${a['hostels']?['name'] ?? '—'}  •  Room ${a['hostel_rooms']?['room_number'] ?? '-'}',
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Bed',
                          cellBuilder: (_, a) => CleanStatusBadge(
                            label: a['bed_no']?.toString() ?? 'Bed',
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Warden',
                          cellBuilder: (_, a) => Text(
                            '${a['hostels']?['warden_name'] ?? '-'} ${a['hostels']?['warden_phone'] ?? ''}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, a) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${a['students']?['pin_number'] ?? ''} ${a['students']?['profiles']?['full_name'] ?? ''}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${a['hostels']?['name'] ?? ''} - Room ${a['hostel_rooms']?['room_number'] ?? ''} (${a['bed_no'] ?? '-'})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Warden: ${a['hostels']?['warden_name'] ?? '-'} ${a['hostels']?['warden_phone'] ?? ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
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
                  title: 'Weekly Hostel Mess Menu',
                  subtitle:
                      'Published breakfast, lunch, evening snack, and dinner schedule',
                  child: CatalystDataTable<Map<String, dynamic>>(
                      items: _mess,
                      embedded: true,
                      emptyTitle: 'No Mess Menu Published',
                      emptyMessage:
                          'Weekly mess schedule has not been published yet.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Day',
                          cellBuilder: (_, m) => Text(
                            days[m['day_of_week']] ?? 'Day',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Meal',
                          cellBuilder: (_, m) => CleanStatusBadge(
                            label: m['meal_type'].toString().toUpperCase(),
                            tone: CleanStatusTone.neutral,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Timings',
                          cellBuilder: (_, m) =>
                              Text(m['timings']?.toString() ?? '—'),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Menu Items',
                          cellBuilder: (_, m) => ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Text(m['menu_items']?.toString() ?? '—'),
                          ),
                        ),
                      ],
                      mobileCardBuilder: (_, m) => Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${days[m['day_of_week']] ?? 'Day'} • ${m['meal_type'].toString().toUpperCase()}',
                                  style:
                                      Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  m['timings']?.toString() ?? '',
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(m['menu_items']?.toString() ?? ''),
                          ],
                        ),
                      ),
                    ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _GatePassTab extends ConsumerStatefulWidget {
  const _GatePassTab({required this.isStaff});

  final bool isStaff;

  @override
  ConsumerState<_GatePassTab> createState() => _GatePassTabState();
}

class _GatePassTabState extends ConsumerState<_GatePassTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _passes = [];
  RealtimeChannel? _channel;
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
    _channel?.unsubscribe();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _listenRealtime(String schoolId) {
    _channel?.unsubscribe();
    _channel = Supabase.instance.client
        .channel('public:hostel_gate_passes:$schoolId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'hostel_gate_passes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'school_id',
            value: schoolId,
          ),
          callback: (_) => _load(),
        )
        .subscribe();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _listenRealtime(schoolId);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchHostelGatePasses(schoolId);
      if (mounted) setState(() => _passes = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _applyPassPanel(String schoolId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var type = 'day_outing';
    final destCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final hrsCtrl = TextEditingController(text: '4');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Request Hostel Gate Pass',
      subtitle: 'Apply for an outing, medical, or home visit QR pass',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Pass Type',
            value: type,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'day_outing', label: 'Day Outing'),
              CleanDropdownOption(value: 'home_visit', label: 'Home Visit'),
              CleanDropdownOption(value: 'medical', label: 'Medical Visit'),
              CleanDropdownOption(value: 'emergency', label: 'Emergency'),
            ],
            onChanged: (v) => setD(() => type = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: destCtrl,
            label: 'Destination *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: reasonCtrl,
            label: 'Reason *',
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: hrsCtrl,
            label: 'Expected Duration (Hours)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm gate pass details and submit for warden approval.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = destCtrl.text.trim().isNotEmpty &&
            reasonCtrl.text.trim().isNotEmpty &&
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
              label: 'Submit Pass',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final now = DateTime.now();
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .requestHostelGatePass(
                              schoolId: schoolId,
                              studentId: stuId,
                              passType: type,
                              destination: destCtrl.text.trim(),
                              reason: reasonCtrl.text.trim(),
                              departureAt: now,
                              expectedReturnAt: now.add(
                                Duration(
                                    hours: int.tryParse(hrsCtrl.text) ?? 4),
                              ),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Gate pass requested.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    destCtrl.dispose();
    reasonCtrl.dispose();
    hrsCtrl.dispose();
  }

  Future<void> _showQrPanel(Map<String, dynamic> p) async {
    await showCleanSidePanel<void>(
      context: context,
      title: 'Hostel Security Gate Pass',
      subtitle:
          '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}',
      width: 400,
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
      builder: (panelCtx) => Column(
        children: [
          CleanCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                QrImageView(
                  data: 'CATALYST_PASS:${p['qr_token']}',
                  size: 200,
                ),
                const SizedBox(height: 12),
                SelectableText(
                  'Token: ${p['qr_token']}',
                  style: catalystMonoStyle(panelCtx, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPassDecision(
    Map<String, dynamic> p,
    String targetStatus,
  ) async {
    final isReject = targetStatus == 'rejected';
    final label = targetStatus == 'approved'
        ? 'Approve Gate Pass'
        : (isReject ? 'Reject Gate Pass' : 'Mark Student Returned');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: label,
      subtitle:
          '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}',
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
                  'Destination: ${p['destination'] ?? '—'}',
                  style: Theme.of(ctx).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Reason: ${p['reason'] ?? '—'}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            danger: isReject,
            text: 'Confirm setting gate pass status to ${targetStatus.toUpperCase()}.',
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
            label: label,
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
                          .decideGatePass(
                            passId: p['id'].toString(),
                            status: targetStatus,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(
                          context,
                          'Gate pass updated.',
                          tone: CatalystToastTone.success,
                        );
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(context, e.toString(),
                            tone: CatalystToastTone.danger);
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }

  CleanStatusTone _statusTone(String st) => switch (st) {
        'approved' || 'returned' => CleanStatusTone.success,
        'rejected' => CleanStatusTone.danger,
        _ => CleanStatusTone.warning,
      };

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _passes.where((p) {
      final st = (p['status'] ?? 'pending').toString();
      if (_statusFilter != 'all' && st != _statusFilter) return false;
      if (q.isEmpty) return true;
      final stu =
          '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}'
              .toLowerCase();
      final dest = (p['destination'] ?? '').toString().toLowerCase();
      return stu.contains(q) || dest.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final filtered = _filtered;

    final showFilters = _passes.isNotEmpty ||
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
              title: 'Digital Gate Passes',
              subtitle:
                  'Hostel outing approvals, QR security passes, and return logs',
              trailing: !widget.isStaff
                  ? CleanButton(
                      label: 'Apply Gate Pass',
                      icon: LucideIcons.qrCode,
                      size: CleanButtonSize.compact,
                      onPressed: () => _applyPassPanel(schoolId),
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
                                        'Search student PIN, name, or destination...',
                                    onChanged: (_) => setState(() {}),
                                  );
                                  final filter = CleanDropdown<String>(
                                    value: _statusFilter,
                                    height: 36,
                                    expandTrigger: compact,
                                    options: const [
                                      CleanDropdownOption(
                                          value: 'all', label: 'All Passes'),
                                      CleanDropdownOption(
                                          value: 'pending', label: 'Pending'),
                                      CleanDropdownOption(
                                          value: 'approved', label: 'Approved'),
                                      CleanDropdownOption(
                                          value: 'returned', label: 'Returned'),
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
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Gate Pass Requests',
                      emptyMessage:
                          'Hostel outing and home visit QR passes appear here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Student & Type',
                          cellBuilder: (_, p) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                p['pass_type']
                                    .toString()
                                    .replaceAll('_', ' ')
                                    .toUpperCase(),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Destination & Reason',
                          cellBuilder: (_, p) => ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 260),
                            child: Text(
                              'To: ${p['destination']} • ${p['reason']}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, p) {
                            final st = p['status'].toString();
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: _statusTone(st),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, p) {
                            final st = p['status'].toString();
                            return Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (st == 'approved' || st == 'checked_out')
                                  CleanButton(
                                    label: 'QR Pass',
                                    variant: CleanButtonVariant.outline,
                                    size: CleanButtonSize.compact,
                                    icon: LucideIcons.qrCode,
                                    onPressed: () => _showQrPanel(p),
                                  ),
                                if (widget.isStaff && st == 'pending') ...[
                                  CleanButton(
                                    label: 'Approve',
                                    variant: CleanButtonVariant.successOutline,
                                    icon: LucideIcons.check,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _confirmPassDecision(p, 'approved'),
                                  ),
                                  CleanButton(
                                    label: 'Reject',
                                    variant:
                                        CleanButtonVariant.destructiveOutline,
                                    icon: LucideIcons.x,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _confirmPassDecision(p, 'rejected'),
                                  ),
                                ],
                                if (widget.isStaff && st == 'approved')
                                  CleanButton(
                                    label: 'Mark Return',
                                    variant: CleanButtonVariant.secondary,
                                    icon: LucideIcons.cornerDownLeft,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _confirmPassDecision(p, 'returned'),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, p) {
                        final st = p['status'].toString();
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}',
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
                              const SizedBox(height: 4),
                              Text(
                                '${p['pass_type'].toString().replaceAll('_', ' ').toUpperCase()} • To: ${p['destination']}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(p['reason']?.toString() ?? ''),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (st == 'approved' || st == 'checked_out')
                                    CleanButton(
                                      label: 'Show QR',
                                      variant: CleanButtonVariant.outline,
                                      size: CleanButtonSize.compact,
                                      icon: LucideIcons.qrCode,
                                      onPressed: () => _showQrPanel(p),
                                    ),
                                  if (widget.isStaff && st == 'pending') ...[
                                    CleanButton(
                                      label: 'Approve',
                                      variant:
                                          CleanButtonVariant.successOutline,
                                      icon: LucideIcons.check,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _confirmPassDecision(p, 'approved'),
                                    ),
                                    CleanButton(
                                      label: 'Reject',
                                      variant:
                                          CleanButtonVariant.destructiveOutline,
                                      icon: LucideIcons.x,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _confirmPassDecision(p, 'rejected'),
                                    ),
                                  ],
                                  if (widget.isStaff && st == 'approved')
                                    CleanButton(
                                      label: 'Mark Return',
                                      variant: CleanButtonVariant.secondary,
                                      size: CleanButtonSize.compact,
                                      onPressed: () =>
                                          _confirmPassDecision(p, 'returned'),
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

class _HostelFeedbackTab extends ConsumerStatefulWidget {
  const _HostelFeedbackTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_HostelFeedbackTab> createState() => _HostelFeedbackTabState();
}

class _HostelFeedbackTabState extends ConsumerState<_HostelFeedbackTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _items = [];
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
          .fetchHostelFeedback(schoolId);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitPanel(String schoolId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var cat = 'mess_food';
    var rating = 4;
    final commentCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Hostel Food & Facility Feedback',
      subtitle: 'Rate dining quality, cleanliness, or report room maintenance',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Feedback Category',
            value: cat,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'mess_food', label: 'Mess Food'),
              CleanDropdownOption(
                  value: 'cleanliness', label: 'Room Cleanliness'),
              CleanDropdownOption(
                  value: 'maintenance', label: 'Plumbing / Electrical'),
              CleanDropdownOption(value: 'wifi', label: 'Hostel WiFi'),
              CleanDropdownOption(value: 'security', label: 'Security'),
            ],
            onChanged: (v) => setD(() => cat = v),
          ),
          const SizedBox(height: 16),
          Text(
            'Rating (1 = Poor, 5 = Excellent)',
            style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                  color: ctx.clean.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var r = 1; r <= 5; r++)
                CleanButton(
                  label: '$r ★',
                  size: CleanButtonSize.compact,
                  variant: rating == r
                      ? CleanButtonVariant.primary
                      : CleanButtonVariant.outline,
                  onPressed: () => setD(() => rating = r),
                ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: commentCtrl,
            label: 'Feedback / Maintenance Note *',
            minLines: 3,
            maxLines: 5,
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm submitting this feedback to the hostel warden desk.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = commentCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Submit Feedback',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .submitHostelFeedback(
                              schoolId: schoolId,
                              studentId: stuId,
                              category: cat,
                              rating: rating,
                              comment: commentCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Feedback submitted.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    commentCtrl.dispose();
  }

  Future<void> _confirmResolvePanel(Map<String, dynamic> f) async {
    final noteCtrl = TextEditingController(text: 'Addressed by Hostel Warden');
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Resolve Hostel Feedback',
      subtitle:
          '${f['category'].toString().replaceAll('_', ' ').toUpperCase()} — ${f['rating']}/5',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanCard(
            padding: const EdgeInsets.all(14),
            child: Text(f['comment']?.toString() ?? ''),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: noteCtrl,
            label: 'Resolution Note',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm marking this hostel feedback ticket as resolved.',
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
            label: 'Confirm Resolution',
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
                          .resolveHostelFeedback(
                            f['id'].toString(),
                            'resolved',
                            noteCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (mounted) {
                        CatalystToast.show(context, 'Feedback marked resolved.',
                            tone: CatalystToastTone.success);
                      }
                      _load();
                    } catch (e) {
                      setD(() => saving = false);
                      if (mounted) {
                        CatalystToast.show(context, e.toString(),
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
    if (q.isEmpty) return _items;
    return _items.where((f) {
      final cat = (f['category'] ?? '').toString().toLowerCase();
      final msg = (f['comment'] ?? '').toString().toLowerCase();
      return cat.contains(q) || msg.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final filtered = _filtered;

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
              title: 'Hostel & Mess Feedback',
              subtitle:
                  'Track dining hygiene ratings, WiFi complaints, and warden fixes',
              trailing: !widget.isAdmin
                  ? CleanButton(
                      label: 'Submit Feedback',
                      icon: LucideIcons.utensils,
                      size: CleanButtonSize.compact,
                      onPressed: () => _submitPanel(schoolId),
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
                                        'Search category or complaint details...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: filtered,
                      embedded: true,
                      emptyTitle: 'No Hostel Feedback Yet',
                      emptyMessage:
                          'Students can rate mess food and report room issues here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Category',
                          cellBuilder: (_, f) => CleanStatusBadge(
                            label: f['category']
                                .toString()
                                .replaceAll('_', ' ')
                                .toUpperCase(),
                            tone: CleanStatusTone.blue,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Rating',
                          numeric: true,
                          cellBuilder: (_, f) => Text(
                            '${f['rating']} / 5 ★',
                            style: const TextStyle(
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Comment',
                          cellBuilder: (_, f) => ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 340),
                            child: Text(
                              f['comment']?.toString() ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, f) {
                            final st = f['status']?.toString() ?? 'open';
                            return CleanStatusBadge(
                              label: st.toUpperCase(),
                              tone: st == 'resolved'
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, f) {
                            if (widget.isAdmin && f['status'] != 'resolved') {
                              return CleanButton(
                                label: 'Mark Resolved',
                                size: CleanButtonSize.compact,
                                onPressed: () => _confirmResolvePanel(f),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, f) {
                        final st = f['status']?.toString() ?? 'open';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${f['category'].toString().replaceAll('_', ' ').toUpperCase()} • ${f['rating']}/5 ★',
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  CleanStatusBadge(
                                    label: st.toUpperCase(),
                                    tone: st == 'resolved'
                                        ? CleanStatusTone.success
                                        : CleanStatusTone.warning,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(f['comment']?.toString() ?? ''),
                              if (widget.isAdmin && st != 'resolved') ...[
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: CleanButton(
                                    label: 'Mark Resolved',
                                    size: CleanButtonSize.compact,
                                    onPressed: () => _confirmResolvePanel(f),
                                  ),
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

class _LiveTransportTab extends ConsumerStatefulWidget {
  const _LiveTransportTab({required this.isStaff, required this.isAdmin});

  final bool isStaff;
  final bool isAdmin;

  @override
  ConsumerState<_LiveTransportTab> createState() => _LiveTransportTabState();
}

class _LiveTransportTabState extends ConsumerState<_LiveTransportTab> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _routes = [];
  List<Map<String, dynamic>> _passes = [];
  RealtimeChannel? _channel;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _listenLiveRoutes(String schoolId) {
    _channel?.unsubscribe();
    _channel = Supabase.instance.client
        .channel('public:transport_routes:$schoolId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transport_routes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'school_id',
            value: schoolId,
          ),
          callback: (_) => _load(),
        )
        .subscribe();
  }

  Future<void> _load() async {
    final schoolId = ref.read(schoolIdProvider);
    if (schoolId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _listenLiveRoutes(schoolId);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(ecosystemRepositoryProvider);
      final r = await repo.fetchTransportRoutes(schoolId);
      final p = await repo.fetchTransportAllocations(schoolId);
      if (mounted) {
        setState(() {
          _routes = r;
          _passes = p;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createRoutePanel(String schoolId) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final stopsCtrl =
        TextEditingController(text: 'Main Junction, RTC Complex, Campus Gate');
    final busCtrl = TextEditingController();
    final driverCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Add College Bus Route',
      subtitle: 'Configure route stops, assigned vehicle, and driver info',
      width: 480,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanResponsiveRow(
            breakpoint: 460,
            flexes: const [1, 2],
            children: [
              CatalystTextField(
                controller: codeCtrl,
                label: 'Route Code *',
                hint: 'R-01',
                onChanged: (_) => setD(() {}),
              ),
              CatalystTextField(
                controller: nameCtrl,
                label: 'Route Name *',
                hint: 'Kakinada Central Express',
                onChanged: (_) => setD(() {}),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: startCtrl,
            label: 'Starting Point *',
            hint: 'City Center',
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: stopsCtrl,
            label: 'Route Stops (comma separated)',
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          CleanResponsiveRow(
            breakpoint: 460,
            children: [
              CatalystTextField(
                controller: busCtrl,
                label: 'Vehicle Reg No',
                hint: 'AP05 AB 1234',
              ),
              CatalystTextField(
                controller: driverCtrl,
                label: 'Driver Name',
              ),
            ],
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: phoneCtrl,
            label: 'Driver Phone',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm publishing this campus bus route.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = codeCtrl.text.trim().isNotEmpty &&
            nameCtrl.text.trim().isNotEmpty &&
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
              label: 'Save Route',
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        final stops = stopsCtrl.text
                            .split(',')
                            .map((s) => {'stop': s.trim()})
                            .where((m) => (m['stop'] ?? '').isNotEmpty)
                            .toList();
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .createTransportRoute(
                              schoolId: schoolId,
                              routeCode: codeCtrl.text.trim(),
                              routeName: nameCtrl.text.trim(),
                              startPoint: startCtrl.text.trim().isEmpty
                                  ? 'City Center'
                                  : startCtrl.text.trim(),
                              stops: stops,
                              vehicleNo: busCtrl.text.trim(),
                              driverName: driverCtrl.text.trim(),
                              driverPhone: phoneCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Bus route added.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    codeCtrl.dispose();
    nameCtrl.dispose();
    startCtrl.dispose();
    stopsCtrl.dispose();
    busCtrl.dispose();
    driverCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _updateLiveLocationPanel(Map<String, dynamic> route) async {
    var status = route['trip_status']?.toString() ?? 'morning_pickup';
    const validStatuses = {
      'idle',
      'morning_pickup',
      'on_campus',
      'evening_drop',
      'delayed'
    };
    if (!validStatuses.contains(status)) status = 'morning_pickup';
    final stopCtrl = TextEditingController(
      text: route['current_stop_name']?.toString() ??
          route['start_point'].toString(),
    );
    final etaCtrl =
        TextEditingController(text: (route['eta_minutes'] ?? 15).toString());
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Live Trip Update',
      subtitle: '${route['route_code']} — ${route['route_name']}',
      width: 440,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Trip Status',
            value: status,
            expandTrigger: true,
            options: const [
              CleanDropdownOption(value: 'idle', label: 'Parked / Idle'),
              CleanDropdownOption(
                  value: 'morning_pickup', label: 'Morning Pickup'),
              CleanDropdownOption(value: 'on_campus', label: 'On Campus'),
              CleanDropdownOption(value: 'evening_drop', label: 'Evening Drop'),
              CleanDropdownOption(value: 'delayed', label: 'Traffic Delayed'),
            ],
            onChanged: (v) => setD(() => status = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: stopCtrl,
            label: 'Current Stop / Landmark *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: etaCtrl,
            label: 'Estimated Arrival (Minutes)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm broadcasting this live trip status update.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = stopCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Broadcast Live',
              icon: LucideIcons.radio,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .updateBusLiveStatus(
                              routeId: route['id'].toString(),
                              tripStatus: status,
                              currentStopName: stopCtrl.text.trim(),
                              etaMinutes: int.tryParse(etaCtrl.text),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Live status updated.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    stopCtrl.dispose();
    etaCtrl.dispose();
  }

  Future<void> _issueBusPassPanel(String schoolId) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (_routes.isEmpty || students.isEmpty) {
      CatalystToast.show(context, 'Create routes and students first.',
          tone: CatalystToastTone.warning);
      return;
    }
    var routeId = _routes.first['id'].toString();
    var stuId = students.first.id;
    final stopCtrl = TextEditingController();
    var confirmed = false;
    var saving = false;

    await showCleanStatefulSidePanel<void>(
      context: context,
      title: 'Issue Student Bus Pass',
      subtitle: 'Link a student commuter to a route and boarding stop',
      width: 460,
      builder: (ctx, setD) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleanDropdown<String>(
            label: 'Student',
            value: stuId,
            expandTrigger: true,
            options: students
                .map((s) => CleanDropdownOption<String>(
                      value: s.id,
                      label:
                          '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => stuId = v),
          ),
          const SizedBox(height: 16),
          CleanDropdown<String>(
            label: 'Bus Route',
            value: routeId,
            expandTrigger: true,
            options: _routes
                .map((r) => CleanDropdownOption<String>(
                      value: r['id'].toString(),
                      label: '${r['route_code']} - ${r['route_name']}',
                    ))
                .toList(),
            onChanged: (v) => setD(() => routeId = v),
          ),
          const SizedBox(height: 16),
          CatalystTextField(
            controller: stopCtrl,
            label: 'Boarding Stop *',
            onChanged: (_) => setD(() {}),
          ),
          const SizedBox(height: 16),
          _ConfirmBox(
            value: confirmed,
            enabled: !saving,
            text: 'Confirm issuing this student transport pass.',
            onChanged: (v) => setD(() => confirmed = v),
          ),
        ],
      ),
      footerBuilder: (ctx, setD) {
        final valid = stopCtrl.text.trim().isNotEmpty && confirmed && !saving;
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
              label: 'Issue Bus Pass',
              variant: CleanButtonVariant.success,
              icon: LucideIcons.ticketCheck,
              isLoading: saving,
              onPressed: !valid
                  ? null
                  : () async {
                      setD(() => saving = true);
                      try {
                        await ref
                            .read(ecosystemRepositoryProvider)
                            .allocateBusPass(
                              schoolId: schoolId,
                              routeId: routeId,
                              studentId: stuId,
                              boardingStop: stopCtrl.text.trim(),
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          CatalystToast.show(context, 'Bus pass issued.',
                              tone: CatalystToastTone.success);
                        }
                        _load();
                      } catch (e) {
                        setD(() => saving = false);
                        if (mounted) {
                          CatalystToast.show(context, e.toString(),
                              tone: CatalystToastTone.danger);
                        }
                      }
                    },
            ),
          ],
        );
      },
    );
    stopCtrl.dispose();
  }

  CleanStatusTone _tripTone(String st) => switch (st) {
        'delayed' => CleanStatusTone.danger,
        'idle' => CleanStatusTone.neutral,
        _ => CleanStatusTone.success,
      };

  List<Map<String, dynamic>> get _filteredRoutes {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _routes;
    return _routes.where((r) {
      final route =
          '${r['route_code'] ?? ''} ${r['route_name'] ?? ''} ${r['vehicle_no'] ?? ''}'
              .toLowerCase();
      final stop = (r['current_stop_name'] ?? r['start_point'] ?? '')
          .toString()
          .toLowerCase();
      final driver = (r['driver_name'] ?? '').toString().toLowerCase();
      return route.contains(q) || stop.contains(q) || driver.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.transportEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CleanCard(
          padding: EdgeInsets.all(20),
          child: CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'Transport Module Disabled',
            message: 'Bus routes & tracking are disabled on your plan.',
          ),
        ),
      );
    }

    final schoolId = ref.watch(schoolIdProvider) ?? '';
    final showFilters = _routes.isNotEmpty || _searchCtrl.text.isNotEmpty;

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
              title: 'Live College Bus Tracker & Routes',
              subtitle:
                  'Real-time trip status, current stops, ETA telemetry, and bus passes',
              trailing: widget.isAdmin
                  ? Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        CleanButton(
                          label: 'New Route',
                          size: CleanButtonSize.compact,
                          icon: LucideIcons.bus,
                          onPressed: () => _createRoutePanel(schoolId),
                        ),
                        CleanButton(
                          label: 'Issue Bus Pass',
                          variant: CleanButtonVariant.outline,
                          size: CleanButtonSize.compact,
                          onPressed: () => _issueBusPassPanel(schoolId),
                        ),
                      ],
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
                                        'Search route code, name, stop, or driver...',
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            CatalystDataTable<Map<String, dynamic>>(
                      items: _filteredRoutes,
                      embedded: true,
                      emptyTitle: 'No Bus Routes Configured',
                      emptyMessage:
                          'Admin can create routes, stops, and driver info here.',
                      columns: [
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Route & Vehicle',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${r['route_code']} — ${r['route_name']}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                'Bus: ${r['vehicle_no'] ?? '-'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Live Stop & ETA',
                          cellBuilder: (_, r) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${r['current_stop_name'] ?? r['start_point']}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                'ETA: ${r['eta_minutes'] ?? '-'} min',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Driver',
                          cellBuilder: (_, r) => Text(
                            '${r['driver_name'] ?? '-'} (${r['driver_phone'] ?? '-'})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Status',
                          cellBuilder: (_, r) {
                            final st = r['trip_status']?.toString() ?? 'idle';
                            return CleanStatusBadge(
                              label: st.replaceAll('_', ' ').toUpperCase(),
                              tone: _tripTone(st),
                            );
                          },
                        ),
                        CatalystColumn<Map<String, dynamic>>(
                          label: 'Actions',
                          cellBuilder: (_, r) {
                            if (widget.isStaff) {
                              return CleanButton(
                                label: 'Update Live Bus',
                                variant: CleanButtonVariant.outline,
                                size: CleanButtonSize.compact,
                                onPressed: () => _updateLiveLocationPanel(r),
                              );
                            }
                            return Text('—',
                                style: Theme.of(context).textTheme.bodySmall);
                          },
                        ),
                      ],
                      mobileCardBuilder: (_, r) {
                        final st = r['trip_status']?.toString() ?? 'idle';
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${r['route_code']} — ${r['route_name']} (${r['vehicle_no'] ?? '-'})',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  CleanStatusBadge(
                                    label: st.replaceAll('_', ' ').toUpperCase(),
                                    tone: _tripTone(st),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Live: ${r['current_stop_name'] ?? r['start_point']} • ETA ${r['eta_minutes'] ?? '-'} min • Driver ${r['driver_name'] ?? '-'} (${r['driver_phone'] ?? '-'})',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (widget.isStaff) ...[
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: CleanButton(
                                    label: 'Update Live Bus',
                                    variant: CleanButtonVariant.outline,
                                    size: CleanButtonSize.compact,
                                    onPressed: () =>
                                        _updateLiveLocationPanel(r),
                                  ),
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
              if (!_loading && _error == null && _passes.isNotEmpty) ...[
                const SizedBox(height: 16),
                CleanCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  title: 'Active Bus Passes (${_passes.length})',
                  subtitle: 'Issued student commuter passes and assigned stops',
                  child: CatalystDataTable<Map<String, dynamic>>(
                        items: _passes,
                        embedded: true,
                        emptyTitle: 'No Bus Passes Issued',
                        emptyMessage: '',
                        columns: [
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'Pass No',
                            cellBuilder: (_, p) => Text(
                              p['pass_number']?.toString() ?? '—',
                              style: catalystMonoStyle(context, fontSize: 12),
                            ),
                          ),
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'Student',
                            cellBuilder: (_, p) => Text(
                              '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'Route',
                            cellBuilder: (_, p) => CleanStatusBadge(
                              label: p['transport_routes']?['route_code']
                                      ?.toString() ??
                                  '—',
                              tone: CleanStatusTone.blue,
                            ),
                          ),
                          CatalystColumn<Map<String, dynamic>>(
                            label: 'Boarding Stop',
                            cellBuilder: (_, p) => Text(
                              p['boarding_stop']?.toString() ?? '—',
                            ),
                          ),
                        ],
                        mobileCardBuilder: (_, p) => Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            '${p['pass_number']} | ${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''} | Route ${p['transport_routes']?['route_code'] ?? ''} | Stop: ${p['boarding_stop']}',
                          ),
                        ),
                      ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _ConfirmBox extends StatelessWidget {
  const _ConfirmBox({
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
