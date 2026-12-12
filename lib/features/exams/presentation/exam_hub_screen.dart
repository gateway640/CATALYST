import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/ui/catalyst_tokens.dart';
import '../../../core/ui/widgets/catalyst_badge.dart';
import '../../../core/ui/widgets/catalyst_button.dart';
import '../../../core/ui/widgets/catalyst_card.dart';
import '../../../core/ui/widgets/catalyst_overlays.dart';
import '../../academic/presentation/academic_providers.dart';
import 'ai_exam_prep_screen.dart';

class ExamHubScreen extends StatefulWidget {
  const ExamHubScreen({super.key});

  @override
  State<ExamHubScreen> createState() => _ExamHubScreenState();
}

class _ExamHubScreenState extends State<ExamHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam & Preparation Hub'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(LucideIcons.zap, size: 18),
              text: 'Instant Exam & Validate',
            ),
            Tab(
              icon: Icon(LucideIcons.sparkles, size: 18),
              text: 'Prepare & Learn',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _InstantExamValidateTab(),
          AiExamPrepScreen(),
        ],
      ),
    );
  }
}

class _InstantExamValidateTab extends ConsumerStatefulWidget {
  const _InstantExamValidateTab();

  @override
  ConsumerState<_InstantExamValidateTab> createState() =>
      _InstantExamValidateTabState();
}

class _InstantExamValidateTabState
    extends ConsumerState<_InstantExamValidateTab> {
  String? _selectedSubjectId;
  int _questionCount = 5;
  bool _examStarted = false;
  bool _validated = false;
  final Map<int, String> _selectedAnswers = {};

  static const _sampleQuestions = [
    {
      'q': 'Which normal form eliminates transitive dependencies?',
      'options': ['1NF', '2NF', '3NF', 'BCNF'],
      'answer': '3NF',
    },
    {
      'q': 'What is the time complexity of binary search on a sorted array?',
      'options': ['O(n)', 'O(log n)', 'O(n log n)', 'O(1)'],
      'answer': 'O(log n)',
    },
    {
      'q': 'Which HTTP status code indicates an unauthenticated request?',
      'options': ['200', '401', '403', '404'],
      'answer': '401',
    },
    {
      'q': 'In Postgres, which feature enforces row-level tenant isolation?',
      'options': ['Foreign Keys', 'Row Level Security (RLS)', 'Views', 'Triggers'],
      'answer': 'Row Level Security (RLS)',
    },
    {
      'q': 'Which data structure uses LIFO (Last In, First Out) ordering?',
      'options': ['Queue', 'Stack', 'Linked List', 'Hash Table'],
      'answer': 'Stack',
    },
  ];

  void _startExam() {
    if (_selectedSubjectId == null) {
      CatalystToast.show(context, 'Please select a subject first.',
          tone: CatalystToastTone.warning);
      return;
    }
    setState(() {
      _examStarted = true;
      _validated = false;
      _selectedAnswers.clear();
    });
  }

  void _validateExam() {
    setState(() => _validated = true);
    final score = _calculateScore();
    CatalystToast.show(
      context,
      'Validated! Score: $score / $_questionCount',
      tone: score >= (_questionCount / 2)
          ? CatalystToastTone.success
          : CatalystToastTone.warning,
    );
  }

  int _calculateScore() {
    int score = 0;
    for (int i = 0; i < _questionCount; i++) {
      final q = _sampleQuestions[i % _sampleQuestions.length];
      if (_selectedAnswers[i] == q['answer']) {
        score++;
      }
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CatalystSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Instant Exam & Validate',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: CatalystSpacing.s4),
          Text(
            'Configure a quick practice test and validate your answers immediately.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: CatalystSpacing.s20),
          CatalystCard(
            child: Wrap(
              spacing: CatalystSpacing.s16,
              runSpacing: CatalystSpacing.s16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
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
                  width: 180,
                  child: DropdownButtonFormField<int>(
                    initialValue: _questionCount,
                    decoration: const InputDecoration(
                      labelText: 'Questions',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5 Questions')),
                      DropdownMenuItem(value: 10, child: Text('10 Questions')),
                      DropdownMenuItem(value: 20, child: Text('20 Questions')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _questionCount = val);
                    },
                  ),
                ),
                CatalystButton(
                  label: _examStarted ? 'Restart Exam' : 'Create Instant Exam',
                  icon: LucideIcons.play,
                  onPressed: _startExam,
                ),
              ],
            ),
          ),
          const SizedBox(height: CatalystSpacing.s24),
          if (_examStarted) ...[
            if (_validated)
              Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s16),
                child: CatalystBadge(
                  label: 'Final Score: ${_calculateScore()} / $_questionCount',
                  tone: CatalystBadgeTone.success,
                ),
              ),
            ...List.generate(_questionCount, (index) {
              final q = _sampleQuestions[index % _sampleQuestions.length];
              final options = q['options'] as List<String>;
              final correct = q['answer'] as String;
              final chosen = _selectedAnswers[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: CatalystSpacing.s12),
                child: CatalystCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${index + 1}. ${q['q']}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: CatalystSpacing.s8),
                      ...options.map((opt) {
                        final isSelected = chosen == opt;
                        Color? tileColor;
                        if (_validated) {
                          if (opt == correct) {
                            tileColor = Colors.green.withValues(alpha: 0.12);
                          } else if (isSelected && opt != correct) {
                            tileColor = Colors.red.withValues(alpha: 0.12);
                          }
                        }
                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: tileColor,
                            borderRadius:
                                BorderRadius.circular(CatalystRadius.control),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              isSelected
                                  ? LucideIcons.circleCheck
                                  : LucideIcons.circle,
                              size: 18,
                            ),
                            title: Text(opt),
                            onTap: _validated
                                ? null
                                : () => setState(
                                    () => _selectedAnswers[index] = opt),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: CatalystSpacing.s16),
            if (!_validated)
              CatalystButton(
                label: 'Validate Answers',
                icon: LucideIcons.checkCheck,
                onPressed: _validateExam,
              ),
          ],
        ],
      ),
    );
  }
}
