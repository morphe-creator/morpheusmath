import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_diagnostic.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_theme.dart';

class StudyPlanDiagnosticResult {
  const StudyPlanDiagnosticResult({
    required this.scores,
    this.skipped = false,
  });

  final Map<String, UnitDiagnosticScore> scores;
  final bool skipped;
}

class StudyPlanDiagnosticScreen extends StatefulWidget {
  const StudyPlanDiagnosticScreen({
    super.key,
    required this.units,
    required this.questionsPerUnit,
  });

  final List<StudyPlanCatalogUnit> units;
  final int questionsPerUnit;

  @override
  State<StudyPlanDiagnosticScreen> createState() =>
      _StudyPlanDiagnosticScreenState();
}

class _StudyPlanDiagnosticItem {
  _StudyPlanDiagnosticItem({
    required this.unit,
    required this.problem,
  });

  final StudyPlanCatalogUnit unit;
  final MathProblem problem;
  var answered = false;
  var correct = false;
}

class _StudyPlanDiagnosticScreenState extends State<StudyPlanDiagnosticScreen> {
  final _generator = MathProblemGenerator();
  final _items = <_StudyPlanDiagnosticItem>[];
  var _index = 0;
  var _loading = true;
  var _input = '';
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    final per = widget.questionsPerUnit < 2 ? 2 : widget.questionsPerUnit;
    for (final unit in widget.units) {
      try {
        final problems = _generator.generate(unit.unitId, per);
        for (final problem in problems) {
          _items.add(_StudyPlanDiagnosticItem(unit: unit, problem: problem));
        }
      } catch (_) {
        // 생성 실패한 단원은 결과에서 건너뛴 것으로 둔다.
      }
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _setInput(String value) {
    setState(() => _input = value);
    if (_controller.text != value) {
      _controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  bool _isCorrect(MathProblem problem, String raw) {
    String norm(String s) => s.replaceAll(RegExp(r'\s+'), '').toLowerCase();
    return norm(raw) == norm(problem.answer);
  }

  void _submit(String raw) {
    if (_items.isEmpty) return;
    final item = _items[_index];
    if (item.answered) return;
    setState(() {
      item.answered = true;
      item.correct = _isCorrect(item.problem, raw);
    });
  }

  void _goNext() {
    if (_index + 1 < _items.length) {
      setState(() {
        _index += 1;
        _input = '';
        _controller.clear();
      });
      return;
    }
    _finish(skipped: false);
  }

  void _skipUnit() {
    final currentId = _items.isEmpty ? null : _items[_index].unit.unitId;
    if (currentId == null) {
      _finish(skipped: true);
      return;
    }
    // 현재 단원의 남은 문항은 미응답으로 두고 다음 단원으로.
    var nextIndex = _index + 1;
    while (nextIndex < _items.length &&
        _items[nextIndex].unit.unitId == currentId) {
      nextIndex++;
    }
    if (nextIndex >= _items.length) {
      _finish(skipped: false);
      return;
    }
    setState(() {
      _index = nextIndex;
      _input = '';
      _controller.clear();
    });
  }

  void _finish({required bool skipped}) {
    final scores = <String, UnitDiagnosticScore>{};
    if (!skipped) {
      final grouped = <String, List<_StudyPlanDiagnosticItem>>{};
      for (final item in _items) {
        grouped.putIfAbsent(item.unit.unitId, () => []).add(item);
      }
      for (final entry in grouped.entries) {
        final answered = entry.value.where((i) => i.answered).toList();
        scores[entry.key] = UnitDiagnosticScore(
          correct: answered.where((i) => i.correct).length,
          total: answered.length,
        );
      }
    }
    Navigator.of(context).pop(
      StudyPlanDiagnosticResult(scores: scores, skipped: skipped),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: StudyPlanTheme.background,
        child: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: StudyPlanTheme.accent,
                  ),
                )
              : _items.isEmpty
              ? _EmptyDiag(onSkip: () => _finish(skipped: true))
              : _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final item = _items[_index];
    final problem = item.problem;
    final mcCount = multipleChoiceOptionCount(problem);
    final unitIds = widget.units.map((u) => u.unitId).toList();
    final unitPos = unitIds.indexOf(item.unit.unitId) + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close, color: StudyPlanTheme.text),
              ),
              Expanded(
                child: Text(
                  '진단 ${item.unit.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: StudyPlanTheme.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                '단원 $unitPos/${widget.units.length} · ${_index + 1}/${_items.length}',
                style: const TextStyle(color: StudyPlanTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              Text(
                problem.question,
                style: const TextStyle(
                  color: StudyPlanTheme.text,
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              if (problem.isOxQuiz)
                _OxRow(
                  enabled: !item.answered,
                  onPick: (v) {
                    _setInput(v);
                    _submit(v);
                  },
                )
              else if (mcCount != null)
                for (var i = 1; i <= mcCount; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: item.answered
                          ? null
                          : () {
                              _setInput('$i');
                              _submit('$i');
                            },
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('$i번'),
                      ),
                    ),
                  )
              else ...[
                TextField(
                  controller: _controller,
                  enabled: !item.answered,
                  style: const TextStyle(color: StudyPlanTheme.text),
                  decoration: const InputDecoration(
                    hintText: '답을 입력하거나 아래에 적어 주세요',
                    hintStyle: TextStyle(color: StudyPlanTheme.muted),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: StudyPlanTheme.gold),
                    ),
                  ),
                  onChanged: (v) => _input = v,
                ),
                const SizedBox(height: 12),
                IgnorePointer(
                  ignoring: item.answered,
                  child: AnswerInkPad(
                    enabled: !item.answered,
                    onRecognized: _setInput,
                    height: 120,
                  ),
                ),
              ],
              if (item.answered) ...[
                const SizedBox(height: 16),
                Text(
                  item.correct ? '맞았어요.' : '정답은 ${problem.answer}이에요.',
                  style: TextStyle(
                    color: item.correct
                        ? StudyPlanTheme.accent
                        : StudyPlanTheme.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (problem.explanation.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    problem.explanation,
                    style: const TextStyle(
                      color: StudyPlanTheme.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              if (!item.answered && mcCount == null && !problem.isOxQuiz)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _input.trim().isEmpty
                        ? null
                        : () => _submit(_input),
                    style: FilledButton.styleFrom(
                      backgroundColor: StudyPlanTheme.accent,
                      foregroundColor: StudyPlanTheme.bgTop,
                    ),
                    child: const Text('확인'),
                  ),
                ),
              if (item.answered)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _goNext,
                    style: FilledButton.styleFrom(
                      backgroundColor: StudyPlanTheme.accent,
                      foregroundColor: StudyPlanTheme.bgTop,
                    ),
                    child: Text(
                      _index + 1 < _items.length ? '다음' : '진단 마치기',
                    ),
                  ),
                ),
              Row(
                children: [
                  TextButton(
                    onPressed: _skipUnit,
                    child: const Text('이 단원 건너뛰기'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _finish(skipped: true),
                    child: const Text(
                      '전부 건너뛰기',
                      style: TextStyle(color: StudyPlanTheme.gold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OxRow extends StatelessWidget {
  const _OxRow({required this.enabled, required this.onPick});

  final bool enabled;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final label in const ['O', 'X'])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: OutlinedButton(
                onPressed: enabled ? () => onPick(label) : null,
                child: Text(label, style: const TextStyle(fontSize: 20)),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyDiag extends StatelessWidget {
  const _EmptyDiag({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '이 범위에서는 진단 문항을 만들지 못했어요. 보통으로 두고 계획을 이어갈게요.',
              textAlign: TextAlign.center,
              style: TextStyle(color: StudyPlanTheme.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onSkip, child: const Text('계속')),
          ],
        ),
      ),
    );
  }
}