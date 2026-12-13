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
        TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Hostel & Mess'),
            Tab(text: 'Gate Pass (QR)'),
            Tab(text: 'Hostel Feedback'),
            Tab(text: 'Live Bus Tracking'),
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

class _HostelMessTab extends ConsumerStatefulWidget {
  const _HostelMessTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_HostelMessTab> createState() => _HostelMessTabState();
}

class _HostelMessTabState extends ConsumerState<_HostelMessTab> {
  List<Map<String, dynamic>> _hostels = [];
  List<Map<String, dynamic>> _allocations = [];
  List<Map<String, dynamic>> _mess = [];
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
      final h = await repo.fetchHostels(collegeId);
      final a = await repo.fetchHostelAllocations(collegeId);
      final m = await repo.fetchMessMenus(collegeId);
      if (mounted) {
        setState(() {
          _hostels = h;
          _allocations = a;
          _mess = m;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createHostelDialog(String collegeId) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final wardenCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var gender = 'boys';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Add Hostel Block',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(controller: nameCtrl, label: 'Hostel Name *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: codeCtrl, label: 'Code (e.g. BH1) *'),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: gender,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'boys', child: Text('Boys Hostel')),
                DropdownMenuItem(value: 'girls', child: Text('Girls Hostel')),
                DropdownMenuItem(value: 'coed', child: Text('Co-Ed Block')),
              ],
              onChanged: (v) => setD(() => gender = v ?? 'boys'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: wardenCtrl, label: 'Warden Name'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: phoneCtrl, label: 'Warden Phone'),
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
          label: 'Save Hostel',
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createHostel(
          collegeId: collegeId,
          name: nameCtrl.text,
          code: codeCtrl.text,
          genderType: gender,
          wardenName: wardenCtrl.text,
          wardenPhone: phoneCtrl.text,
        );
    _load();
  }

  Future<void> _addRoomDialog(String collegeId) async {
    if (_hostels.isEmpty) return;
    var hostelId = _hostels.first['id'].toString();
    final roomCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '4500');
    var roomType = 'non_ac';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Add Hostel Room',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: hostelId,
              decoration: const InputDecoration(labelText: 'Hostel'),
              items: _hostels
                  .map((h) => DropdownMenuItem(
                        value: h['id'].toString(),
                        child: Text(h['name'].toString()),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => hostelId = v ?? hostelId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: roomCtrl, label: 'Room No (e.g. 101) *'),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: roomType,
              decoration: const InputDecoration(labelText: 'Room Category'),
              items: const [
                DropdownMenuItem(value: 'non_ac', child: Text('Non-AC')),
                DropdownMenuItem(value: 'ac', child: Text('AC Room')),
                DropdownMenuItem(value: 'single', child: Text('Single Room')),
                DropdownMenuItem(value: 'dorm', child: Text('Dormitory')),
              ],
              onChanged: (v) => setD(() => roomType = v ?? 'non_ac'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: feeCtrl,
                label: 'Monthly Fee (INR)',
                keyboardType: TextInputType.number),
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
          label: 'Add Room',
          onPressed: () {
            if (roomCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).createHostelRoom(
          collegeId: collegeId,
          hostelId: hostelId,
          roomNumber: roomCtrl.text,
          roomType: roomType,
          monthlyFee: double.tryParse(feeCtrl.text) ?? 4500,
        );
    _load();
  }

  Future<void> _allocateDialog(String collegeId) async {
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

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Allocate Hostel Room',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: stuId,
              decoration: const InputDecoration(labelText: 'Student'),
              items: students
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                            '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => stuId = v ?? stuId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: room['id'].toString(),
              decoration: const InputDecoration(labelText: 'Hostel Room'),
              items: rooms
                  .map((r) => DropdownMenuItem(
                        value: r['id'].toString(),
                        child: Text('${r['hostel_name']} - Room ${r['room_number']}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() {
                room = rooms.firstWhere((e) => e['id'].toString() == v);
              }),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: bedCtrl, label: 'Bed Code'),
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
          label: 'Allocate Bed',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).allocateHostelRoom(
          collegeId: collegeId,
          hostelId: room['hostel_id'].toString(),
          roomId: room['id'].toString(),
          studentId: stuId,
          bedNo: bedCtrl.text,
        );
    _load();
  }

  Future<void> _editMessDialog(String collegeId) async {
    var dow = DateTime.now().weekday;
    var meal = 'breakfast';
    final itemsCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '07:30 AM - 09:00 AM');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Update Weekly Mess Menu',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: dow,
              decoration: const InputDecoration(labelText: 'Day'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Monday')),
                DropdownMenuItem(value: 2, child: Text('Tuesday')),
                DropdownMenuItem(value: 3, child: Text('Wednesday')),
                DropdownMenuItem(value: 4, child: Text('Thursday')),
                DropdownMenuItem(value: 5, child: Text('Friday')),
                DropdownMenuItem(value: 6, child: Text('Saturday')),
                DropdownMenuItem(value: 7, child: Text('Sunday')),
              ],
              onChanged: (v) => setD(() => dow = v ?? 1),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: meal,
              decoration: const InputDecoration(labelText: 'Meal'),
              items: const [
                DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
                DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
                DropdownMenuItem(value: 'snacks', child: Text('Evening Snacks')),
                DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
              ],
              onChanged: (v) => setD(() => meal = v ?? 'breakfast'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: itemsCtrl,
                label: 'Menu Items *',
                hint: 'Idli, Sambar, Chutney, Boiled Egg / Tea',
                maxLines: 2),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: timeCtrl, label: 'Mess Timings'),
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
          label: 'Save Menu',
          onPressed: () {
            if (itemsCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).upsertMessMenu(
          collegeId: collegeId,
          dayOfWeek: dow,
          mealType: meal,
          menuItems: itemsCtrl.text,
          timings: timeCtrl.text,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.hostelEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Hostel Module Disabled',
          message: 'Hostel management is disabled on your subscription plan.',
        ),
      );
    }

    final collegeId = ref.watch(collegeIdProvider) ?? '';
    const days = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun'
    };

    return ListView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      children: [
        Wrap(
          spacing: CatalystSpacing.s8,
          runSpacing: CatalystSpacing.s8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('Hostel Accommodation & Mess Menu',
                style: Theme.of(context).textTheme.headlineSmall),
            if (widget.isAdmin)
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                      label: 'Add Hostel',
                      size: CatalystButtonSize.compact,
                      onPressed: () => _createHostelDialog(collegeId)),
                  CatalystButton(
                      label: 'Add Room',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _addRoomDialog(collegeId)),
                  CatalystButton(
                      label: 'Allocate Bed',
                      variant: CatalystButtonVariant.secondary,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _allocateDialog(collegeId)),
                  CatalystButton(
                      label: 'Set Mess Menu',
                      variant: CatalystButtonVariant.ghost,
                      size: CatalystButtonSize.compact,
                      onPressed: () => _editMessDialog(collegeId)),
                ],
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading hostel details...')
        else ...[
          Text('Allocations (${_allocations.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_allocations.isEmpty)
            const Text('No active room allocations yet.')
          else
            ..._allocations.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                  child: CatalystCard(
                    child: Text(
                      '${a['students']?['pin_number'] ?? ''} ${a['students']?['profiles']?['full_name'] ?? ''}  |  ${a['hostels']?['name'] ?? ''} - Room ${a['hostel_rooms']?['room_number'] ?? ''} (${a['bed_no'] ?? '-'})  |  Warden: ${a['hostels']?['warden_name'] ?? '-'} ${a['hostels']?['warden_phone'] ?? ''}',
                    ),
                  ),
                )),
          const SizedBox(height: CatalystSpacing.s16),
          Text('Weekly Hostel Mess Menu',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: CatalystSpacing.s8),
          if (_mess.isEmpty)
            const Text('Weekly mess schedule has not been published yet.')
          else
            ..._mess.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                  child: CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s12),
                    child: Text(
                      '${days[m['day_of_week']] ?? 'Day'} | ${m['meal_type'].toString().toUpperCase()} (${m['timings'] ?? ''}): ${m['menu_items']}',
                    ),
                  ),
                )),
        ],
      ],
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
  List<Map<String, dynamic>> _passes = [];
  RealtimeChannel? _channel;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  void _listenRealtime(String collegeId) {
    _channel?.unsubscribe();
    _channel = Supabase.instance.client
        .channel('public:hostel_gate_passes:$collegeId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'hostel_gate_passes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'college_id',
            value: collegeId,
          ),
          callback: (_) => _load(),
        )
        .subscribe();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    _listenRealtime(collegeId);
    setState(() => _loading = true);
    try {
      final list = await ref
          .read(ecosystemRepositoryProvider)
          .fetchHostelGatePasses(collegeId);
      if (mounted) setState(() => _passes = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _applyPass(String collegeId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var type = 'day_outing';
    final destCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final hrsCtrl = TextEditingController(text: '4');

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Request Hostel Gate Pass',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Pass Type'),
              items: const [
                DropdownMenuItem(value: 'day_outing', child: Text('Day Outing')),
                DropdownMenuItem(value: 'home_visit', child: Text('Home Visit')),
                DropdownMenuItem(value: 'medical', child: Text('Medical Visit')),
                DropdownMenuItem(value: 'emergency', child: Text('Emergency')),
              ],
              onChanged: (v) => setD(() => type = v ?? 'day_outing'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: destCtrl, label: 'Destination *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: reasonCtrl, label: 'Reason *', maxLines: 2),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: hrsCtrl,
                label: 'Duration (Hours)',
                keyboardType: TextInputType.number),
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
          label: 'Submit Pass',
          onPressed: () {
            if (destCtrl.text.trim().isEmpty || reasonCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    final now = DateTime.now();
    await ref.read(ecosystemRepositoryProvider).requestHostelGatePass(
          collegeId: collegeId,
          studentId: stuId,
          passType: type,
          destination: destCtrl.text,
          reason: reasonCtrl.text,
          departureAt: now,
          expectedReturnAt:
              now.add(Duration(hours: int.tryParse(hrsCtrl.text) ?? 4)),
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
            Text('Digital Gate Passes & Security Check',
                style: Theme.of(context).textTheme.headlineSmall),
            if (!widget.isStaff)
              CatalystButton(
                label: 'Apply Gate Pass',
                icon: LucideIcons.qrCode,
                onPressed: () => _applyPass(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading gate passes...')
        else if (_passes.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.doorOpen,
            title: 'No gate pass requests',
            message: 'Hostel outing and home visit QR passes appear here.',
          )
        else
          ..._passes.map((p) {
            final st = p['status'].toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
              child: CatalystCard(
                child: Wrap(
                  spacing: CatalystSpacing.s12,
                  runSpacing: CatalystSpacing.s8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''} — ${p['pass_type'].toString().replaceAll('_', ' ').toUpperCase()}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          'To: ${p['destination']} | Reason: ${p['reason']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: CatalystSpacing.s8,
                      children: [
                        CatalystBadge(
                          label: st.toUpperCase(),
                          tone: st == 'approved' || st == 'returned'
                              ? CatalystBadgeTone.success
                              : st == 'rejected'
                                  ? CatalystBadgeTone.danger
                                  : CatalystBadgeTone.warning,
                        ),
                        if (st == 'approved' || st == 'checked_out')
                          CatalystButton(
                            label: 'Show QR Pass',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            icon: LucideIcons.qrCode,
                            onPressed: () => showCatalystDialog<void>(
                              context: context,
                              title: 'Hostel Security Gate Pass',
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.all(12),
                                    child: QrImageView(
                                      data: 'CATALYST_PASS:${p['qr_token']}',
                                      size: 180,
                                    ),
                                  ),
                                  const SizedBox(height: CatalystSpacing.s8),
                                  SelectableText('Token: ${p['qr_token']}'),
                                ],
                              ),
                              actions: [
                                CatalystButton(
                                  label: 'Close',
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          ),
                        if (widget.isStaff && st == 'pending') ...[
                          CatalystButton(
                            label: 'Approve',
                            size: CatalystButtonSize.compact,
                            onPressed: () => ref
                                .read(ecosystemRepositoryProvider)
                                .decideGatePass(
                                    passId: p['id'].toString(),
                                    status: 'approved'),
                          ),
                          CatalystButton(
                            label: 'Reject',
                            variant: CatalystButtonVariant.destructive,
                            size: CatalystButtonSize.compact,
                            onPressed: () => ref
                                .read(ecosystemRepositoryProvider)
                                .decideGatePass(
                                    passId: p['id'].toString(),
                                    status: 'rejected'),
                          ),
                        ],
                        if (widget.isStaff && st == 'approved')
                          CatalystButton(
                            label: 'Mark Out / Return',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            onPressed: () => ref
                                .read(ecosystemRepositoryProvider)
                                .decideGatePass(
                                    passId: p['id'].toString(),
                                    status: 'returned'),
                          ),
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

class _HostelFeedbackTab extends ConsumerStatefulWidget {
  const _HostelFeedbackTab({required this.isAdmin});

  final bool isAdmin;

  @override
  ConsumerState<_HostelFeedbackTab> createState() => _HostelFeedbackTabState();
}

class _HostelFeedbackTabState extends ConsumerState<_HostelFeedbackTab> {
  List<Map<String, dynamic>> _items = [];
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
          .fetchHostelFeedback(collegeId);
      if (mounted) setState(() => _items = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitDialog(String collegeId) async {
    final stuId = await ref
        .read(attendanceRepositoryProvider)
        .fetchStudentIdForCurrentUser();
    if (stuId == null || !mounted) return;
    var cat = 'mess_food';
    var rating = 4;
    final commentCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Hostel Food & Facility Feedback',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: cat,
              decoration: const InputDecoration(labelText: 'Area'),
              items: const [
                DropdownMenuItem(value: 'mess_food', child: Text('Mess Food')),
                DropdownMenuItem(
                    value: 'cleanliness', child: Text('Room Cleanliness')),
                DropdownMenuItem(
                    value: 'maintenance', child: Text('Plumbing / Electrical')),
                DropdownMenuItem(value: 'wifi', child: Text('Hostel WiFi')),
                DropdownMenuItem(value: 'security', child: Text('Security')),
              ],
              onChanged: (v) => setD(() => cat = v ?? 'mess_food'),
            ),
            Slider(
              value: rating.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$rating / 5 Stars',
              onChanged: (v) => setD(() => rating = v.round()),
            ),
            CatalystTextField(
                controller: commentCtrl, label: 'Feedback / Issue *', maxLines: 3),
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
          label: 'Submit',
          onPressed: () {
            if (commentCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).submitHostelFeedback(
          collegeId: collegeId,
          studentId: stuId,
          category: cat,
          rating: rating,
          comment: commentCtrl.text,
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
            Text('Mess Food & Hostel Maintenance Feedback',
                style: Theme.of(context).textTheme.headlineSmall),
            if (!widget.isAdmin)
              CatalystButton(
                label: 'Submit Feedback',
                icon: LucideIcons.utensils,
                onPressed: () => _submitDialog(collegeId),
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading hostel feedback...')
        else if (_items.isEmpty)
          const CatalystEmptyState(
            icon: LucideIcons.utensilsCrossed,
            title: 'No hostel feedback yet',
            message: 'Students can rate mess food and report room issues here.',
          )
        else
          ..._items.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s8),
                child: CatalystCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${f['category'].toString().replaceAll('_', ' ').toUpperCase()} — Rating ${f['rating']}/5',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(f['comment'].toString(),
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (widget.isAdmin && f['status'] != 'resolved')
                        CatalystButton(
                          label: 'Mark Resolved',
                          size: CatalystButtonSize.compact,
                          onPressed: () async {
                            await ref
                                .read(ecosystemRepositoryProvider)
                                .resolveHostelFeedback(
                                  f['id'].toString(),
                                  'resolved',
                                  'Addressed by Hostel Warden',
                                );
                            _load();
                          },
                        )
                      else
                        CatalystBadge(label: f['status'].toString().toUpperCase()),
                    ],
                  ),
                ),
              )),
      ],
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
  List<Map<String, dynamic>> _routes = [];
  List<Map<String, dynamic>> _passes = [];
  RealtimeChannel? _channel;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  void _listenLiveRoutes(String collegeId) {
    _channel?.unsubscribe();
    _channel = Supabase.instance.client
        .channel('public:transport_routes:$collegeId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transport_routes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'college_id',
            value: collegeId,
          ),
          callback: (_) => _load(),
        )
        .subscribe();
  }

  Future<void> _load() async {
    final collegeId = ref.read(collegeIdProvider);
    if (collegeId == null) return;
    _listenLiveRoutes(collegeId);
    setState(() => _loading = true);
    try {
      final repo = ref.read(ecosystemRepositoryProvider);
      final r = await repo.fetchTransportRoutes(collegeId);
      final p = await repo.fetchTransportAllocations(collegeId);
      if (mounted) {
        setState(() {
          _routes = r;
          _passes = p;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createRouteDialog(String collegeId) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final stopsCtrl = TextEditingController(text: 'Main Junction, RTC Complex, Campus Gate');
    final busCtrl = TextEditingController();
    final driverCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Add College Bus Route',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CatalystTextField(controller: codeCtrl, label: 'Route Code (e.g. R-01) *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: nameCtrl, label: 'Route Name *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: startCtrl, label: 'Starting Point *'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(
              controller: stopsCtrl, label: 'Stops (comma separated)'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: busCtrl, label: 'Vehicle Reg No'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: driverCtrl, label: 'Driver Name'),
          const SizedBox(height: CatalystSpacing.s8),
          CatalystTextField(controller: phoneCtrl, label: 'Driver Phone'),
        ],
      ),
      actions: [
        CatalystButton(
          label: 'Cancel',
          variant: CatalystButtonVariant.ghost,
          onPressed: () => Navigator.pop(context, false),
        ),
        CatalystButton(
          label: 'Save Route',
          onPressed: () {
            if (codeCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) {
              return;
            }
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    final stops = stopsCtrl.text
        .split(',')
        .map((s) => {'stop': s.trim()})
        .where((m) => (m['stop'] ?? '').isNotEmpty)
        .toList();
    await ref.read(ecosystemRepositoryProvider).createTransportRoute(
          collegeId: collegeId,
          routeCode: codeCtrl.text,
          routeName: nameCtrl.text,
          startPoint: startCtrl.text.trim().isEmpty ? 'City Center' : startCtrl.text,
          stops: stops,
          vehicleNo: busCtrl.text,
          driverName: driverCtrl.text,
          driverPhone: phoneCtrl.text,
        );
    _load();
  }

  Future<void> _updateLiveLocationDialog(Map<String, dynamic> route) async {
    var status = route['trip_status']?.toString() ?? 'morning_pickup';
    final stopCtrl = TextEditingController(
        text: route['current_stop_name']?.toString() ?? route['start_point'].toString());
    final etaCtrl =
        TextEditingController(text: (route['eta_minutes'] ?? 15).toString());

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Live Trip Update — ${route['route_code']}',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Trip Status'),
              items: const [
                DropdownMenuItem(value: 'idle', child: Text('Parked / Idle')),
                DropdownMenuItem(
                    value: 'morning_pickup', child: Text('Morning Pickup')),
                DropdownMenuItem(value: 'on_campus', child: Text('On Campus')),
                DropdownMenuItem(
                    value: 'evening_drop', child: Text('Evening Drop')),
                DropdownMenuItem(value: 'delayed', child: Text('Traffic Delayed')),
              ],
              onChanged: (v) => setD(() => status = v ?? 'morning_pickup'),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: stopCtrl, label: 'Current Stop / Landmark *'),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(
                controller: etaCtrl,
                label: 'Estimated Arrival (Minutes)',
                keyboardType: TextInputType.number),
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
          label: 'Broadcast Live',
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).updateBusLiveStatus(
          routeId: route['id'].toString(),
          tripStatus: status,
          currentStopName: stopCtrl.text,
          etaMinutes: int.tryParse(etaCtrl.text),
        );
    _load();
  }

  Future<void> _issueBusPassDialog(String collegeId) async {
    final students = ref.read(studentsListProvider).value ?? [];
    if (_routes.isEmpty || students.isEmpty) return;
    var routeId = _routes.first['id'].toString();
    var stuId = students.first.id;
    final stopCtrl = TextEditingController();

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Issue Student Bus Pass',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: stuId,
              decoration: const InputDecoration(labelText: 'Student'),
              items: students
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                            '${s.pinNumber} — ${s.profiles?['full_name'] ?? ''}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => stuId = v ?? stuId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: routeId,
              decoration: const InputDecoration(labelText: 'Bus Route'),
              items: _routes
                  .map((r) => DropdownMenuItem(
                        value: r['id'].toString(),
                        child: Text('${r['route_code']} - ${r['route_name']}'),
                      ))
                  .toList(),
              onChanged: (v) => setD(() => routeId = v ?? routeId),
            ),
            const SizedBox(height: CatalystSpacing.s8),
            CatalystTextField(controller: stopCtrl, label: 'Boarding Stop *'),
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
          label: 'Issue Bus Pass',
          onPressed: () {
            if (stopCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );
    if (ok != true) return;
    await ref.read(ecosystemRepositoryProvider).allocateBusPass(
          collegeId: collegeId,
          routeId: routeId,
          studentId: stuId,
          boardingStop: stopCtrl.text,
        );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.transportEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'Transport Module Disabled',
          message: 'Bus routes & tracking are disabled on your plan.',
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Live College Bus Tracker & Passes',
                    style: Theme.of(context).textTheme.headlineSmall),
                Text('Real-time trip status, current stop, ETA & driver contact.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            if (widget.isAdmin)
              Wrap(
                spacing: CatalystSpacing.s8,
                children: [
                  CatalystButton(
                    label: 'New Route',
                    size: CatalystButtonSize.compact,
                    icon: LucideIcons.bus,
                    onPressed: () => _createRouteDialog(collegeId),
                  ),
                  CatalystButton(
                    label: 'Issue Bus Pass',
                    variant: CatalystButtonVariant.secondary,
                    size: CatalystButtonSize.compact,
                    onPressed: () => _issueBusPassDialog(collegeId),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: CatalystSpacing.s16),
        if (_loading)
          const CatalystLoadingState(message: 'Loading bus telemetry...')
        else ...[
          if (_routes.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.bus,
              title: 'No bus routes configured',
              message: 'Admin can create routes, stops, and driver info here.',
            )
          else
            ..._routes.map((r) {
              final st = r['trip_status']?.toString() ?? 'idle';
              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                child: CatalystCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: CatalystSpacing.s12,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${r['route_code']} — ${r['route_name']} (${r['vehicle_no'] ?? '-'})',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Wrap(
                            spacing: CatalystSpacing.s8,
                            children: [
                              CatalystBadge(
                                label: st.replaceAll('_', ' ').toUpperCase(),
                                tone: st == 'delayed'
                                    ? CatalystBadgeTone.danger
                                    : st == 'idle'
                                        ? CatalystBadgeTone.neutral
                                        : CatalystBadgeTone.success,
                              ),
                              if (widget.isStaff)
                                CatalystButton(
                                  label: 'Update Live Bus',
                                  size: CatalystButtonSize.compact,
                                  onPressed: () => _updateLiveLocationDialog(r),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: CatalystSpacing.s8),
                      Text(
                        'Live Location: ${r['current_stop_name'] ?? r['start_point']}  |  ETA: ${r['eta_minutes'] ?? '-'} min  |  Driver: ${r['driver_name'] ?? '-'} (${r['driver_phone'] ?? '-'})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            }),
          if (_passes.isNotEmpty) ...[
            const SizedBox(height: CatalystSpacing.s16),
            Text('Active Bus Passes (${_passes.length})',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: CatalystSpacing.s8),
            ..._passes.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s4),
                  child: CatalystCard(
                    padding: const EdgeInsets.all(CatalystSpacing.s12),
                    child: Text(
                      '${p['pass_number']} | ${p['students']?['pin_number'] ?? ''} ${p['students']?['profiles']?['full_name'] ?? ''} | Route ${p['transport_routes']?['route_code'] ?? ''} | Stop: ${p['boarding_stop']}',
                    ),
                  ),
                )),
          ],
        ],
      ],
    );
  }
}
