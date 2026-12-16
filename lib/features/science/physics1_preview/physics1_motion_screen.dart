import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/templates/response/ox_clause_choices.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/templates/node_v2/spec.dart';
import 'package:morpheusmath/templates/node_v2/template.dart';

import 'physics1_motion_data.dart';
import 'physics_balance_data.dart';
import 'physics_balance_figures.dart';
import 'package:morpheusmath/templates/response/prerequisite_check_screen.dart';

const physics1Stages = ['개념 대화', '개념 OX', '자료 해석', '실전문제 1', '실전문제 2'];
const _datasets = ['OX', 'D', 'R1-', 'R2-'];
const _blue = Color(0xFF235690);
const _burgundy = Color(0xFF873046);

const _graphs = {
  'C-04': GraphSpec(
    tMax: 3,
    vMax: 4,
    vTitle: 'x (m)',
    grid: true,
    shapes: [
      GLine([(0, 1), (1, 3), (2, 3), (3, 2)], _blue),
    ],
  ),
  'C-04-speed': GraphSpec(
    tMax: 3,
    vMax: 3,
    vTitle: '속력 (m/s)',
    grid: true,
    shapes: [
      GLine([(0, 2), (3, 2)], _blue),
    ],
  ),
  'R2-A': GraphSpec(
    tMax: 3,
    vMax: 8,
    vStep: 1,
    grid: true,
    vTitle: 'x (m)',
    shapes: [
      GLine([(0, 1), (1, 3), (2, 5), (3, 5)], _blue),
      GLine([(0, 7), (1, 6), (2, 5), (3, 4)], _burgundy, dashed: true),
    ],
    labels: [
      GLabel(2.7, 5.65, 'A', color: _blue),
      GLabel(.2, 7.35, 'B', color: _burgundy),
    ],
  ),
  'R2-B': GraphSpec(
    tMax: 4,
    vMax: 2.6,
    grid: true,
    vTitle: '속력 (m/s)',
    tTicks: [0, 2, 4],
    vTicks: [0, 1, 2],
    shapes: [
      GLine([(0, 1), (2, 1)], _blue),
      GLine([(2, 2), (4, 2)], _blue),
      GLine([(0, 2), (2, 2)], _burgundy, dashed: true),
      GLine([(2, 1), (4, 1)], _burgundy, dashed: true),
    ],
    labels: [
      GLabel(1, 1.3, 'P', color: _blue),
      GLabel(3, 2.3, 'P', color: _blue),
      GLabel(1, 2.3, 'Q', color: _burgundy),
      GLabel(3, 1.3, 'Q', color: _burgundy),
    ],
  ),
};

final _conceptPlan = ElemLessonPlan(
  unitId: 'PHY1-M01',
  treeId: 'physics1-preview',
  title: '운동의 분류',
  steps: [
    for (var i = 0; i < motionConcept.length; i++)
      ElemConceptStep(
        title: motionConcept[i].title,
        beats: [
          for (var j = 0; j < motionConcept[i].lines.length; j++)
            ElemStepBeat(
              speech: motionConcept[i].lines[j],
              figure: _conceptFigure(
                motionConcept[i].material == 'C-04' && j == 2
                    ? 'C-04-speed'
                    : motionConcept[i].material,
              ),
            ),
          if (motionConcept[i].choices.isNotEmpty)
            ElemStepBeat(
              figure: _conceptFigure(motionConcept[i].material),
              prompt: ElemStepPrompt(
                question: switch (i) {
                  0 => '카메라가 주자를 놓친 이유는 무엇일까요?',
                  1 => '카메라는 어떤 정보를 더 확인해야 할까요?',
                  2 => '친구의 변위와 평균 속력을 골라요.',
                  3 => '1~2초에 카트는 어떻게 움직였나요?',
                  _ => '카메라의 어떤 설정을 갱신할까요?',
                },
                answer: switch (i) {
                  0 => ElemStepPrompt.openChoiceMarker,
                  1 => motionConcept[i].choices[1],
                  2 => motionConcept[i].choices[1],
                  _ => motionConcept[i].choices[2],
                },
                choices: motionConcept[i].choices,
                reactions: {
                  for (var j = 0; j < motionConcept[i].choices.length; j++)
                    motionConcept[i].choices[j]: motionConcept[i].feedback[j],
                },
                maxTries: 1,
              ),
            ),
        ],
      ),
  ],
);

ElemFigure _conceptFigure(String id) {
  if (id == 'C-02' || _graphs.containsKey(id)) {
    return ElemExternalFigure('physics1-motion-figure', args: [id]);
  }
  final m = motionMaterials[id]!;
  return ElemTableFigure(
    m.table.first,
    m.table.skip(1).toList(),
    caption: m.caption,
  );
}

final _balancePlan = ElemLessonPlan(
  unitId: 'PHY22-01-01',
  treeId: 'physics-2022',
  title: '평형과 돌림힘',
  steps: [
    for (var i = 0; i < balanceConcept.length; i++)
      ElemConceptStep(
        title: balanceConcept[i].title,
        beats: [
          for (var j = 0; j < balanceConcept[i].lines.length; j++) ...[
            if (i == balanceRepairScene && j == balanceRepairCalculationLine)
              ElemStepBeat(
                figure: _balanceFigure('repair'),
                prompt: const ElemStepPrompt(
                  question: balanceRepairPrediction,
                  choices: balanceRepairOptions,
                  answer: ElemStepPrompt.openChoiceMarker,
                  reactions: balanceRepairReactions,
                  maxTries: 1,
                ),
              ),
            ElemStepBeat(
              speech: balanceConcept[i].lines[j],
              figure: _balanceFigure(balanceVisuals[i][j]),
            ),
          ],
          if (balanceConcept[i].choices.isNotEmpty)
            ElemStepBeat(
              figure: _balanceFigure(balanceVisuals[i].last),
              prompt: ElemStepPrompt(
                question: balancePrompts[i],
                answer: balanceCorrect[i] < 0
                    ? ElemStepPrompt.openChoiceMarker
                    : balanceConcept[i].choices[balanceCorrect[i]],
                choices: balanceConcept[i].choices,
                reactions: {
                  for (var j = 0; j < balanceConcept[i].choices.length; j++)
                    balanceConcept[i].choices[j]: balanceConcept[i].feedback[j],
                },
                maxTries: 1,
              ),
            ),
        ],
      ),
  ],
);
ElemFigure _balanceFigure(String id) =>
    ElemExternalFigure('physics-balance-figure', args: [id]);

class PhysicsBalanceScreen extends StatelessWidget {
  const PhysicsBalanceScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Physics1MotionScreen(revised: true);
}

class Physics1MotionScreen extends StatefulWidget {
  const Physics1MotionScreen({super.key, this.revised = false});
  final bool revised;
  @override
  State<Physics1MotionScreen> createState() => _Physics1MotionScreenState();
}

class _Physics1MotionScreenState extends State<Physics1MotionScreen> {
  int _stage = -1, _page = 0, _unlocked = 0;
  int? _selected, _span;
  bool _submitted = false, _summary = false;
  final _responses = <String, bool>{};
  final _selectedAnswers = <String, int>{};
  final _pairedResults = <String, ({bool number, bool choice})>{};
  final _num = TextEditingController();
  final _scroll = ScrollController();
  List<MotionQuestion> _oxDeck = const [];
  String get _lessonTitle => widget.revised ? '평형과 돌림힘' : '운동의 분류';
  String get _courseTitle => widget.revised ? '물리학' : '물리학Ⅰ';
  List<MotionQuestion> get _bank =>
      widget.revised ? balanceQuestions : motionQuestions;

  @override
  void initState() {
    super.initState();
    if (widget.revised)
      ElemExternalFigures.register(
        'physics-balance-figure',
        (context, figure) => BalanceFigure(figure.args.single),
      );
    ElemExternalFigures.register('physics1-motion-figure', (context, figure) {
      final id = figure.args.single;
      if (id == 'C-02') {
        return Semantics(
          label: '굽은 트랙 위 속도 화살표. 길이는 같고 1초 동쪽, 2초 북동쪽, 3초 북쪽을 향해요.',
          child: const SizedBox(
            height: 180,
            width: 280,
            child: CustomPaint(
              key: ValueKey('motion-track-vectors'),
              painter: _TrackVectors(),
            ),
          ),
        );
      }
      return SizedBox(
        height: 180,
        width: 280,
        child: GraphView(_graphs[id]!, key: ValueKey('motion-graph-$id')),
      );
    });
  }

  @override
  void dispose() {
    _num.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _resetInput() {
    _selected = null;
    _span = null;
    _submitted = false;
    _num.clear();
  }

  List<MotionQuestion> get _deck => _stage == 1
      ? _oxDeck
      : _bank.where((q) => q.id.startsWith(_datasets[_stage - 1])).toList();

  void _open(int stage) {
    setState(() {
      _stage = stage;
      _page = 0;
      _summary = false;
      _responses.clear();
      _selectedAnswers.clear();
      _pairedResults.clear();
      _oxDeck = const [];
      _resetInput();
    });
    _goTop();
  }

  void _selectOxCount(int count) {
    final pool = _bank.where((q) => q.spans.isNotEmpty);
    final right = pool.where((q) => q.bad == null).toList()..shuffle();
    final wrong = pool.where((q) => q.bad != null).toList()..shuffle();
    setState(
      () =>
          _oxDeck = [...right.take(count ~/ 2), ...wrong.take(count ~/ 2)]
            ..shuffle(),
    );
  }

  void _goTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _goBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients)
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _back() {
    if (_stage == -1) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _stage = -1);
    }
  }

  void _nextQuestion() {
    setState(() {
      if (_page + 1 == _deck.length) {
        if (_stage == _unlocked && _unlocked + 1 < physics1Stages.length)
          _unlocked++;
        _summary = true;
      } else {
        _page++;
        _resetInput();
      }
    });
    _goTop();
  }

  void _submitQuestion(MotionQuestion question) {
    if (_submitted) return;
    final input = double.tryParse(_num.text.trim());
    setState(() {
      if (_selected != null) _selectedAnswers[question.id] = _selected!;
      _responses[question.id] = question.matches(
        choice: _selected,
        span: _span,
        number: input,
      );
      if (question.number != null && question.choices.isNotEmpty) {
        _pairedResults[question.id] = (
          number: input == question.number,
          choice: _selected == question.answer,
        );
      }
      _submitted = true;
    });
    FocusScope.of(context).unfocus();
    _goBottom();
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == 0) return _concept();
    final phase = _stage < 0 ? null : physics1Stages[_stage];
    return ElemPageScaffold(
      title: phase == null ? '$_courseTitle 학습실' : '$_lessonTitle · $phase',
      onBack: _back,
      showLeftScale: false,
      showRightScale: false,
      body: phase == null
          ? _map()
          : _summary
          ? _stageSummary()
          : _stage == 1
          ? _ox()
          : _question(),
    );
  }

  Widget _recapLink() => OutlinedButton.icon(
    key: const ValueKey('physics-balance-recap'),
    onPressed: () => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const BalanceRecapScreen()),
    ),
    icon: const Icon(Icons.open_in_full),
    label: const Text('평형과 돌림힘 안전 카드 크게 보기'),
  );

  Widget _map() => ListView(
    padding: const EdgeInsets.all(10),
    children: [
      ElemBubble(
        student: false,
        text: widget.revised
            ? '축제 간판을 수평으로 맞추고, 전시대가 넘어지지 않게 배치해 봐요.'
            : '물리학Ⅰ 첫 수업을 시작해요. 개념을 함께 살펴본 뒤, 새 자료로 혼자 풀어 봐요.',
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '01  $_lessonTitle',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              Text(
                widget.revised
                    ? '힘과 에너지 · 2022 개정 물리학 · 12물리01-01'
                    : '역학과 에너지 · 2015 개정 물리학Ⅰ',
              ),
              if (widget.revised) _recapLink(),
              if (widget.revised)
                TextButton.icon(
                  key: const ValueKey('physics-balance-prereq'),
                  onPressed: _openBalancePrerequisites,
                  icon: const Icon(Icons.replay_outlined),
                  label: const Text('연관 개념 확인'),
                ),
              const SizedBox(height: 8),
              for (var i = 0; i < physics1Stages.length; i++)
                ListTile(
                  key: ValueKey('motion-stage-$i'),
                  enabled: i <= _unlocked,
                  leading: Icon(
                    i <= _unlocked
                        ? Icons.menu_book_outlined
                        : Icons.lock_outline,
                  ),
                  title: Text(physics1Stages[i]),
                  trailing: i <= _unlocked
                      ? const Icon(Icons.chevron_right)
                      : null,
                  onTap: i <= _unlocked ? () => _open(i) : null,
                ),
            ],
          ),
        ),
      ),
    ],
  );

  void _openBalancePrerequisites() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => PrerequisiteCheckScreen(
          screenKey: const ValueKey('physics-balance-prereq-screen'),
          title: '평형과 돌림힘',
          intro: '간판이 기우는 이유를 보기 전에, 힘의 크기와 방향을 확인할까요?',
          questions: const [
            PrerequisiteQuestion(
              statement: '서로 반대 방향인 8 N과 5 N의 합력 크기는 3 N이다.',
              isTrue: true,
              explain: '반대 방향이면 8−5=3 N이고 8 N 쪽으로 작용해요.',
              topicId: 'force',
            ),
            PrerequisiteQuestion(
              statement: '탁자에 책을 놓으면 탁자가 받쳐 주므로 책에 중력이 작용하지 않는다.',
              isTrue: false,
              explain: '중력은 여전히 아래로 작용하고 탁자는 위로 밀어요.',
              topicId: 'support',
            ),
            PrerequisiteQuestion(
              statement: '평평한 바닥에 가만히 놓인 물체에는 바닥이 위로 주는 힘이 작용한다.',
              isTrue: true,
              explain: '물체에 바닥과 수직인 받침 힘이 작용해요.',
              topicId: 'support',
            ),
          ],
          topics: const [
            PrerequisiteTopic(
              id: 'force',
              label: '중1 과학 · 힘의 합성',
              review: ['한 직선에서 같은 방향인 8 N과 5 N은 합 13 N, 반대 방향이면 차 3 N이에요.'],
            ),
            PrerequisiteTopic(
              id: 'support',
              label: '중1 과학 · 물체에 작용하는 힘',
              review: ['탁자 위 책에는 아래로 중력, 위로 탁자의 받침 힘이 동시에 작용해요.'],
            ),
          ],
          passMark: 2,
          reopen: true,
          onStart: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Widget _twoPanes(String? material, List<Widget> children, Widget footer) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 700 && material != null;
        final panel = Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                key: const ValueKey('motion-scroll'),
                padding: const EdgeInsets.all(8),
                children: [
                  if (!wide && material != null) _material(material),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 3, 8, 0),
              child: Align(alignment: Alignment.centerRight, child: footer),
            ),
          ],
        );
        if (!wide) return panel;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [_material(material!)],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: panel),
          ],
        );
      },
    );
  }

  Widget _concept() => ElemStepConceptView(
    title: '$_courseTitle · $_lessonTitle',
    plan: widget.revised ? _balancePlan : _conceptPlan,
    accumulateDialogue: true,
    wrapChoices: true,
    koreanSteps: true,
    showRightScale: false,
    stepPicker: true,
    finishLabel: '개념 OX로',
    onFinish: () {
      if (_unlocked < 1) _unlocked = 1;
      _open(1);
    },
  );

  Widget _ox() {
    if (_oxDeck.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const ElemBubble(
            student: false,
            text:
                'O는 같은 버튼을 한 번 더 누르면 확정돼요. X는 틀린 구절을 고른 뒤 같은 구절을 한 번 더 누르면 확정돼요.',
          ),
          const SizedBox(height: 12),
          const Text('몇 문항 풀어볼까요?'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final count in [10, 20, if (!widget.revised) 30])
                OutlinedButton(
                  key: ValueKey('motion-ox-size-$count'),
                  onPressed: () => _selectOxCount(count),
                  child: Text('$count문항'),
                ),
            ],
          ),
        ],
      );
    }
    final q = _deck[_page];
    return _twoPanes(
      null,
      [
        Text(
          '${_page + 1} / ${_deck.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        OxClauseChoices(
          prefix: 'motion-ox',
          sentence: q.stem,
          clauses: q.spans,
          chooseClause: !_submitted && _selected == 1,
          canAnswer: !_submitted,
          selectedAnswer: _selected,
          selectedClause: _span,
          onTrue: () {
            if (_selected == 0) {
              _submitQuestion(q);
            } else {
              setState(() {
                _selected = 0;
                _span = null;
              });
            }
          },
          onFalse: () => setState(() {
            _selected = 1;
            _span = null;
          }),
          onClause: (i) {
            if (_span == i) {
              _submitQuestion(q);
            } else {
              setState(() => _span = i);
            }
          },
        ),
        if (!_submitted && (_selected == 0 || _span != null))
          Text(
            _selected == 0 ? 'O를 한 번 더 누르면 확정돼요.' : '선택한 구절을 한 번 더 누르면 확정돼요.',
          ),
        if (_submitted) ...[const SizedBox(height: 12), _answer(q)],
      ],
      FilledButton(
        key: const ValueKey('motion-next'),
        onPressed: _submitted ? _nextQuestion : null,
        child: const Text('다음'),
      ),
    );
  }

  Widget _question() {
    final deck = _deck;
    final q = deck[_page];
    final canSubmit =
        (q.choices.isEmpty || _selected != null) &&
        (q.number == null ||
            (double.tryParse(_num.text.trim())?.isFinite ?? false));
    return _twoPanes(
      q.material,
      [
        Text(
          '${_page + 1} / ${deck.length}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          q.stem,
          key: const ValueKey('motion-stem'),
          style: const TextStyle(
            fontSize: 17,
            height: 1.35,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (q.number != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: TextField(
              key: const ValueKey('motion-number'),
              controller: _num,
              enabled: !_submitted,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: q.choices.isEmpty ? '수치' : '(가) 수치',
                suffixText: q.unit,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        if (q.number != null && q.choices.isNotEmpty) const Text('(나) 보기 선택'),
        for (var i = 0; i < q.choices.length; i++)
          _choice(
            'motion-option-$i',
            q.spans.isNotEmpty ? q.choices[i] : '${'①②③④⑤'[i]} ${q.choices[i]}',
            _selected == i,
            () => setState(() {
              _selected = i;
              _span = null;
            }),
          ),
        if (_submitted && _stage != 4) ...[
          const SizedBox(height: 10),
          _answer(q),
        ],
      ],
      FilledButton(
        key: ValueKey(_submitted ? 'motion-next' : 'motion-submit'),
        onPressed: _submitted
            ? _nextQuestion
            : canSubmit
            ? () => _submitQuestion(q)
            : null,
        child: Text(_submitted ? '다음' : '제출'),
      ),
    );
  }

  Widget _choice(String key, String label, bool picked, VoidCallback change) =>
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: OutlinedButton(
          key: ValueKey(key),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: picked ? const Color(0xFFDCEBEF) : null,
          ),
          onPressed: _submitted ? null : change,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(label),
          ),
        ),
      );

  Widget _answer(MotionQuestion q) {
    final key = q.answer < 0
        ? ''
        : q.spans.isNotEmpty
        ? q.choices[q.answer]
        : '선택지 ${q.answer + 1}번';
    final number = q.number == null ? '' : '${q.number} ${q.unit}';
    final target = [number, key].where((s) => s.isNotEmpty).join(' · ');
    final paired = _pairedResults[q.id];
    final reply = widget.revised
        ? (balanceWrongReactions[q.id] ??
              const <int, String>{})[_selectedAnswers[q.id]]
        : null;
    final wrongPart = q.bad == null ? '' : '\n틀린 구절: ${q.spans[q.bad!]}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_responses[q.id] == true ? '맞았어요' : '다시 살펴봐요'} · 정답 $target$wrongPart',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        if (paired != null)
          Text(
            '(가) 수치: ${paired.number ? '맞음' : '틀림'} · (나) 선택: ${paired.choice ? '맞음' : '틀림'}',
          ),
        ElemBubble(
          student: false,
          text: reply == null ? q.why : '$reply\n${q.why}',
        ),
      ],
    );
  }

  Widget _stageSummary() {
    final right = _responses.values.where((x) => x).length;
    return _twoPanes(
      null,
      [
        Text(
          '${physics1Stages[_stage]} 완료',
          key: const ValueKey('motion-summary'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
        if (_stage > 0) Text('$right / ${_responses.length}문항'),
        if (_stage == 4 && widget.revised) _recapLink(),
        if (_stage == 4 && !widget.revised)
          for (final id in ['R2-A', 'R2-B'])
            ExpansionTile(
              key: ValueKey('motion-review-table-$id'),
              title: Text('$id 그래프 수치표로 복습'),
              children: [_material(id, review: true)],
            ),
        if (_stage > 0) ...[
          for (final q in _deck) ...[
            const SizedBox(height: 8),
            Text(q.stem),
            _answer(q),
          ],
        ],
      ],
      FilledButton(
        key: const ValueKey('motion-stage-next'),
        onPressed: () =>
            _stage + 1 < physics1Stages.length ? _open(_stage + 1) : _back(),
        child: Text(
          _stage + 1 < physics1Stages.length
              ? '${physics1Stages[_stage + 1]}로'
              : '학습 지도',
        ),
      ),
    );
  }

  Widget _material(String id, {bool review = false}) {
    final m = (widget.revised ? balanceMaterials : motionMaterials)[id]!;
    final graph = widget.revised ? null : _graphs[id];
    final diagram = widget.revised
        ? switch (id) {
            'R2-FORCE' => 'R2-FORCE',
            'R2-FOOT' => 'foot-exam',
            _ => null,
          }
        : null;
    return Card(
      key: ValueKey('motion-material-$id'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.caption,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            if (diagram != null)
              AspectRatio(
                aspectRatio: 360 / 194,
                child: BalanceFigure(diagram),
              ),
            if (graph != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SizedBox(
                  height: 218,
                  child: Semantics(
                    image: true,
                    label:
                        '${m.caption}. ${m.table.map((row) => row.join(', ')).join('. ')}',
                    child: ExcludeSemantics(
                      child: GraphView(
                        graph,
                        key: ValueKey('motion-graph-$id'),
                      ),
                    ),
                  ),
                ),
              ),
              Text(id == 'R2-A' ? 'A: 실선 · B: 점선' : 'P: 실선 · Q: 점선'),
            ],
            if ((graph == null && diagram == null) || review)
              const SizedBox(height: 8),
            if ((graph == null && diagram == null) || review)
              Table(
                key: ValueKey('motion-table-$id'),
                border: TableBorder.all(color: const Color(0xFFCEC4B1)),
                children: [
                  for (final row in m.table)
                    TableRow(
                      children: [
                        for (final cell in row)
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text(cell, textAlign: TextAlign.center),
                          ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackVectors extends CustomPainter {
  const _TrackVectors();

  @override
  void paint(Canvas canvas, Size size) {
    final s = (size.width / 280).clamp(0.0, size.height / 180).toDouble();
    canvas.save();
    canvas.translate((size.width - 280 * s) / 2, (size.height - 180 * s) / 2);
    canvas.scale(s);
    final track = Path()
      ..moveTo(23, 144)
      ..lineTo(114, 144)
      ..quadraticBezierTo(200, 144, 200, 58)
      ..lineTo(200, 22);
    canvas.drawPath(
      track,
      Paint()
        ..color = const Color(0xFFCFC4B3)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 18,
    );
    canvas.drawPath(
      track,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final pen = Paint()
      ..color = _blue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const diagonal = .7071067812;
    const marks = [
      (Offset(76, 144), Offset(1, 0), Offset(66, 155), '1초'),
      (
        Offset(178.5, 122.5),
        Offset(diagonal, -diagonal),
        Offset(183, 132),
        '2초',
      ),
      (Offset(200, 61), Offset(0, -1), Offset(213, 53), '3초'),
    ];
    for (final (start, direction, labelAt, label) in marks) {
      final end = start + direction * 33;
      final perpendicular = Offset(-direction.dy, direction.dx);
      canvas.drawCircle(start, 3.8, pen);
      canvas.drawLine(start, end, pen);
      canvas.drawLine(end, end - direction * 8 + perpendicular * 5, pen);
      canvas.drawLine(end, end - direction * 8 - perpendicular * 5, pen);
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: _blue,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, labelAt);
      text.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrackVectors oldDelegate) => false;
}
