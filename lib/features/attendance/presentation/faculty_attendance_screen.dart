import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_overlays.dart';
import '../../../core/ui/widgets/catalyst_states.dart';
import '../../../core/ui/widgets/catalyst_text_field.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_models.dart';

class FacultyAttendanceScreen extends ConsumerStatefulWidget {
  const FacultyAttendanceScreen({super.key});

  @override
  ConsumerState<FacultyAttendanceScreen> createState() =>
      _FacultyAttendanceScreenState();
}

class _FacultyAttendanceScreenState
    extends ConsumerState<FacultyAttendanceScreen> {
  String? _selectedSectionId;
  String? _selectedSubjectId;
  final _topicCtrl = TextEditingController();
  List<StudentAttendanceItem> _students = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    if (_selectedSectionId == null) return;
    setState(() => _isLoading = true);
    try {
      final list = await ref
          .read(attendanceRepositoryProvider)
          .fetchStudentsForSection(_selectedSectionId!);
      setState(() => _students = list);
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Failed to load students: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submit() async {
    final boot = ref.read(bootControllerProvider).value;
    if (boot == null ||
        boot.collegeId == null ||
        _selectedSectionId == null ||
        _selectedSubjectId == null ||
        _students.isEmpty) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(attendanceRepositoryProvider).submitAttendance(
            collegeId: boot.collegeId!,
            sectionId: _selectedSectionId!,
            subjectId: _selectedSubjectId!,
            facultyId: boot.userId ?? '',
            markedBy: boot.userId ?? '',
            sessionDate: DateTime.now(),
            items: _students,
            topicCovered: _topicCtrl.text.trim(),
          );
      if (mounted) {
        CatalystToast.show(context, 'Attendance recorded successfully',
            tone: CatalystToastTone.success);
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Queued offline for sync',
            tone: CatalystToastTone.warning);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(sectionsProvider);
    final subjectsAsync = ref.watch(subjectsProvider);

    final presentCount = _students.where((s) => s.status == 'present').length;
    final absentCount = _students.where((s) => s.status == 'absent').length;

    return Padding(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mark Attendance',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Select section and subject. Offline submissions auto-sync.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              if (_students.isNotEmpty)
                CatalystButton(
                  label: 'Submit Attendance',
                  icon: LucideIcons.check,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Wrap(
            spacing: CatalystSpacing.s16,
            runSpacing: CatalystSpacing.s16,
            children: [
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSectionId,
                  decoration: const InputDecoration(
                    labelText: 'Section',
                    border: OutlineInputBorder(),
                  ),
                  items: (sectionsAsync.value ?? [])
                      .map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedSectionId = val);
                    _loadStudents();
                  },
                ),
              ),
              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSubjectId,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                  ),
                  items: (subjectsAsync.value ?? [])
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('${s.code} - ${s.name}')))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedSubjectId = val),
                ),
              ),
              SizedBox(
                width: 280,
                child: CatalystTextField(
                  controller: _topicCtrl,
                  label: 'Topic Covered (Optional)',
                  hint: 'e.g., B-Trees & Indexing',
                ),
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          if (_students.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
              child: Row(
                children: [
                  CatalystBadge(
                    label: 'Present: $presentCount',
                    tone: CatalystBadgeTone.success,
                  ),
                  const SizedBox(width: CatalystSpacing.s8),
                  CatalystBadge(
                    label: 'Absent: $absentCount',
                    tone: CatalystBadgeTone.danger,
                  ),
                  const Spacer(),
                  CatalystButton(
                    label: 'Mark All Present',
                    variant: CatalystButtonVariant.secondary,
                    onPressed: () {
                      setState(() {
                        _students = _students
                            .map((s) => s.copyWith(status: 'present'))
                            .toList();
                      });
                    },
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const CatalystSkeletonLoader(height: 250)
                : _students.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.clipboardCheck,
                        title: 'Select a Section',
                        message:
                            'Choose a section above to load enrolled students.',
                      )
                    : ListView.separated(
                        itemCount: _students.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: CatalystSpacing.s8),
                        itemBuilder: (context, index) {
                          final stu = _students[index];
                          final isPresent = stu.status == 'present';
                          return CatalystCard(
                            child: ListTile(
                              title: Text(stu.fullName),
                              subtitle: Text('PIN: ${stu.pinNumber}'),
                              trailing: SegmentedButton<String>(
                                segments: const [
                                  ButtonSegment(
                                      value: 'present', label: Text('P')),
                                  ButtonSegment(
                                      value: 'absent', label: Text('A')),
                                  ButtonSegment(
                                      value: 'late', label: Text('L')),
                                ],
                                selected: {stu.status},
                                onSelectionChanged: (set) {
                                  setState(() {
                                    _students[index] =
                                        stu.copyWith(status: set.first);
                                  });
                                },
                              ),
                              leading: CircleAvatar(
                                backgroundColor: isPresent
                                    ? Colors.green.withValues(alpha: 0.15)
                                    : Colors.red.withValues(alpha: 0.15),
                                child: Icon(
                                  isPresent
                                      ? LucideIcons.check
                                      : LucideIcons.x,
                                  color: isPresent ? Colors.green : Colors.red,
                                  size: 18,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
