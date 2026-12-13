import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/data/academic_repository.dart';
import '../../academic/domain/academic_models.dart';
import '../../academic/presentation/academic_providers.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  StudentRecord? _student;
  List<Map<String, dynamic>> _enrollments = [];
  List<Map<String, dynamic>> _documents = [];
  bool _loading = true;
  bool _uploading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(academicRepositoryProvider);
      final stu = await repo.fetchCurrentStudentRecord();
      var enrollments = <Map<String, dynamic>>[];
      var documents = <Map<String, dynamic>>[];
      if (stu != null) {
        enrollments = await repo.fetchStudentEnrollments(stu.id);
        documents = await repo.fetchStudentDocuments(stu.id);
      }
      if (mounted) {
        setState(() {
          _student = stu;
          _enrollments = enrollments;
          _documents = documents;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _uploadDocDialog() async {
    final stu = _student;
    final collegeId = ref.read(collegeIdProvider);
    if (stu == null || collegeId == null) return;

    final titleCtrl = TextEditingController();
    var docType = 'id_proof';

    final ok = await showCatalystDialog<bool>(
      context: context,
      title: 'Upload Personal Document',
      content: StatefulBuilder(
        builder: (ctx, setD) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CatalystTextField(
              controller: titleCtrl,
              label: 'Document Title',
              hint: 'e.g. 10th Memo / Transfer Certificate',
            ),
            const SizedBox(height: CatalystSpacing.s12),
            DropdownButtonFormField<String>(
              initialValue: docType,
              decoration: const InputDecoration(labelText: 'Document Type'),
              items: const [
                DropdownMenuItem(value: 'id_proof', child: Text('ID Proof')),
                DropdownMenuItem(
                    value: 'marksheet', child: Text('Prior Marksheet')),
                DropdownMenuItem(
                    value: 'transfer_cert',
                    child: Text('Transfer Certificate')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => setD(() => docType = v ?? 'id_proof'),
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
          label: 'Choose File & Upload',
          icon: LucideIcons.upload,
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(context, true);
          },
        ),
      ],
    );

    if (ok != true) return;
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await picked.readAsBytes();
      await ref.read(academicRepositoryProvider).uploadStudentDocument(
            collegeId: collegeId,
            studentId: stu.id,
            title: titleCtrl.text.trim(),
            documentType: docType,
            bytes: bytes,
            fileName: picked.name,
          );
      if (mounted) {
        CatalystToast.show(context, 'Document uploaded cleanly.',
            tone: CatalystToastTone.success);
      }
      _load();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'Upload failed: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (_loading) {
      return const CatalystLoadingState(message: 'Loading student dossier...');
    }
    if (_error != null) {
      return CatalystErrorState(message: _error!, onRetry: _load);
    }

    final stu = _student;
    if (stu == null) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.userX,
          title: 'Student record unavailable',
          message:
              'Your user profile is not linked to an active student record yet.',
        ),
      );
    }

    final profile = stu.profiles ?? {};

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
                  Text('Academic Profile & Documents',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text('Personal details, class history, and verified records.',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              CatalystButton(
                label: 'Refresh',
                variant: CatalystButtonVariant.ghost,
                icon: LucideIcons.refreshCw,
                onPressed: _load,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      profile['full_name']?.toString() ?? 'Student',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    CatalystBadge(
                      label: stu.isActive ? 'ACTIVE STUDENT' : 'INACTIVE',
                      tone: stu.isActive
                          ? CatalystBadgeTone.success
                          : CatalystBadgeTone.danger,
                    ),
                  ],
                ),
                const Divider(height: CatalystSpacing.s20),
                Wrap(
                  spacing: CatalystSpacing.s24,
                  runSpacing: CatalystSpacing.s12,
                  children: [
                    _InfoKV(label: 'PIN Number', value: stu.pinNumber, mono: true),
                    _InfoKV(
                      label: 'Admission No',
                      value: stu.admissionNumber ?? '-',
                      mono: true,
                    ),
                    _InfoKV(
                      label: 'Email',
                      value: profile['email']?.toString() ?? '-',
                    ),
                    _InfoKV(
                      label: 'Phone',
                      value: profile['phone']?.toString() ?? '-',
                    ),
                    _InfoKV(
                      label: 'Guardian Name',
                      value: stu.parentName ?? '-',
                    ),
                    _InfoKV(
                      label: 'Guardian Contact',
                      value: stu.parentPhone ?? '-',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s20),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Class & Enrollment History',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: CatalystSpacing.s12),
                if (_enrollments.isEmpty)
                  Text(
                    'No class enrollments recorded yet.',
                    style: TextStyle(color: c.textSecondary),
                  )
                else
                  ..._enrollments.map((enr) {
                    final sec = enr['sections'] as Map<String, dynamic>? ?? {};
                    final cls = sec['classes'] as Map<String, dynamic>? ?? {};
                    final yr =
                        enr['academic_years'] as Map<String, dynamic>? ?? {};
                    final status = enr['status']?.toString() ?? 'active';
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${cls['name'] ?? ''} - Sec ${sec['name'] ?? ''} (${yr['name'] ?? ''})  |  Roll: ${enr['roll_number'] ?? '-'}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          CatalystBadge(
                            label: status.toUpperCase(),
                            tone: status == 'active'
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.accent,
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s20),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: CatalystSpacing.s12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Student Documents',
                        style: Theme.of(context).textTheme.titleLarge),
                    CatalystButton(
                      label: 'Upload Document',
                      icon: LucideIcons.upload,
                      size: CatalystButtonSize.compact,
                      isLoading: _uploading,
                      onPressed: _uploadDocDialog,
                    ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s12),
                if (_documents.isEmpty)
                  Text(
                    'No personal documents uploaded yet.',
                    style: TextStyle(color: c.textSecondary),
                  )
                else
                  ..._documents.map((doc) {
                    final verified = doc['verified'] == true;
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CatalystSpacing.s8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc['title']?.toString() ?? 'Document',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  doc['document_type']?.toString() ?? '-',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          CatalystBadge(
                            label: verified ? 'VERIFIED' : 'PENDING',
                            tone: verified
                                ? CatalystBadgeTone.success
                                : CatalystBadgeTone.warning,
                          ),
                          const SizedBox(width: CatalystSpacing.s8),
                          CatalystButton(
                            label: 'Open',
                            variant: CatalystButtonVariant.secondary,
                            size: CatalystButtonSize.compact,
                            onPressed: () async {
                              final url = await ref
                                  .read(academicRepositoryProvider)
                                  .getStudentDocumentSignedUrl(
                                      doc['storage_path'].toString());
                              await launchUrl(Uri.parse(url));
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoKV extends StatelessWidget {
  const _InfoKV({required this.label, required this.value, this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: CatalystSpacing.s4),
          Text(
            value,
            style: mono
                ? catalystMonoStyle(context, fontSize: 14)
                : Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
