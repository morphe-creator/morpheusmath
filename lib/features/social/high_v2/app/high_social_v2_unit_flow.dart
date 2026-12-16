/// 고등 사회 v2 한 단원 흐름: 단원 지도 → 노드 화면(push) → 노드를 끝내면 지도로 돌아오며 다음 노드가 열린다.
///
/// 공용 템플릿 화면(정적)을 [SocFlowScope]로 감싸 버튼 · 보기 · 지도 노드 누름을 받아 실제 학습 흐름으로 잇는다.
///  · 개념: 쉬운 예 → 개념학습 → [핵심 용어 카드] → 개념대화 (주 버튼으로 넘김)
///  · Step: ① 자료 소통(설명 → 확인 질문) → ② 수치 변형 풀이 3문제(보기 고르기 → 채점 → 해설)
///  · 게임: 인터랙션 게임(템플릿 그대로) → 결과 화면 「다음」
///  · 실전: 학력평가형 문항 전부(보기 고르기 → 해설)
///  · 심화: 확장 화면 (주 버튼으로 넘김)
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_frame.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_progress.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_rewards.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/template/template.dart';

/// 노드를 마쳤을 때 (노드 위치, 첫 시도 정답 수, 문항 수)
typedef HighSocV2NodeDone = void Function(int node, int correct, int total);

class HighSocV2UnitFlowScreen extends StatefulWidget {
  const HighSocV2UnitFlowScreen({super.key, required this.unit, this.initialDone = 0, this.onNodeDone, this.random, this.onWorksheet, this.onAnswer});

  final UnitSpec unit;
  final int initialDone;

  /// 처음으로 마친 노드(지도의 다음 칸이 열릴 때)만 불린다. 다시 푼 노드는 부르지 않는다.
  final HighSocV2NodeDone? onNodeDone;

  /// 변형 문제 고르기(시험에서 고정)
  final math.Random? random;

  /// 단원 지도 「학습지」 버튼 (null 이면 숨김)
  final VoidCallback? onWorksheet;

  /// 문제 보기를 골랐을 때(정답 여부) — 정답음 · 오답음
  final ValueChanged<bool>? onAnswer;

  @override
  State<HighSocV2UnitFlowScreen> createState() => _HighSocV2UnitFlowScreenState();
}

class _HighSocV2UnitFlowScreenState extends State<HighSocV2UnitFlowScreen> {
  late int _done = widget.initialDone.clamp(0, highSocV2NodeCount(widget.unit));

  int get _n => highSocV2NodeCount(widget.unit);

  Widget _nodeScreen(int i, void Function(int correct, int total) finish) {
    final u = widget.unit;
    final rnd = widget.random ?? math.Random();
    return switch (highSocV2NodeKind(u, i)) {
      HighSocV2NodeKind.concept => _PagesPlayer(unit: u, kind: _Pages.concept, onFinish: () => finish(1, 1)),
      HighSocV2NodeKind.step => _StepPlayer(unit: u, stepIndex: i - 1, random: rnd, onFinish: finish, onAnswer: widget.onAnswer),
      HighSocV2NodeKind.game => _GamePlayer(unit: u, onFinish: finish),
      HighSocV2NodeKind.mock => _MockPlayer(unit: u, onFinish: finish, onAnswer: widget.onAnswer),
      HighSocV2NodeKind.deep => _PagesPlayer(unit: u, kind: _Pages.deep, onFinish: () => finish(1, 1)),
    };
  }

  void _open(int i) {
    if (i > _done || i >= _n) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (routeCtx) => HighSocV2Frame(
        child: _nodeScreen(i, (correct, total) {
          Navigator.of(routeCtx).maybePop();
          _complete(i, correct, total);
        }),
      ),
    ));
  }

  void _complete(int i, int correct, int total) {
    if (!mounted || i != _done || _done >= _n) return;
    setState(() => _done++);
    widget.onNodeDone?.call(i, correct, total);
  }

  @override
  Widget build(BuildContext context) => HighSocV2Frame(
        child: SocFlowScope(
          onBack: () => Navigator.of(context).maybePop(),
          onOpenNode: _open,
          unlocked: _done.clamp(0, _n - 1),
          onWorksheet: widget.onWorksheet,
          child: UnitTreeMapScreen(key: ValueKey('hsv2Road$_done'), unit: widget.unit, done: _done),
        ),
      );
}

bool _isNext(ActionS a) => a.kind == Act.primary;
bool _isReplay(ActionS a) => a.label.contains('한 번 더 설명') || a.label.contains('다시 설명');

void _popNode(BuildContext context) => Navigator.of(context).maybePop();

// ───────────────────────── 개념 · 심화: 화면 넘기기 ─────────────────────────
enum _Pages { concept, deep }

class _PagesPlayer extends StatefulWidget {
  const _PagesPlayer({required this.unit, required this.kind, required this.onFinish});
  final UnitSpec unit;
  final _Pages kind;
  final VoidCallback onFinish;
  @override
  State<_PagesPlayer> createState() => _PagesPlayerState();
}

class _PagesPlayerState extends State<_PagesPlayer> {
  int _i = 0;
  int get _len => widget.kind == _Pages.concept ? widget.unit.concept.length : widget.unit.deep.length;

  void _onAction(ActionS a) {
    if (!_isNext(a)) return;
    if (_i + 1 >= _len) {
      widget.onFinish();
    } else {
      setState(() => _i++);
    }
  }

  @override
  Widget build(BuildContext context) => SocFlowScope(
        onBack: () => _i > 0 ? setState(() => _i--) : _popNode(context),
        onAction: _onAction,
        child: KeyedSubtree(
          key: ValueKey('hsv2Page${widget.kind.name}$_i'),
          child: widget.kind == _Pages.concept ? ConceptNodeScreen(unit: widget.unit, stepIndex: _i) : DeepBridgeNodeScreen(unit: widget.unit, stepIndex: _i),
        ),
      );
}

// ───────────────────────── Step: 자료 소통 → 변형 풀이 ─────────────────────────
/// 한 Step에서 푸는 변형 문제 수
const int kHighSocV2VariantsPerStep = 3;

/// 규칙의 모든 유효한 수치 조합
List<Map<String, int>> highSocV2AllParams(VariantRule rule) {
  final out = <Map<String, int>>[];
  void go(int i, Map<String, int> cur) {
    if (out.length > 5000) return;
    if (i == rule.params.length) {
      if (rule.valid(cur)) out.add(Map.of(cur));
      return;
    }
    final p = rule.params[i];
    for (var x = p.min; x <= p.max; x += p.step) {
      cur[p.name] = x;
      go(i + 1, cur);
    }
    cur.remove(p.name);
  }

  go(0, {});
  return out.isEmpty ? [rule.defaults] : out;
}

/// 변형 문제의 정답 보기 위치 (practiceScreen과 같은 규칙)
int highSocV2PracticeAnswer(VariantRule rule, Map<String, int> p) {
  final inst = rule.build(p);
  return inst.choices != null ? inst.correct : buildOptions(inst).indexOf(inst.correct);
}

class _StepPlayer extends StatefulWidget {
  const _StepPlayer({required this.unit, required this.stepIndex, required this.random, required this.onFinish, this.onAnswer});
  final ValueChanged<bool>? onAnswer;
  final UnitSpec unit;
  final int stepIndex;
  final math.Random random;
  final void Function(int correct, int total) onFinish;
  @override
  State<_StepPlayer> createState() => _StepPlayerState();
}

class _StepPlayerState extends State<_StepPlayer> {
  late final StepSpec _st = widget.unit.steps[widget.stepIndex];
  late final List<Map<String, int>> _variants = () {
    final all = highSocV2AllParams(_st.rule)..shuffle(widget.random);
    return all.take(math.min(kHighSocV2VariantsPerStep, all.length)).toList();
  }();
  bool _practice = false;
  int _d = 0; // 자료 소통 화면
  int _v = 0; // 변형 문제
  bool _solved = false;
  final Set<int> _wrong = {};
  int _firstTry = 0;

  void _onAction(ActionS a) {
    if (!_practice) {
      if (!_isNext(a)) return;
      setState(() {
        if (_d + 1 >= _st.dialogue.length) {
          _practice = true;
        } else {
          _d++;
        }
      });
      return;
    }
    if (!_solved) return;
    if (_isReplay(a)) {
      // 자료 소통 첫 화면부터 다시 듣고, 같은 변형 문제로 돌아온다(채점 결과는 그대로).
      setState(() {
        _practice = false;
        _d = 0;
      });
      return;
    }
    if (!_isNext(a)) return;
    if (_v + 1 >= _variants.length) {
      widget.onFinish(_firstTry, _variants.length);
    } else {
      setState(() {
        _v++;
        _solved = false;
        _wrong.clear();
      });
    }
  }

  void _onOption(int i) {
    if (_solved) return;
    final ans = highSocV2PracticeAnswer(_st.rule, _variants[_v]);
    widget.onAnswer?.call(i == ans);
    setState(() {
      if (i == ans) {
        if (_wrong.isEmpty) _firstTry++;
        _solved = true;
      } else {
        _wrong.add(i);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    if (!_practice) {
      screen = StepPracticeNodeScreen(unit: widget.unit, stepIndex: widget.stepIndex, phase: StepPhase.dialogue, dialogueIndex: _d);
    } else {
      screen = StepPracticeNodeScreen(
        unit: widget.unit,
        stepIndex: widget.stepIndex,
        phase: _solved ? StepPhase.solution : StepPhase.question,
        params: _variants[_v],
        variantNo: _v + 1,
        variantTotal: _variants.length,
      );
    }
    return SocFlowScope(
      onBack: () {
        if (!_practice && _d > 0) {
          setState(() => _d--);
        } else {
          _popNode(context);
        }
      },
      onAction: _onAction,
      onOption: _practice && !_solved ? _onOption : null,
      wrong: Set.of(_wrong),
      child: KeyedSubtree(key: ValueKey('hsv2Step${widget.stepIndex}_${_practice ? 'q$_v${_solved ? 's' : ''}' : 'd$_d'}'), child: screen),
    );
  }
}

// ───────────────────────── 인터랙션 게임 ─────────────────────────
class _GamePlayer extends StatelessWidget {
  const _GamePlayer({required this.unit, required this.onFinish});
  final UnitSpec unit;
  final void Function(int correct, int total) onFinish;
  @override
  Widget build(BuildContext context) => SocFlowScope(
        onBack: () => _popNode(context),
        onGameDone: onFinish,
        child: GameNodeScreen(unit: unit),
      );
}

// ───────────────────────── 실전(학력평가형) ─────────────────────────
class _MockPlayer extends StatefulWidget {
  const _MockPlayer({required this.unit, required this.onFinish, this.onAnswer});
  final ValueChanged<bool>? onAnswer;
  final UnitSpec unit;
  final void Function(int correct, int total) onFinish;
  @override
  State<_MockPlayer> createState() => _MockPlayerState();
}

class _MockPlayerState extends State<_MockPlayer> {
  int _k = 0;
  bool _solved = false;
  final Set<int> _wrong = {};
  int _firstTry = 0;

  void _onOption(int i) {
    if (_solved) return;
    final (_, ans) = mockOptions(widget.unit.mock[_k]);
    widget.onAnswer?.call(i == ans);
    setState(() {
      if (i == ans) {
        if (_wrong.isEmpty) _firstTry++;
        _solved = true;
      } else {
        _wrong.add(i);
      }
    });
  }

  void _onAction(ActionS a) {
    if (!_solved) return;
    if (_isReplay(a)) {
      // 해설을 한 번 더: 같은 문항 문제 화면으로 돌아가 다시 풀어 본다(점수는 그대로).
      setState(() {
        _solved = false;
        _wrong.clear();
      });
      return;
    }
    if (!_isNext(a)) return;
    if (_k + 1 >= widget.unit.mock.length) {
      widget.onFinish(_firstTry, widget.unit.mock.length);
    } else {
      setState(() {
        _k++;
        _solved = false;
        _wrong.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) => SocFlowScope(
        onBack: () => _popNode(context),
        onAction: _onAction,
        onOption: _solved ? null : _onOption,
        wrong: Set.of(_wrong),
        child: KeyedSubtree(
          key: ValueKey('hsv2Mock$_k${_solved ? 's' : 'q'}'),
          child: MockExamNodeScreen(unit: widget.unit, index: _k, solution: _solved),
        ),
      );
}
