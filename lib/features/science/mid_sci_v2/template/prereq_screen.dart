/// 단원 들어가기 전 연관 개념 O/X 확인 화면([MathPrereq]).
///
/// 호롱 소개 → O/X 문장(진행 점) → 문장마다 한 줄 반응 → 60 % 이상이면 「준비 완료!」 → 단원 시작.
/// 덜 맞히면 틀린 개념만 묶어 다시 설명하고, 앞 단원 개념 흐름 전체 보기 단추와 「그냥 시작」을 함께 둔다(권하기만, 막지 않음).
/// 결과는 단원마다 저장해 처음 들어갈 때만 묻고, 그 뒤에는 단원 지도 띠의 「연관 개념 확인」 칩으로 다시 연다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart'
    show kElemTwoTapArmedFill;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flow.dart' show SciFrame;
import 'math_nodes.dart';
import 'screens.dart' show ConceptStudyScreen;
import 'shell.dart';
import 'spec.dart';

/// 단원마다 O/X 확인 결과 저장(「pass:3/4」 · 「review:1/4」 · 「skip」). 값이 있으면 다시 묻지 않는다.
class MidSciPrereqStore {
  static String key(UnitSpec u) => 'mid_sci_v2_prereq:${u.badge}:${u.title}';

  static Future<String?> load(UnitSpec u) async {
    try {
      return (await SharedPreferences.getInstance()).getString(key(u));
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(UnitSpec u, String v) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key(u), v);
    } catch (_) {}
  }
}

bool _batchim(String s) {
  if (s.isEmpty) return false;
  final c = s.runes.last;
  if (c < 0xAC00 || c > 0xD7A3) return false;
  return (c - 0xAC00) % 28 != 0;
}

/// 기본 소개: 「이번 단원은 중1 「열」의 복사와 대류, 중1 「물질의 상태 변화」의 액화를 이어서 배워요. 먼저 O/X로 가볍게 확인해 볼까요?」
String midSciPrereqIntro(MathPrereq p) {
  if (p.intro != null) return p.intro!;
  final groups = <String, List<String>>{};
  for (final c in p.concepts) {
    groups.putIfAbsent(c.unitLabel, () => []).add(c.name);
  }
  String joinWa(List<String> xs) {
    final b = StringBuffer(xs.first);
    for (var i = 1; i < xs.length; i++) {
      b.write(i == xs.length - 1 ? (_batchim(xs[i - 1]) ? '과 ' : '와 ') : ', ');
      b.write(xs[i]);
    }
    return b.toString();
  }

  final parts = [
    for (final e in groups.entries) '${e.key}의 ${joinWa(e.value)}',
  ];
  final lastName = p.concepts.isEmpty ? '' : groups.values.last.last;
  return '이번 단원은 ${parts.join(', ')}${_batchim(lastName) ? '을' : '를'} 이어서 배워요. 먼저 O/X로 가볍게 확인해 볼까요?';
}

enum _K { horong, pick }

class _M {
  const _M(this.k, this.text, {this.ok = false});
  final _K k;
  final String text;
  final bool ok;
}

class MidSciPrereqScreen extends StatefulWidget {
  const MidSciPrereqScreen({
    super.key,
    required this.unit,
    required this.prereq,
    required this.onStart,
    this.reopen = false,
  });

  final UnitSpec unit;
  final MathPrereq prereq;

  /// 「단원 시작」 · 「그냥 시작」 · 「건너뛰기」(다시 연 때는 「단원 지도로」).
  final VoidCallback onStart;

  /// 단원 지도 칩으로 다시 연 경우.
  final bool reopen;

  @override
  State<MidSciPrereqScreen> createState() => _MidSciPrereqScreenState();
}

class _MidSciPrereqScreenState extends State<MidSciPrereqScreen> {
  final _msgs = <_M>[];
  final _right = <bool>[];
  var _done = false;
  var _wentLink = false;

  MathPrereq get _p => widget.prereq;
  int get _i => _right.length;
  int get _score => _right.where((e) => e).length;

  List<MathPrereqConcept> get _missed {
    final out = <MathPrereqConcept>[];
    for (var i = 0; i < _right.length; i++) {
      if (_right[i]) continue;
      final c = _p.concept(_p.items[i].conceptId);
      if (c != null && !out.contains(c)) out.add(c);
    }
    return out;
  }

  @override
  void initState() {
    super.initState();
    _msgs.add(_M(_K.horong, midSciPrereqIntro(_p)));
    if (_p.items.isNotEmpty) _msgs.add(_M(_K.horong, _q(0)));
  }

  String _q(int i) =>
      '${_p.items.length > 1 ? '${i + 1}번. ' : ''}${_p.items[i].statement}';

  void _answer(bool o) {
    if (_done || _i >= _p.items.length) return;
    final it = _p.items[_i];
    final ok = o == it.isTrue;
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    setState(() {
      _msgs.add(_M(_K.pick, o ? 'O' : 'X', ok: ok));
      _msgs.add(
        _M(
          _K.horong,
          '${ok ? '맞아요! ' : '아쉬워요. 답은 ${it.isTrue ? 'O' : 'X'}예요. '}${it.explain}',
        ),
      );
      _right.add(ok);
      if (_i < _p.items.length) {
        _msgs.add(_M(_K.horong, _q(_i)));
      } else {
        _finish();
      }
    });
  }

  void _finish() {
    _done = true;
    final n = _p.items.length, r = _score;
    if (_p.passed(r)) {
      _msgs.add(
        _M(_K.horong, '준비 완료! $n개 가운데 $r개 맞혔어요. 앞에서 배운 개념이 잘 남아 있어요. 바로 시작해요.'),
      );
      MidSciPrereqStore.save(widget.unit, 'pass:$r/$n');
    } else {
      _msgs.add(
        _M(
          _K.horong,
          '$n개 가운데 $r개 맞혔어요. 틀린 개념만 짧게 다시 볼게요. 알고 들어가면 이번 단원이 훨씬 쉬워요.',
        ),
      );
      for (final c in _missed) {
        for (final l in c.review) {
          _msgs.add(_M(_K.horong, l));
        }
      }
      MidSciPrereqStore.save(widget.unit, 'review:$r/$n');
    }
  }

  void _skip() {
    MidSciPrereqStore.save(widget.unit, 'skip');
    widget.onStart();
  }

  Widget _firstConcept(UnitSpec t) {
    final ms = t.mathStyle;
    if (ms != null) {
      final n = ms.nodes.firstWhere(
        (n) => n.kind == MathNodeKind.concept,
        orElse: () => ms.nodes.first,
      );
      return mathNodeScreen(t, n);
    }
    return ConceptStudyScreen(unit: t);
  }

  void _openLink(MathPrereqConcept c) {
    final target = c.linkUnit!();
    final settings =
        context.findAncestorWidgetOfExactType<SettingsScope>()?.notifier ??
        StudySettings();
    setState(() => _wentLink = true);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (rc) => SciFrame(
          settings: settings,
          child: UnitFlowScope(
            flow: UnitFlow(
              onBack: () => Navigator.of(rc).maybePop(),
              onComplete: () => Navigator.of(rc).maybePop(),
            ),
            child: _firstConcept(target),
          ),
        ),
      ),
    );
  }

  Widget _pickChip(_M m) {
    final col = m.ok ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B);
    return Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        label: '고른 답 ${m.text}, ${m.ok ? '맞음' : '틀림'}',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: m.ok ? EyChrome.choiceCorrect : const Color(0xFFFBE9E7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: col, width: 1.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                m.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 18,
                color: col,
              ),
              const SizedBox(width: 6),
              Text(
                m.text,
                style: TextStyle(
                  color: col,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chat() => LayoutBuilder(
    builder: (context, c) {
      return ListView(
        reverse: true,
        padding: EdgeInsets.zero,
        children: [
          for (var i = _msgs.length - 1; i >= 0; i--)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _msgs[i].k == _K.pick
                  ? KeyedSubtree(
                      key: ValueKey('prereq-msg-$i'),
                      child: _pickChip(_msgs[i]),
                    )
                  : ElemChatMessage(
                      key: ValueKey('prereq-msg-$i'),
                      child: ElemBubble(
                        student: false,
                        text: _msgs[i].text,
                        maxWidth: c.maxWidth,
                      ),
                    ),
            ),
        ],
      );
    },
  );

  Widget _dots() {
    final n = _p.items.length;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < n; i++)
          Container(
            key: ValueKey('prereq-dot-$i'),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _i
                  ? (_right[i]
                        ? const Color(0xFF2E7D4F)
                        : const Color(0xFFC0392B))
                  : (i == _i && !_done ? EyChrome.seal : Colors.white),
              border: Border.all(
                color: i == _i && !_done ? EyChrome.seal : EyChrome.line,
                width: 1.6,
              ),
            ),
          ),
      ],
    );
  }

  Widget _left() => EyPaperCard(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
    child: LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(children: [ElemPaneLabel('연관 개념 확인')]),
              const SizedBox(height: 8),
              _dots(),
              const SizedBox(height: 4),
              Text(
                _done
                    ? '$_score / ${_p.items.length} 맞힘'
                    : '${_i + 1} / ${_p.items.length}',
                style: const TextStyle(
                  color: EyChrome.inkSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final cc in _p.concepts) _conceptRow(cc),
            ],
          ),
        );
      },
    ),
  );

  Widget _conceptRow(MathPrereqConcept cc) {
    final idx = [
      for (var i = 0; i < _right.length; i++)
        if (_p.items[i].conceptId == cc.id) i,
    ];
    final state = idx.isEmpty ? null : idx.every((i) => _right[i]);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: state == null
            ? Colors.white
            : (state ? EyChrome.choiceCorrect : const Color(0xFFFBE9E7)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line),
      ),
      child: Row(
        children: [
          Icon(
            state == null
                ? Icons.circle_outlined
                : (state ? Icons.check_circle_rounded : Icons.replay_rounded),
            size: 18,
            color: state == null
                ? EyChrome.inkSoft
                : (state ? const Color(0xFF2E7D4F) : const Color(0xFFC0392B)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${cc.unitLabel} · ${cc.name}',
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    final startLabel = widget.reopen
        ? '단원 지도로'
        : (_done && !_p.passed(_score) && !_wentLink ? '그냥 시작' : '단원 시작');
    if (!_done) {
      return Row(
        children: [
          TextButton(
            key: const ValueKey('prereq-skip'),
            onPressed: widget.reopen ? widget.onStart : _skip,
            child: const FittedBox(fit: BoxFit.scaleDown, child: Text('건너뛰기')),
          ),
          const Spacer(),
          MidSciOxButton(
            key: const ValueKey('prereq-o'),
            o: true,
            onTap: () => _answer(true),
          ),
          const SizedBox(width: 14),
          MidSciOxButton(
            key: const ValueKey('prereq-x'),
            o: false,
            onTap: () => _answer(false),
          ),
        ],
      );
    }
    final links = [
      for (final c in _missed)
        if (c.linkUnit != null && c.linkLabel != null) c,
    ];
    final seen = <String>{};
    final uniq = [
      for (final c in links)
        if (seen.add(c.linkLabel!)) c,
    ];
    final passed = _p.passed(_score);
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (!passed)
          for (var i = 0; i < uniq.length; i++)
            FilledButton(
              key: ValueKey('prereq-link-$i'),
              style: elemFilled(),
              onPressed: () => _openLink(uniq[i]),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(uniq[i].linkLabel!),
              ),
            ),
        if (passed || uniq.isEmpty || _wentLink)
          FilledButton(
            key: const ValueKey('prereq-start'),
            style: elemFilled(),
            onPressed: widget.onStart,
            child: Text(startLabel),
          )
        else
          OutlinedButton(
            key: const ValueKey('prereq-start'),
            style: elemOutlined(),
            onPressed: widget.onStart,
            child: Text(startLabel),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElemTextScaleDefault(
      right: kMidSciRightScale,
      child: ElemHollongFaceScope(
        asset: kMidSciHorongFace,
        child: ElemPageScaffold(
          key: const ValueKey('msciPrereq'),
          title: '${widget.unit.title} · 연관 개념 확인',
          right: '호롱이와 O/X',
          showRightScale: false,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 8, child: ElemTextScalePane.left(child: _left())),
              const SizedBox(width: 10),
              Expanded(
                flex: 13,
                child: ElemTextScalePane.right(
                  child: EyPaperCard(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _chat()),
                        const SizedBox(height: 6),
                        _actions(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 크게 누르는 O / X 단추(누르면 살짝 작아졌다 돌아온다. 애니메이션 줄이기면 바로).
class MidSciOxButton extends StatefulWidget {
  const MidSciOxButton({
    super.key,
    required this.o,
    required this.onTap,
    this.armed = false,
  });
  final bool o;

  /// 두 번 터치 방식에서 첫 터치로 강조된 상태(굵은 테두리 · 커짐 · 바탕색).
  final bool armed;
  final VoidCallback onTap;

  @override
  State<MidSciOxButton> createState() => MidSciOxButtonState();
}

class MidSciOxButtonState extends State<MidSciOxButton> {
  var _down = false;

  @override
  Widget build(BuildContext context) {
    final col = widget.o ? const Color(0xFF2F6FDE) : const Color(0xFFD9262B);
    final off = ElemPageMotion.off(context);
    return Semantics(
      button: true,
      label: widget.o ? 'O, 맞아요' : 'X, 아니에요',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .86 : (widget.armed ? 1.12 : 1),
          duration: off ? Duration.zero : const Duration(milliseconds: 110),
          child: Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.armed ? kElemTwoTapArmedFill : Colors.white,
              border: Border.all(color: col, width: widget.armed ? 5 : 3),
              boxShadow: _down || off
                  ? null
                  : [
                      BoxShadow(
                        color: col.withValues(alpha: .25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.o ? 'O' : 'X',
                style: TextStyle(
                  color: col,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
