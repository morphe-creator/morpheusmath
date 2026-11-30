/// 개발자 전용: 문제 틀·개념 페이지 틀을 표본 문항으로 미리 본다.
///
/// 일반 학생 화면에는 올리지 않는다. 입구는 [MidLabEntryScreen]에서
/// [AdminConfig.isAdminFromPrefs] 가 참일 때만 보인다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class MidLabTemplatePreviewScreen extends StatelessWidget {
  const MidLabTemplatePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: '문제 틀 미리보기',
      right: '개발자',
      body: ListView(
        key: const ValueKey('mid-lab-template-preview'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          const Text(
            '문제 틀은 왼쪽이 문항, 오른쪽이 연습장입니다. 필기는 저장되지 않습니다.',
            style: TextStyle(color: EyChrome.inkSoft, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35),
          ),
          const SizedBox(height: 12),
          const ElemPaneLabel('문제 틀'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in _problemItems(context)) _tile(context, item),
            ],
          ),
          const SizedBox(height: 20),
          const ElemPaneLabel('개념 페이지 틀'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in _conceptItems()) _tile(context, item),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, _PreviewItem item) {
    return FilledButton(
      key: ValueKey('mid-lab-preview-${item.key}'),
      style: elemFilled(),
      onPressed: () {
        ElemPageSfx.play(ElemSfxEvent.tap);
        Navigator.of(context).push(MaterialPageRoute<void>(builder: item.builder));
      },
      child: Text(item.label),
    );
  }
}

class _PreviewItem {
  const _PreviewItem({required this.key, required this.label, required this.builder});
  final String key;
  final String label;
  final WidgetBuilder builder;
}

List<_PreviewItem> _problemItems(BuildContext context) {
  final plane = ElemPlaneFigure(points: const [('A', 2, 3)]);
  return [
    _PreviewItem(
      key: ElemPageTypes.choice,
      label: '객관식',
      builder: (_) => _ProblemSample(
        title: '객관식',
        problem: ElemProblem(
          prompt: '다음 중 y가 x에 정비례하는 것은?',
          answer: 'y = 3x',
          explanation: 'y = ax 꼴이 정비례예요.',
          choices: const ['y = 3x', 'y = x + 3', 'y = {3/x}'],
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.choiceFigure,
      label: '그림 객관식',
      builder: (_) => _ProblemSample(
        title: '그림 객관식',
        problem: ElemProblem(
          prompt: '점 A는 제몇 사분면에 있을까요?',
          answer: '1',
          explanation: 'x좌표와 y좌표가 모두 양수라서 제1사분면이에요.',
          choices: const ['1', '2', '3', '4'],
          figure: plane,
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.input,
      label: '주관식',
      builder: (_) => _ProblemSample(
        title: '주관식',
        problem: const ElemProblem(
          prompt: '2x + 5 = 11의 해는?',
          answer: '3',
          explanation: '양변에서 5를 빼면 2x = 6, x = 3이에요.',
          signed: true,
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.inputFigure,
      label: '그림 주관식',
      builder: (_) => _ProblemSample(
        title: '그림 주관식',
        problem: ElemProblem(
          prompt: '점 A의 x좌표는?',
          answer: '2',
          explanation: '원점에서 오른쪽으로 2칸이라서 2예요.',
          figure: plane,
          signed: true,
        ),
      ),
    ),
  ];
}

List<_PreviewItem> _conceptItems() {
  final flow = ElemConceptFigures.lookup('mix02_flow', caption: '계산 순서')!;
  final compare = ElemConceptFigures.lookup('mix01_compare', caption: '괄호가 있으면 값이 달라요')!;
  return [
    _PreviewItem(
      key: ElemPageTypes.intro,
      label: '인트로',
      builder: (_) => ElemStepConceptView(
        title: '인트로 미리보기',
        finishLabel: '목록으로',
        plan: const ElemLessonPlan(
          unitId: 'preview',
          treeId: '미리-인트로',
          title: '인트로',
          steps: [
            ElemConceptStep(
              title: '시작',
              type: ElemPageTypes.intro,
              fields: {'question': '사칙계산의 순서는 어떻게 정할까?', 'unitTitle': '식의 계산'},
              beats: [ElemStepBeat()],
            ),
          ],
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.dialogue,
      label: '대화',
      builder: (_) => ElemStepConceptView(
        title: '대화 미리보기',
        finishLabel: '목록으로',
        plan: const ElemLessonPlan(
          unitId: 'preview',
          treeId: '미리-대화',
          title: '대화',
          steps: [
            ElemConceptStep(
              title: '이항',
              type: ElemPageTypes.dialogue,
              beats: [
                ElemStepBeat(
                  speech: '등호를 기준으로 항을 옮길 때 부호가 바뀌어요.',
                  boardExpr: 'x + 5 = 11',
                  boardRule: '이항하면 부호가 바뀐다',
                  prompt: ElemStepPrompt(question: 'x + 5 = 11의 해는?', answer: '6', hint: '양변에서 5를 빼요.', reveal: 'x = 11 − 5 = 6'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.infographic,
      label: '인포그래픽',
      builder: (_) => ElemStepConceptView(
        title: '인포그래픽 미리보기',
        finishLabel: '목록으로',
        plan: ElemLessonPlan(
          unitId: 'preview',
          treeId: '미리-인포',
          title: '인포그래픽',
          steps: [
            ElemConceptStep(
              title: '계산 순서',
              type: ElemPageTypes.infographic,
              beats: [
                ElemStepBeat(speech: '괄호 안을 먼저, 그다음 곱셈·나눗셈, 마지막에 덧셈·뺄셈이에요.', figure: flow),
              ],
            ),
          ],
        ),
      ),
    ),
    _PreviewItem(
      key: ElemPageTypes.compare,
      label: '비교',
      builder: (_) => ElemStepConceptView(
        title: '비교 미리보기',
        finishLabel: '목록으로',
        plan: ElemLessonPlan(
          unitId: 'preview',
          treeId: '미리-비교',
          title: '비교',
          steps: [
            ElemConceptStep(
              title: '괄호가 있으면',
              type: ElemPageTypes.compare,
              beats: [
                ElemStepBeat(speech: '같은 숫자라도 괄호가 있으면 값이 달라질 수 있어요.', figure: compare),
              ],
            ),
          ],
        ),
      ),
    ),
  ];
}

class _ProblemSample extends StatefulWidget {
  const _ProblemSample({required this.title, required this.problem});

  final String title;
  final ElemProblem problem;

  @override
  State<_ProblemSample> createState() => _ProblemSampleState();
}

class _ProblemSampleState extends State<_ProblemSample> {
  var _input = '';
  String? _picked;
  var _answered = false;

  ElemProblem get p => widget.problem;

  void _submit(String value) {
    ElemPageSfx.play(p.isCorrect(value) ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      _picked = value;
      _input = value;
      _answered = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ok = _answered && p.isCorrect(_picked ?? _input);
    return ElemPageScaffold(
      title: '미리보기 · ${widget.title}',
      right: '연습장 있음',
      body: ElemProblemPracticeBody(
        problem: p,
        padKey: widget.title,
        kindLabel: widget.title,
        answerBox: p.isChoice
            ? null
            : Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  key: const ValueKey('elem-answer-box'),
                  constraints: const BoxConstraints(minWidth: 120),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: EyChrome.seal, width: 2.5),
                  ),
                  child: Text(
                    _input.isEmpty ? '?' : _input,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: EyChrome.ink, fontSize: 36, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
        feedback: !_answered
            ? null
            : Container(
                key: const ValueKey('elem-feedback'),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                decoration: BoxDecoration(
                  color: ok ? EyChrome.choiceCorrect : EyChrome.choiceWrong,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: elemMathText(
                  ok ? '맞았어요!  ${p.explanation}' : '정답은 ${p.answer}.  ${p.explanation}',
                  style: TextStyle(
                    color: ok ? EyChrome.correctInk : EyChrome.wrongInk,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
      ),
      bottom: p.isChoice ? _choices() : _keys(),
    );
  }

  Widget _choices() => Row(
        children: [
          for (var i = 0; i < p.choices!.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                key: ValueKey('elem-choice-$i'),
                style: elemOutlined(),
                onPressed: _answered ? null : () => _submit(p.choices![i]),
                child: FittedBox(fit: BoxFit.scaleDown, child: elemMathText(p.choices![i])),
              ),
            ),
          ],
        ],
      );

  Widget _keys() => Row(
        children: [
          for (final (i, k) in [for (var d = 1; d <= 10; d++) '${d % 10}', ...p.extraKeys].indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: OutlinedButton(
                key: ValueKey('elem-key-${k == '.' ? 'dot' : k == '/' ? 'slash' : k}'),
                style: elemOutlined().copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: const WidgetStatePropertyAll(Size(40, 50)),
                ),
                onPressed: _answered || _input.length >= p.inputLimit ? null : () {
                  ElemPageSfx.play(ElemSfxEvent.tap);
                  setState(() => _input += k);
                },
                child: Text(k == '-' ? kMinus : k, style: const TextStyle(fontSize: 22)),
              ),
            ),
          ],
          const SizedBox(width: 8),
          OutlinedButton(
            key: const ValueKey('elem-key-del'),
            style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 50))),
            onPressed: _answered || _input.isEmpty ? null : () => setState(() => _input = _input.substring(0, _input.length - 1)),
            child: const Text('지우기'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const ValueKey('elem-key-ok'),
            style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(72, 50))),
            onPressed: _answered || _input.isEmpty ? null : () => _submit(_input),
            child: const Text('확인'),
          ),
        ],
      );
}