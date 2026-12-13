import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/catalyst_ui.dart';
import '../../academic/presentation/academic_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/exam_repository.dart';
import '../domain/exam_models.dart';

class AiExamPrepScreen extends ConsumerStatefulWidget {
  const AiExamPrepScreen({super.key});

  @override
  ConsumerState<AiExamPrepScreen> createState() => _AiExamPrepScreenState();
}

class _AiExamPrepScreenState extends ConsumerState<AiExamPrepScreen> {
  String? _selectedSubjectId;
  String _mode = 'explain';
  final _promptController = TextEditingController();
  bool _generating = false;
  String? _latestResponse;
  int? _remainingToday;
  List<AiStudySession> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final list =
          await ref.read(examRepositoryProvider).fetchStudentAiSessions();
      if (mounted) setState(() => _history = list);
    } catch (_) {}
  }

  Future<void> _askAi() async {
    if (_selectedSubjectId == null || _promptController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      _generating = true;
      _latestResponse = null;
    });

    try {
      final data = await ref.read(examRepositoryProvider).promptAiPrep(
            subjectId: _selectedSubjectId!,
            prompt: _promptController.text.trim(),
            mode: _mode,
          );
      if (mounted) {
        setState(() {
          _latestResponse = data['response_markdown']?.toString();
          _remainingToday = (data['remaining_today'] as num?)?.toInt();
        });
        _promptController.clear();
        _loadHistory();
      }
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'AI Prep notice: $e',
            tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clean;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.aiEnabled ?? true)) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: CleanCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          title: 'AI Exam Preparation Assistant',
          subtitle: 'Syllabus-grounded study assistant & practice generator',
          child: const CatalystEmptyState(
            icon: LucideIcons.ban,
            title: 'AI Exam Prep Disabled',
            message:
                'Your institution has turned off the AI Exam Preparation module on this plan.',
          ),
        ),
      );
    }
    final subjects = ref.watch(subjectsProvider).value ?? [];

    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CleanCard(
            accentBorderColor: c.warning,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(LucideIcons.info, size: 17, color: c.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Academic help only. Grounded in your uploaded syllabus units where available. AI can make mistakes — verify critical facts with your course textbook & faculty.',
                    style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CleanCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            title: 'AI Exam Preparation Assistant',
            subtitle:
                'Syllabus-grounded explanations, practice quizzes, mock tests, and exam study plans',
            trailing: _remainingToday != null
                ? CleanStatusBadge(
                    label: '$_remainingToday prompts remaining today',
                    tone: CleanStatusTone.blue,
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CleanDropdown<String>(
                  label: 'Select Subject',
                  expandTrigger: true,
                  value: _selectedSubjectId ?? '',
                  options: [
                    const CleanDropdownOption(
                      value: '',
                      label: 'Choose a subject...',
                    ),
                    ...subjects.map(
                      (sub) => CleanDropdownOption(
                        value: sub.id,
                        label: '${sub.code} — ${sub.name}',
                      ),
                    ),
                  ],
                  onChanged: (val) =>
                      setState(() => _selectedSubjectId = val.isEmpty ? null : val),
                ),
                const SizedBox(height: 14),
                Text(
                  'Study Mode',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in const {
                      'explain': 'Explain Topic',
                      'practice': 'Practice Questions',
                      'mock_test': 'Mock Test',
                      'study_plan': 'Study Plan',
                      'summarize': 'Summarize Unit',
                    }.entries)
                      Material(
                        color: _mode == entry.key ? c.primary : c.surfaceWhite,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          onTap: () => setState(() => _mode = entry.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                              border: Border.all(
                                color: _mode == entry.key
                                    ? c.primary
                                    : c.borderLight,
                              ),
                            ),
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _mode == entry.key
                                    ? c.primaryForeground
                                    : c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                CatalystTextField(
                  controller: _promptController,
                  label: 'Topic or Study Goal',
                  hint:
                      'e.g. Explain AVL Tree rotations with balance factor examples...',
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: CleanButton(
                    label: 'Generate Study Aid',
                    icon: LucideIcons.sparkles,
                    isLoading: _generating,
                    onPressed: _selectedSubjectId == null ? null : _askAi,
                  ),
                ),
              ],
            ),
          ),
          if (_latestResponse != null) ...[
            const SizedBox(height: 16),
            CleanCard(
              accentBorderColor: c.accentBlue,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CleanStatusBadge(
                    label: 'AI Response',
                    tone: CleanStatusTone.blue,
                    icon: LucideIcons.sparkles,
                  ),
                  const SizedBox(height: 10),
                  SelectableText(
                    _latestResponse!,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Text(
            'Recent Study Sessions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (_history.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.bookOpenCheck,
              title: 'No study sessions yet',
              message:
                  'Select a subject and ask a topic question above to start.',
            )
          else
            ..._history.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CleanCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                s.prompt,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            CleanButton(
                              label: 'Delete',
                              variant: CleanButtonVariant.ghost,
                              size: CleanButtonSize.compact,
                              icon: LucideIcons.trash2,
                              onPressed: () async {
                                var confirmed = false;
                                final ok =
                                    await showCleanStatefulSidePanel<bool>(
                                  context: context,
                                  title: 'Delete Study Session',
                                  subtitle:
                                      'Remove this saved AI response from history',
                                  builder: (ctx, setPanel) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.prompt,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: c.surfaceMuted,
                                          borderRadius: BorderRadius.circular(
                                              AppTheme.radiusMd),
                                          border:
                                              Border.all(color: c.borderLight),
                                        ),
                                        child: CheckboxListTile(
                                          value: confirmed,
                                          onChanged: (v) => setPanel(
                                              () => confirmed = v ?? false),
                                          controlAffinity:
                                              ListTileControlAffinity.leading,
                                          dense: true,
                                          title: Text(
                                            'Confirm permanently deleting this AI study session.',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: c.textPrimary,
                                            ),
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
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                      ),
                                      const SizedBox(width: 8),
                                      CleanButton(
                                        label: 'Confirm & Delete',
                                        variant: CleanButtonVariant.destructive,
                                        onPressed: confirmed
                                            ? () => Navigator.pop(ctx, true)
                                            : null,
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  await ref
                                      .read(examRepositoryProvider)
                                      .deleteStudentAiSession(s.id);
                                  if (mounted) {
                                    setState(() => _history.removeWhere(
                                        (item) => item.id == s.id));
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                        Divider(height: 20, color: c.borderSubtle),
                        SelectableText(
                          s.responseMarkdown,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
