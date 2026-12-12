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
import '../data/exam_repository.dart';
import '../domain/exam_models.dart';

class AiExamPrepScreen extends ConsumerStatefulWidget {
  const AiExamPrepScreen({super.key});

  @override
  ConsumerState<AiExamPrepScreen> createState() => _AiExamPrepScreenState();
}

class _AiExamPrepScreenState extends ConsumerState<AiExamPrepScreen> {
  String? _selectedSubjectId;
  final _promptCtrl = TextEditingController();
  bool _isLoading = false;
  String? _currentMarkdown;
  int? _remainingToday;
  List<AiStudySession> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final list = await ref.read(examRepositoryProvider).fetchStudentAiSessions();
      setState(() => _history = list);
    } catch (_) {}
  }

  Future<void> _askAi() async {
    if (_selectedSubjectId == null || _promptCtrl.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final res = await ref.read(examRepositoryProvider).promptAiPrep(
            subjectId: _selectedSubjectId!,
            prompt: _promptCtrl.text.trim(),
          );

      final session = res['session'] as Map<String, dynamic>;
      final remaining = res['remaining_today'] as int?;

      setState(() {
        _currentMarkdown = session['response_markdown'] as String?;
        _remainingToday = remaining;
      });
      _promptCtrl.clear();
      _loadHistory();
    } catch (e) {
      if (mounted) {
        CatalystToast.show(context, 'AI Tutor: $e', tone: CatalystToastTone.danger);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider);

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
                    'AI Exam Preparation',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: CatalystSpacing.s4),
                  Text(
                    'Ask Claude AI for practice questions, explanations, or syllabus summaries.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              if (_remainingToday != null)
                CatalystBadge(
                  label: 'Daily Attempts Remaining: $_remainingToday',
                  tone: CatalystBadgeTone.accent,
                ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s20),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSubjectId,
                  decoration: const InputDecoration(
                    labelText: 'Select Target Subject',
                    border: OutlineInputBorder(),
                  ),
                  items: (subjectsAsync.value ?? [])
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('${s.code} - ${s.name}')))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedSubjectId = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s12),
          Row(
            children: [
              Expanded(
                child: CatalystTextField(
                  controller: _promptCtrl,
                  label: 'What would you like to revise?',
                  hint: 'e.g. Generate 5 multiple-choice questions on Database Normalization with answers',
                ),
              ),
              const SizedBox(width: CatalystSpacing.s12),
              CatalystButton(
                label: 'Generate',
                icon: LucideIcons.sparkles,
                isLoading: _isLoading,
                onPressed: _askAi,
              ),
            ],
          ),
          const SizedBox(height: CatalystSpacing.s24),
          Expanded(
            child: _currentMarkdown != null
                ? CatalystCard(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'AI Response',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              CatalystButton(
                                label: 'Clear',
                                variant: CatalystButtonVariant.secondary,
                                onPressed: () => setState(() => _currentMarkdown = null),
                              ),
                            ],
                          ),
                          const Divider(),
                          SelectableText(_currentMarkdown!),
                        ],
                      ),
                    ),
                  )
                : _history.isEmpty
                    ? const CatalystEmptyState(
                        icon: LucideIcons.bot,
                        title: 'Ready for Exam Prep',
                        message: 'Select a subject and prompt AI for practice questions or study guides.',
                      )
                    : ListView.separated(
                        itemCount: _history.length,
                        separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s8),
                        itemBuilder: (context, index) {
                          final h = _history[index];
                          return CatalystCard(
                            child: ListTile(
                              leading: const Icon(LucideIcons.messageSquare),
                              title: Text(h.prompt),
                              subtitle: Text(
                                h.responseMarkdown,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => setState(() => _currentMarkdown = h.responseMarkdown),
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
