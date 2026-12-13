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
    final c = context.colors;
    final boot = ref.watch(bootControllerProvider).value;
    if (!(boot?.aiEnabled ?? true)) {
      return const Padding(
        padding: EdgeInsets.all(CatalystSpacing.s24),
        child: CatalystEmptyState(
          icon: LucideIcons.ban,
          title: 'AI Exam Prep Disabled',
          message:
              'Your institution has turned off the AI Exam Preparation module on this plan.',
        ),
      );
    }
    final subjects = ref.watch(subjectsProvider).value ?? [];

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
                  Text('AI Exam Preparation',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Syllabus-grounded explanations, practice quizzes, mock tests, and exam study plans.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (_remainingToday != null)
                CatalystBadge(
                  label: '$_remainingToday prompts remaining today',
                  tone: CatalystBadgeTone.accent,
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s12),
          CatalystCard(
            padding: const EdgeInsets.all(CatalystSpacing.s12),
            child: Row(
              children: [
                Icon(LucideIcons.info, size: 18, color: c.warning),
                const SizedBox(width: CatalystSpacing.s8),
                Expanded(
                  child: Text(
                    'Academic help only. Grounded in your uploaded syllabus units where available. AI can make mistakes — verify critical facts with your course textbook & faculty.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s16),
          CatalystCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedSubjectId,
                  decoration:
                      const InputDecoration(labelText: 'Select Subject'),
                  items: subjects
                      .map((sub) => DropdownMenuItem(
                            value: sub.id,
                            child: Text('${sub.code} — ${sub.name}'),
                          ))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedSubjectId = val),
                ),
                const SizedBox(height: CatalystSpacing.s12),
                Wrap(
                  spacing: CatalystSpacing.s8,
                  runSpacing: CatalystSpacing.s8,
                  children: [
                    for (final entry in const {
                      'explain': 'Explain Topic',
                      'practice': 'Practice Questions',
                      'mock_test': 'Mock Test',
                      'study_plan': 'Study Plan',
                      'summarize': 'Summarize Unit',
                    }.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _mode == entry.key,
                        onSelected: (_) => setState(() => _mode = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: CatalystSpacing.s12),
                CatalystTextField(
                  controller: _promptController,
                  label: 'Topic or Study Goal',
                  hint:
                      'e.g. Explain AVL Tree rotations with balance factor examples...',
                  maxLines: 3,
                ),
                const SizedBox(height: CatalystSpacing.s12),
                Align(
                  alignment: Alignment.centerRight,
                  child: CatalystButton(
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
            const SizedBox(height: CatalystSpacing.s20),
            CatalystCard(
              child: SelectableText(
                _latestResponse!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
          const SizedBox(height: CatalystSpacing.s24),
          Text('Recent Study Sessions',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: CatalystSpacing.s12),
          if (_history.isEmpty)
            const CatalystEmptyState(
              icon: LucideIcons.bookOpenCheck,
              title: 'No study sessions yet',
              message:
                  'Select a subject and ask a topic question above to start.',
            )
          else
            ..._history.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                  child: CatalystCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                s.prompt,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete session',
                              icon: const Icon(LucideIcons.trash2, size: 16),
                              onPressed: () async {
                                await ref
                                    .read(examRepositoryProvider)
                                    .deleteStudentAiSession(s.id);
                                if (mounted) {
                                  setState(() => _history
                                      .removeWhere((item) => item.id == s.id));
                                }
                              },
                            ),
                          ],
                        ),
                        const Divider(height: CatalystSpacing.s16),
                        SelectableText(s.responseMarkdown),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
