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

    final c = context.clean;
    final titleCtrl = TextEditingController();
    var docType = 'id_proof';
    var confirmed = false;

    final ok = await showCleanStatefulSidePanel<bool>(
      context: context,
      width: 480,
      title: 'Upload Personal Document',
      subtitle: 'Store verified student identification or academic memos',
      builder: (ctx, setPanel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CatalystTextField(
            controller: titleCtrl,
            label: 'Document Title *',
            hint: 'e.g. 10th Memo / Transfer Certificate',
          ),
          const SizedBox(height: 12),
          CleanDropdown<String>(
            label: 'Document Type',
            expandTrigger: true,
            value: docType,
            options: const [
              CleanDropdownOption(value: 'id_proof', label: 'ID Proof'),
              CleanDropdownOption(
                  value: 'marksheet', label: 'Prior Marksheet'),
              CleanDropdownOption(
                  value: 'transfer_cert', label: 'Transfer Certificate'),
              CleanDropdownOption(value: 'other', label: 'Other'),
            ],
            onChanged: (v) => setPanel(() => docType = v),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: c.borderLight),
            ),
            child: CheckboxListTile(
              value: confirmed,
              onChanged: (v) => setPanel(() => confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: Text(
                'Confirm uploading this document to my private college dossier.',
                style: TextStyle(fontSize: 12.5, color: c.textPrimary),
              ),
            ),
          ),
        ],
      ),
      footerBuilder: (ctx, _) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CleanButton(
            label: 'Cancel',
            variant: CleanButtonVariant.outline,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          const SizedBox(width: 8),
          CleanButton(
            label: 'Choose File & Upload',
            icon: LucideIcons.upload,
            onPressed: confirmed
                ? () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx, true);
                  }
                : null,
          ),
        ],
      ),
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
    final c = context.clean;

    if (_loading) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: const [
            ShadSkeleton(height: 180),
            SizedBox(height: 16),
            ShadSkeleton(height: 120),
            SizedBox(height: 16),
            ShadSkeleton(height: 140),
          ],
        ),
      );
    }
    if (_error != null) {
      return CatalystErrorState(message: _error!, onRetry: _load);
    }

    final stu = _student;
    if (stu == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: CleanCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          title: 'My Profile & Docs',
          subtitle: 'Personal details, class history, and verified records',
          child: const CatalystEmptyState(
            icon: LucideIcons.userX,
            title: 'Student record unavailable',
            message:
                'Your user profile is not linked to an active student record yet.',
          ),
        ),
      );
    }

    final profile = stu.profiles ?? {};

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: profile['full_name']?.toString() ?? 'Student',
            subtitle:
                'Verified PIN identity, admission details, and guardian contacts',
            trailing: CleanStatusBadge(
              label: stu.isActive ? 'ACTIVE STUDENT' : 'INACTIVE',
              tone: stu.isActive
                  ? CleanStatusTone.success
                  : CleanStatusTone.danger,
            ),
            child: Wrap(
              spacing: 24,
              runSpacing: 14,
              children: [
                _InfoKV(
                  label: 'PIN Number',
                  value: stu.pinNumber,
                  mono: true,
                ),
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
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: 'Class & Enrollment History',
            subtitle: 'Active and historical academic year class placements',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_enrollments.isEmpty)
                  Text(
                    'No class enrollments recorded yet.',
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  )
                else
                  ..._enrollments.map((enr) {
                    final sec = enr['sections'] as Map<String, dynamic>? ?? {};
                    final cls = sec['classes'] as Map<String, dynamic>? ?? {};
                    final yr =
                        enr['academic_years'] as Map<String, dynamic>? ?? {};
                    final status = enr['status']?.toString() ?? 'active';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${cls['name'] ?? ''} - Sec ${sec['name'] ?? ''} (${yr['name'] ?? ''})  •  Roll: ${enr['roll_number'] ?? '-'}',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          CleanStatusBadge(
                            label: status.toUpperCase(),
                            tone: status == 'active'
                                ? CleanStatusTone.success
                                : CleanStatusTone.blue,
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: 'Student Documents',
            subtitle: 'Uploaded verification certificates and identity records',
            trailing: CleanButton(
              label: 'Upload Document',
              icon: LucideIcons.upload,
              size: CleanButtonSize.compact,
              isLoading: _uploading,
              onPressed: _uploadDocDialog,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_documents.isEmpty)
                  Text(
                    'No personal documents uploaded yet.',
                    style: TextStyle(fontSize: 13, color: c.textSecondary),
                  )
                else
                  ..._documents.map((doc) {
                    final verified = doc['verified'] == true;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.canvasBackground,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(color: c.borderLight),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc['title']?.toString() ?? 'Document',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    doc['document_type']?.toString() ?? '-',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CleanStatusBadge(
                              label: verified ? 'VERIFIED' : 'PENDING',
                              tone: verified
                                  ? CleanStatusTone.success
                                  : CleanStatusTone.warning,
                            ),
                            const SizedBox(width: 8),
                            CleanButton(
                              label: 'Open',
                              variant: CleanButtonVariant.outline,
                              size: CleanButtonSize.compact,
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
    final c = context.clean;
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: c.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: mono
                ? catalystMonoStyle(context, fontSize: 14)
                : TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
          ),
        ],
      ),
    );
  }
}
