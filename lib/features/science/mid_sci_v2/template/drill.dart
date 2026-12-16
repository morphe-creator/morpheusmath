/// 차시 문제 노드 화면: 자료 읽기(호롱이) → 유형별 O/X(왼쪽 자료 · 오른쪽 문장, 답하면 늘 풀이)
/// → 호롱이 예제 → 실전(개념 틀 문제 · 어려운 문제는 두 번 풀이).
///
/// 유형마다 연속 정답을 세어 [MathDrillSpec.streakGoal] 번이면 「다음 유형으로 / 더 연습할게요」를 묻는다.
/// 연속 정답이 아니어도 「다음 유형으로」 단추로 언제든 넘어갈 수 있다.
library;

import 'dart:async';
import 'dart:math';
import 'package:morpheusmath/core/services/study_wrong_note.dart';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

import 'exam_page.dart' show registerSciExamPage;
import 'prereq_screen.dart' show MidSciOxButton;
import 'shell.dart';
import 'spec.dart';

sealed class _Seg {
  const _Seg();
}

class _ReadSeg extends _Seg {
  const _ReadSeg(this.d, this.di);
  final DrillData d;
  final int di;
}

class _OxSeg extends _Seg {
  const _OxSeg(this.d, this.di, this.t, this.ti);
  final DrillData d;
  final int di;
  final DrillOxType t;
  final int ti;
}

class _WarmSeg extends _Seg {
  const _WarmSeg();
}

class _PartSeg extends _Seg {
  const _PartSeg(this.p, this.pi, this.pn);
  final DrillPart p;
  final int pi;
  final int pn;
}

class MidSciDrillScreen extends StatefulWidget {
  const MidSciDrillScreen({super.key, required this.unit, required this.node, this.random, this.initialSeg = 0, this.spec});
  final UnitSpec unit;
  final MathNode node;

  /// 테스트 · 미리보기용 난수(없으면 매번 다르다).
  final Random? random;

  /// 처음 열 구간(테스트 · 미리보기용).
  final int initialSeg;

  /// 없으면 [MathNode.drill].
  final MathDrillSpec? spec;

  @override
  State<MidSciDrillScreen> createState() => MidSciDrillScreenState();
}

class MidSciDrillScreenState extends State<MidSciDrillScreen> {
  @override
  void initState() {
    super.initState();
    registerSciExamPage(); // 실전 ㄱㄴㄷ 페이지(t3246u)
  }

  late final MathDrillSpec _spec = widget.spec ?? widget.node.drill!();
  late final Random _r = widget.random ?? Random();
  late final List<DrillPart> _parts = _spec.practice(_r);
  late final List<_Seg> _segs = [
    for (var di = 0; di < _spec.data.length; di++) ...[
      _ReadSeg(_spec.data[di], di),
      for (var ti = 0; ti < _spec.data[di].types.length; ti++) _OxSeg(_spec.data[di], di, _spec.data[di].types[ti], ti),
    ],
    const _WarmSeg(),
    for (var i = 0; i < _parts.length; i++) _PartSeg(_parts[i], i, _parts.length),
  ];
  late int _i = widget.initialSeg.clamp(0, _segs.length - 1);

  /// 구간 수(테스트용).
  int get segCount => _segs.length;
  int get segIndex => _i;

  void _next() {
    if (_i >= _segs.length - 1) {
      UnitFlowScope.maybeOf(context)?.onComplete();
      return;
    }
    setState(() => _i++);
  }

  String get _title => '${widget.unit.title} · ${widget.node.session} ${widget.node.label}';

  String _nextLabel() {
    if (_i >= _segs.length - 1) return '단원 지도로';
    return switch (_segs[_i + 1]) {
      _ReadSeg() => '다음 자료로',
      _OxSeg() => 'O/X 연습으로',
      _WarmSeg() => '실전으로',
      _PartSeg() => '다음 실전으로',
    };
  }

  @override
  Widget build(BuildContext context) {
    final seg = _segs[_i];
    final wide = widget.unit.mathStyle?.wideChoices ?? false;
    final nData = _spec.data.length;
    return switch (seg) {
      _ReadSeg(:final d, :final di) => ElemStepConceptView(
          key: ValueKey('drill-read-${d.id}'),
          title: '$_title · 자료 ${di + 1} ${d.title}',
          plan: d.read(),
          finishLabel: _nextLabel(),
          onFinish: _next,
          showRightScale: false,
          koreanSteps: true,
          wideChoices: wide,
          figureCanAdvance: true,
          numberedChoices: true,
          stepPicker: true,
        ),
      _OxSeg(:final d, :final di, :final t, :final ti) => MidSciDrillOxView(
          key: ValueKey('drill-ox-${t.id}'),
          title: '$_title · 자료 ${di + 1} O/X',
          dataTitle: d.title,
          wrongNoteSubject: 'mid_sci_v2_g${SciGrade.ofBook(widget.unit.book).index + 1}',
          type: t,
          typeNo: ti + 1,
          typeCount: d.types.length,
          goal: _spec.streakGoal,
          random: _r,
          nextLabel: ti == d.types.length - 1 ? (di == nData - 1 ? '실전으로' : '다음 자료로') : '다음 유형으로',
          onNext: _next,
        ),
      _WarmSeg() => ElemStepConceptView(
          key: const ValueKey('drill-warmup'),
          title: '$_title · 실전 1 · 호롱이 예제',
          plan: _spec.warmup(),
          finishLabel: _nextLabel(),
          onFinish: _next,
          showRightScale: false,
          koreanSteps: true,
          wideChoices: wide,
          twoTapConfirm: true,
          numberedChoices: true,
          stepPicker: true,
        ),
      _PartSeg(:final p, :final pi) => switch (p) {
          DrillPlanPart(:final plan) => ElemStepConceptView(
              key: ValueKey('drill-part-$pi'),
              title: '$_title · 실전 ${pi + 1} ${p.title}',
              plan: plan,
              finishLabel: _nextLabel(),
              onFinish: _next,
              showRightScale: false,
              koreanSteps: true,
              wideChoices: wide,
              twoTapConfirm: true,
              numberedChoices: true,
              stepPicker: true,
            ),
          DrillTwoPassPart(:final problem, :final guide) => ElemPageScaffold(
              key: ValueKey('drill-part-$pi'),
              title: '$_title · 실전 ${pi + 1} ${p.title}',
              right: '호롱이와 두 번',
              showRightScale: false,
              body: ElemTwoPassView(
                problem: problem,
                guide: guide,
                onDone: _next,
                explainFirst: guide.steps.every((s) => (s.explain ?? '').trim().isNotEmpty),
                studentBubble: false,
                twoTapConfirm: true,
                numberedChoices: true,
              ),
            ),
        },
    };
  }
}

/// 유형 하나의 O/X 연습: 왼쪽 자료, 오른쪽 문장 · O/X · 풀이 · 연속 정답.
class MidSciDrillOxView extends StatefulWidget {
  const MidSciDrillOxView({
    super.key,
    required this.title,
    required this.dataTitle,
    required this.type,
    required this.typeNo,
    required this.typeCount,
    required this.goal,
    required this.random,
    required this.onNext,
    this.wrongNoteSubject,
    this.nextLabel = '다음 유형으로',
    this.twoTapConfirm = true,
  });

  final String title;
  final String dataTitle;
  final String? wrongNoteSubject;
  final DrillOxType type;
  final int typeNo;
  final int typeCount;
  final int goal;
  final Random random;
  final VoidCallback onNext;
  final String nextLabel;

  /// O/X 를 두 번 터치해 확정한다(기본 켬 · 첫 터치는 강조, 같은 쪽을 다시 터치하면 채점).
  final bool twoTapConfirm;

  @override
  State<MidSciDrillOxView> createState() => _MidSciDrillOxViewState();
}

class _MidSciDrillOxViewState extends State<MidSciDrillOxView> with ElemTwoTapState<MidSciDrillOxView> {
  late DrillOx _item;
  bool? _picked;
  var _streak = 0;
  var _solved = 0;
  var _nRight = 0;
  final _recent = <String>[];
  final _wrongFigure = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.twoTapConfirm) initTwoTap();
    _item = _fresh();
  }

  DrillOx _fresh() {
    DrillOx it = widget.type.next(widget.random);
    for (var k = 0; k < 12 && _recent.contains(it.text); k++) {
      it = widget.type.next(widget.random);
    }
    _recent.add(it.text);
    if (_recent.length > 4) _recent.removeAt(0);
    return it;
  }

  bool get _answered => _picked != null;
  bool get _ok => _picked == _item.isTrue;

  /// O/X 터치: 두 번 터치 방식이면 첫 터치는 강조(+ 안내), 같은 쪽을 다시 터치하면 확정한다(t3258u).
  void _tapOx(bool o) {
    if (_answered) return;
    if (widget.twoTapConfirm && !twoTap(o, _item)) return;
    _answer(o);
  }

  Future<void> _answer(bool o) async {
    if (_answered) return;
    final ok = o == _item.isTrue;
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      twoTapClear();
      _picked = o;
      _solved++;
      if (ok) {
        _nRight++;
        _streak++;
      } else {
        _streak = 0;
      }
    });
    if (!ok && widget.wrongNoteSubject != null) {
      unawaited(_saveWrong(widget.wrongNoteSubject!, _item));
    }
    if (ok && _streak >= widget.goal) await _ask();
  }

  Future<void> _saveWrong(String subject, DrillOx item) async {
    final title = widget.title;
    final id = '$title|${widget.type.id}|${item.text}';
    try {
      final material = await studyWrongMaterial(_wrongFigure);
      final store = await StudyWrongNoteStore.open();
      await store.wrong(subject, {
        'id': id, 'unit': title, 'prompt': item.text,
        'options': ['O', 'X'], 'answer': item.isTrue ? 0 : 1,
        'explanation': item.explain, 'needsMaterial': true, 'material': material,
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  Future<void> _ask() async {
    final go = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dc) => AlertDialog(
        key: const ValueKey('drill-pop'),
        title: Text('${widget.goal}번 연속 정답!', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('「${widget.type.label}」 유형은 잘 익혔어요. 넘어갈까요, 조금 더 연습할까요?',
            style: const TextStyle(fontSize: 17, height: 1.4)),
        actions: [
          OutlinedButton(
            key: const ValueKey('drill-pop-more'),
            style: elemOutlined(),
            onPressed: () => Navigator.of(dc).pop(false),
            child: const Text('더 연습할게요'),
          ),
          FilledButton(
            key: const ValueKey('drill-pop-next'),
            style: elemFilled(),
            onPressed: () => Navigator.of(dc).pop(true),
            child: Text(widget.nextLabel),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (go == true) {
      widget.onNext();
    } else {
      setState(() => _streak = 0);
    }
  }

  void _more() => setState(() {
        _item = _fresh();
        _picked = null;
        twoTapClear();
      });

  Widget _figure(ElemFigure f) => f is ElemExternalFigure ? Builder(builder: (c) => ElemExternalFigures.build(c, f)) : const SizedBox.shrink();

  Widget _left() => EyPaperCard(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Flexible(child: ElemPaneLabel('자료 · ${widget.dataTitle}'))]),
          const SizedBox(height: 4),
          Expanded(child: KeyedSubtree(key: ValueKey('drill-fig-${(_item.figure ?? widget.type.figure).hashCode}'), child: RepaintBoundary(key: _wrongFigure, child: _figure(_item.figure ?? widget.type.figure)))), 
        ]),
      );

  Widget _dots() => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < widget.goal; i++)
          Container(
            key: ValueKey('drill-dot-$i'),
            margin: const EdgeInsets.only(left: 4),
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _streak ? const Color(0xFF2E7D4F) : Colors.white,
              border: Border.all(color: i < _streak ? const Color(0xFF2E7D4F) : EyChrome.line, width: 1.6),
            ),
          ),
      ]);

  Widget _result() {
    final col = _ok ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B);
    return ElemTwoTapPop(active: widget.twoTapConfirm, child: Container(
      key: const ValueKey('drill-result'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _ok ? EyChrome.choiceCorrect : const Color(0xFFFBE9E7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: col, width: 1.6),
      ),
      child: Row(children: [
        Icon(_ok ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 18, color: col),
        const SizedBox(width: 6),
        Expanded(
          child: Text(_ok ? '맞아요! 답은 ${_item.isTrue ? 'O' : 'X'}' : '아쉬워요. 답은 ${_item.isTrue ? 'O' : 'X'}예요',
              style: TextStyle(color: col, fontSize: 16, fontWeight: FontWeight.w900)),
        ),
      ]),
    ));
  }

  Widget _right() => EyPaperCard(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: ElemPaneLabel('유형 ${widget.typeNo} (${widget.typeCount}개 중) · ${widget.type.label}')),
            _dots(),
          ]),
          Text('연속 정답 $_streak/${widget.goal} · $_solved문제 중 $_nRight개 맞힘',
              key: const ValueKey('drill-count'), style: const TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                key: const ValueKey('drill-scroll'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    key: const ValueKey('drill-statement'),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: EyChrome.line)),
                    child: Text(drillJosa(_item.text), style: const TextStyle(color: EyChrome.ink, fontSize: 18, height: 1.4, fontWeight: FontWeight.w800)),
                  ),
                  if (_answered) ...[
                    const SizedBox(height: 6),
                    _result(),
                    const SizedBox(height: 6),
                    Container(
                      key: const ValueKey('drill-explain'),
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6D8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE9D9A6)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('호롱이 풀이', style: TextStyle(color: Color(0xFF8A6A12), fontSize: 13, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text(drillJosa(_item.explain), style: const TextStyle(color: EyChrome.ink, fontSize: 16, height: 1.4, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ],
                ]),
              ),
            ),
          ),
          if (!_answered && tapHintOn && tapArmed != null) const Align(alignment: Alignment.centerRight, child: ElemTwoTapHint()),
          const SizedBox(height: 4),
          Row(children: [
            Flexible(
              child: TextButton(
                key: const ValueKey('drill-next-type'),
                onPressed: widget.onNext,
                child: FittedBox(fit: BoxFit.scaleDown, child: Text('${widget.nextLabel} →')),
              ),
            ),
            const Spacer(),
            if (!_answered) ...[
              MidSciOxButton(key: const ValueKey('drill-o'), o: true, armed: tapArmed == true, onTap: () => _tapOx(true)),
              const SizedBox(width: 12),
              MidSciOxButton(key: const ValueKey('drill-x'), o: false, armed: tapArmed == false, onTap: () => _tapOx(false)),
            ] else
              FilledButton(key: const ValueKey('drill-more'), style: elemFilled(), onPressed: _more, child: const Text('다음 문장')),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context) => ElemPageScaffold(
        title: widget.title,
        right: 'O/X 연습',
        showRightScale: false,
        body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 11, child: ElemTextScalePane.left(child: _left())),
          const SizedBox(width: 8),
          Expanded(flex: 9, child: ElemTextScalePane.right(child: _right())),
        ]),
      );
}
