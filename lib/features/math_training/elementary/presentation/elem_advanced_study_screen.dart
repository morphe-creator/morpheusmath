import 'dart:math';
import 'package:flutter/material.dart';

import '../data/elem_progress_store.dart';
import '../domain/elem_advanced.dart';
import '../domain/elem_advanced_study.dart';
import '../domain/elem_course.dart';
import 'elem_concept_screen.dart';
import 'elem_practice_screen.dart';
import 'elem_math_text.dart';

class ElemAdvancedStudyScreen extends StatefulWidget {
  const ElemAdvancedStudyScreen({
    super.key,
    required this.base,
    required this.step,
    required this.plans,
    required this.store,
    required this.enableSound,
    required this.practiceCount,
    required this.levelLabel,
    required this.contentGrade,
  });

  final ElemTree base;
  final ElemAdvancedStep step;
  final List<ElemAdvancedTypePlan> plans;
  final ElemProgressStore? store;
  final bool enableSound;
  final int practiceCount;
  final String levelLabel;
  final int contentGrade;

  @override
  State<ElemAdvancedStudyScreen> createState() =>
      _ElemAdvancedStudyScreenState();
}

class _ElemAdvancedStudyScreenState extends State<ElemAdvancedStudyScreen> {
  final _practicePrompts = <String>{};

  Future<void> _type(int type, {required bool guided}) async {
    final plan = widget.plans[type];
    final title = widget.step.typeTitles[type];
    if (guided) {
      final play = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ElemConceptScreen(
            title: title,
            screens: plan.guide,
            finishLabel: '이 유형 문제 풀기',
          ),
        ),
      );
      if (!mounted || play != true) return;
    }
    await _play(
      ElemAdvancedStudy.practice(
        widget.base,
        widget.step,
        type,
        plan,
        onPrompt: _practicePrompts.add,
      ),
    );
  }

  Future<void> _play(
    ElemTree tree, {
    List<ElemProblem> Function(Random)? assessment,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ElemPracticeScreen(
          tree: tree,
          stageIndex: 0,
          store: widget.store,
          enableSound: widget.enableSound,
          skipTypeGuidance: true,
          questionCount: widget.practiceCount,
          problemSet: assessment,
          contentGrade: widget.contentGrade,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.plans.length;
    final examCount = ElemAdvancedStudy.assessmentQuestionCount(count);
    final evalId = ElemAdvancedStudy.assessmentId(widget.base, widget.step);
    final score = widget.store?.bestGrade(evalId)?.label;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.base.title} · ${widget.levelLabel}'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '유형별 학습',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text('먼저 호롱이와 풀이를 살펴보거나, 원하는 유형을 바로 풀어 보세요.'),
            const SizedBox(height: 8),
            for (var i = 0; i < count; i++)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      elemMathText(
                        '${i + 1}. ${widget.step.typeTitles[i]}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          OutlinedButton.icon(
                            key: ValueKey('elem-advanced-study-guide-$i'),
                            onPressed: () => _type(i, guided: true),
                            icon: const Icon(Icons.menu_book_outlined),
                            label: const Text('호롱이와 풀어보기'),
                          ),
                          TextButton(
                            key: ValueKey('elem-advanced-study-direct-$i'),
                            onPressed: () => _type(i, guided: false),
                            child: const Text('바로 풀기'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Divider(),
            Text(
              '$count개 유형 · 총 $examCount문제 · 순서 섞기${score == null ? '' : ' · 최고 등급 $score'}',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('elem-advanced-study-assessment'),
                onPressed: () => _play(
                  ElemAdvancedStudy.assessment(widget.base, widget.step),
                  assessment: (random) => ElemAdvancedStudy.assessmentSet(
                    random,
                    widget.step,
                    widget.plans,
                    practicePrompts: _practicePrompts,
                  ),
                ),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text(ElemAdvancedStudy.assessmentTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
