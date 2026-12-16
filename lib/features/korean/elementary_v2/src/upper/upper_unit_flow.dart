/// 초3~6 국어 한 단원: 개념 대화(뜻 → 왜 → 기억) → 여러 모양 문제 → 정리.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'upper_models.dart';

const Color kBoard = Color(0xFF2F5D50);
const Color kBoardInk = Color(0xFFF3F7EE);
const Color kBoardChalk = Color(0xFFFFE08A);
const Color kStudent = Color(0xFFE3F1FF);
const Color kStudentLine = Color(0xFF9CC8F0);
const Color kWrong = Color(0xFFD9534F);

/// 문제를 위아래로 쌓을 때(O·X·고르기·문장 찾기) 가운데 둘 최대 너비.
const double kStackMaxWidth = 880;

enum _Step { concept, problem, summary }

enum _Status { idle, retry, correct, revealed }

class UpperUnitFlow extends StatefulWidget {
  const UpperUnitFlow({super.key, required this.unit, this.onClose, this.onCompleted, this.onRewardTap, this.reviewOnly = false, this.onAnswer});
  final UpperKoUnit unit;
  final VoidCallback? onClose;
  final ValueChanged<bool>? onAnswer;
  final ValueChanged<UpperResult>? onCompleted;
  final ValueChanged<RewardItem>? onRewardTap;

  /// 이미 마친 단원 복습 — 보상 없이 기록만.
  final bool reviewOnly;

  @override
  State<UpperUnitFlow> createState() => _UpperUnitFlowState();
}

class _UpperUnitFlowState extends State<UpperUnitFlow> {
  _Step _step = _Step.concept;
  int _card = 0;
  int _shown = 1;
  int _prob = 0;
  int _attempts = 0;
  int? _picked;
  final List<int> _order = [];
  _Status _status = _Status.idle;
  int _firstTry = 0;
  bool _reported = false;

  /// 판정할 때마다 1씩 — 정답 톡·오답 흔들기를 다시 일으키는 신호.
  int _fxTick = 0;
  final _talk = ScrollController();

  UpperKoUnit get u => widget.unit;
  UpperProblem get p => u.problems[_prob];

  @override
  void dispose() {
    _talk.dispose();
    super.dispose();
  }

  void _nextConcept() {
    setState(() {
      final card = u.cards[_card];
      if (_shown < card.lines.length) {
        _shown++;
      } else if (_card < u.cards.length - 1) {
        _card++;
        _shown = 1;
      } else {
        _step = _Step.problem;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_talk.hasClients) _talk.animateTo(_talk.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    });
  }

  void _judge(bool ok) {
    widget.onAnswer?.call(ok);
    _attempts++;
    _fxTick++;
    if (ok) {
      if (_attempts == 1) _firstTry++;
      _status = _Status.correct;
    } else {
      _status = _attempts >= 2 ? _Status.revealed : _Status.retry;
    }
  }

  void _choose(int i) {
    if (_status != _Status.idle) return;
    setState(() {
      _picked = i;
      _judge(i == p.answer);
    });
  }

  void _pickOrder(int orig) {
    if (_status != _Status.idle || _order.contains(orig)) return;
    setState(() {
      _order.add(orig);
      if (_order.length == p.options.length) {
        _judge([for (var i = 0; i < _order.length; i++) _order[i] == i].every((x) => x));
      }
    });
  }

  void _retry() => setState(() {
    _status = _Status.idle;
    _picked = null;
    _order.clear();
  });

  void _nextProblem() {
    setState(() {
      if (_prob < u.problems.length - 1) {
        _prob++;
        _attempts = 0;
        _picked = null;
        _order.clear();
        _status = _Status.idle;
      } else {
        _step = _Step.summary;
      }
    });
    if (_step == _Step.summary && !_reported) {
      _reported = true;
      widget.onCompleted?.call(UpperResult(firstTry: _firstTry, total: u.problems.length));
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    return ColoredBox(
      key: ValueKey('upper-flow-${u.unitCode}'),
      color: kBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(b),
            Expanded(
              child: switch (_step) {
                _Step.concept => _concept(b),
                _Step.problem => _problem(b),
                _Step.summary => _summary(b),
              },
            ),
          ],
        ),
      ),
    );
  }

  // ───────── 머리 ─────────
  Widget _header(ElemKoBreak b) {
    final fs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 22.0 : 17.0);
    final pad = b.isPhoneLandscape ? 8.0 : (b.isTablet ? 20.0 : 12.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, b.isPhoneLandscape ? 4 : 10, pad, b.isPhoneLandscape ? 4 : 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: '단원 고르기로 돌아가기',
            child: PressScale(
              child: InkResponse(
                key: const ValueKey('upper-close'),
                onTap: widget.onClose,
                radius: 28,
                child: Container(
                  width: b.isPhoneLandscape ? 36 : 46,
                  height: b.isPhoneLandscape ? 36 : 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE0CBA8), width: 2),
                  ),
                  child: Icon(Icons.grid_view_rounded, color: kSubText, size: b.isPhoneLandscape ? 20 : 24),
                ),
              ),
            ),
          ),
          SizedBox(width: b.spaceSm),
          Expanded(
            child: Text(
              '${u.unitCode}  ${u.title}',
              key: const ValueKey('upper-title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kStyle(fs, weight: FontWeight.w800, height: 1.2),
            ),
          ),
          SizedBox(width: b.spaceSm),
          for (final (i, s) in [('개념', _Step.concept), ('문제', _Step.problem), ('정리', _Step.summary)].indexed) ...[if (i > 0) const SizedBox(width: 4), _chip(b, s.$1, s.$2)],
        ],
      ),
    );
  }

  Widget _chip(ElemKoBreak b, String label, _Step s) {
    final active = s == _step;
    final done = s.index < _step.index;
    final text = s == _Step.problem && _step == _Step.problem ? '$label ${_prob + 1}/${u.problems.length}' : label;
    return AnimatedContainer(
      duration: Duration(milliseconds: fxReduced(context) ? 0 : 220),
      curve: Curves.easeOut,
      key: ValueKey('upper-chip-${s.name}${active ? '-on' : ''}'),
      padding: EdgeInsets.symmetric(horizontal: b.isPhoneLandscape ? 8 : 12, vertical: b.isPhoneLandscape ? 3 : 5),
      decoration: BoxDecoration(
        color: active ? kGreen : (done ? kGreenSoft : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active || done ? kGreen : const Color(0xFFE8D6B5), width: 1.5),
      ),
      child: Text(text, style: kStyle(b.isPhoneLandscape ? 12 : (b.isTablet ? 16 : 13), color: active ? Colors.white : (done ? kGreen : kSubText), height: 1.2)),
    );
  }

  // 공통: 넓으면 두 칸, 좁으면 위아래.
  Widget _split(ElemKoBreak b, {required Widget left, required Widget right, int leftFlex = 11, int rightFlex = 9}) {
    return LayoutBuilder(
      builder: (context, c) {
        final pad = b.isPhoneLandscape ? 8.0 : (b.isTablet ? 20.0 : 12.0);
        final wide = c.maxWidth >= 640 && c.maxWidth > c.maxHeight * 1.05;
        if (wide) {
          return Padding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: leftFlex, child: left),
                SizedBox(width: b.isTablet ? 16 : 10),
                Expanded(flex: rightFlex, child: right),
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: left),
              SizedBox(height: b.spaceSm),
              Expanded(flex: 2, child: right),
            ],
          ),
        );
      },
    );
  }

  // ───────── 개념 ─────────
  Widget _concept(ElemKoBreak b) {
    final card = u.cards[_card];
    final lastLine = _shown >= card.lines.length;
    final lastCard = _card == u.cards.length - 1;
    final label = !lastLine ? '다음' : (lastCard ? '문제 풀러 가기' : '다음 이야기');
    final fs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 21.0 : 16.0);
    final talk = Container(
      key: const ValueKey('upper-concept'),
      padding: EdgeInsets.all(b.isPhoneLandscape ? 8 : (b.isTablet ? 16 : 10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8D6B5), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                key: ValueKey('upper-kind-${card.kind.name}'),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: b.isPhoneLandscape ? 2 : 4),
                decoration: BoxDecoration(color: _kindColor(card.kind), borderRadius: BorderRadius.circular(12)),
                child: Text(card.kind.prompt, style: kStyle(fs * 0.8, color: Colors.white, height: 1.2)),
              ),
              SizedBox(width: b.spaceSm),
              Expanded(
                child: Text(
                  card.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kStyle(fs, weight: FontWeight.w800, height: 1.2),
                ),
              ),
              for (var i = 0; i < u.cards.length; i++)
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: i <= _card ? kGreen : const Color(0xFFE8D6B5)),
                ),
            ],
          ),
          SizedBox(height: b.spaceSm),
          Expanded(
            child: ListView(
              controller: _talk,
              padding: EdgeInsets.zero,
              children: [
                for (var i = 0; i < _shown; i++) ...[
                  // 새로 나온 말풍선만 살짝 올라오며 나타난다.
                  RevealFx(
                    key: ValueKey('upper-reveal-$_card-$i'),
                    child: _bubble(b, card.lines[i], fs, key: ValueKey('upper-line-$_card-$i')),
                  ),
                  SizedBox(height: b.isPhoneLandscape ? 6 : 10),
                ],
              ],
            ),
          ),
          SizedBox(height: b.spaceSm),
          Align(
            alignment: Alignment.centerRight,
            child: BigButton(
              key: const ValueKey('upper-next'),
              onTap: _nextConcept,
              color: lastLine ? kGreen : kSun,
              borderColor: lastLine ? kGreen : const Color(0xFFE0A41F),
              minHeight: b.isPhoneLandscape ? 40 : (b.isTablet ? 58 : 48),
              padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 26 : 16, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: kStyle(fs, color: lastLine ? Colors.white : kText, height: 1.2)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: fs + 4, color: lastLine ? Colors.white : kText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return _split(
      b,
      left: talk,
      right: _board(b, card.title, card.board, card.kind.prompt, key: const ValueKey('upper-board')),
    );
  }

  Color _kindColor(ConceptKind k) => switch (k) {
    ConceptKind.meaning => const Color(0xFF3B82C4),
    ConceptKind.why => const Color(0xFFE07A2E),
    ConceptKind.remember => kGreen,
  };

  Widget _bubble(ElemKoBreak b, ConceptLine line, double fs, {Key? key}) {
    final avatar = b.isPhoneLandscape ? 28.0 : (b.isTablet ? 44.0 : 32.0);
    final text = Container(
      padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 16 : 10, vertical: b.isTablet ? 10 : 6),
      decoration: BoxDecoration(
        color: line.horong ? const Color(0xFFFFFBF2) : kStudent,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(line.horong ? 4 : 18),
          topRight: Radius.circular(line.horong ? 18 : 4),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
        border: Border.all(color: line.horong ? const Color(0xFFE0CBA8) : kStudentLine, width: 1.5),
      ),
      child: Text(line.text, style: kStyle(fs, weight: FontWeight.w600, height: 1.4)),
    );
    if (line.horong) {
      return Row(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HorongAvatar(size: avatar),
          SizedBox(width: b.spaceSm),
          Flexible(child: text),
          SizedBox(width: avatar * 0.6),
        ],
      );
    }
    return Row(
      key: key,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: avatar * 0.6),
        Flexible(child: text),
        SizedBox(width: b.spaceSm),
        Container(
          width: avatar,
          height: avatar,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: kStudentLine, shape: BoxShape.circle),
          child: Text('나', style: kStyle(avatar * 0.42, color: Colors.white, height: 1)),
        ),
      ],
    );
  }

  Widget _board(ElemKoBreak b, String title, List<String> lines, String tag, {Key? key}) {
    final fs = b.isPhoneLandscape ? 14.0 : (b.isTablet ? 20.0 : 15.0);
    return Container(
      key: key,
      padding: EdgeInsets.all(b.isPhoneLandscape ? 10 : (b.isTablet ? 20 : 12)),
      decoration: BoxDecoration(
        color: kBoard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B6A43), width: b.isTablet ? 8 : 5),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('개념 칠판 · $tag', style: kStyle(fs * 0.8, color: kBoardChalk, height: 1.2)),
            SizedBox(height: b.isPhoneLandscape ? 4 : 8),
            Text(
              title,
              style: kStyle(fs * 1.1, color: Colors.white, weight: FontWeight.w800, height: 1.3),
            ),
            SizedBox(height: b.isPhoneLandscape ? 6 : 12),
            for (final l in lines)
              Padding(
                padding: EdgeInsets.only(bottom: b.isPhoneLandscape ? 4 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: kStyle(fs, color: kBoardChalk)),
                    Expanded(
                      child: Text(
                        l,
                        style: kStyle(fs, color: kBoardInk, weight: FontWeight.w600, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ───────── 문제 ─────────
  Widget _problem(ElemKoBreak b) {
    final fs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 23.0 : 16.0);
    final question = Container(
      key: ValueKey('upper-problem-$_prob'),
      width: double.infinity,
      padding: EdgeInsets.all(b.isPhoneLandscape ? 10 : (b.isTablet ? 18 : 12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8D6B5), width: 2.5),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _tag(b, '문제 ${_prob + 1}', kSunSoft, const Color(0xFF8A5A00)),
                _tag(b, p.type.label, const Color(0xFFE6F0FA), const Color(0xFF2E6AA3)),
                if (p.advanced) _tag(b, '심화', const Color(0xFFF1E4FA), const Color(0xFF7B3FA6), key: const ValueKey('upper-advanced')),
              ],
            ),
            SizedBox(height: b.spaceSm),
            Text(
              p.stem,
              key: const ValueKey('upper-stem'),
              style: kStyle(fs * 1.05, weight: FontWeight.w800, height: 1.4),
            ),
            if (p.passage != null) ...[
              SizedBox(height: b.spaceSm),
              Container(
                key: const ValueKey('upper-passage'),
                width: double.infinity,
                padding: EdgeInsets.all(b.isTablet ? 14 : 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEBDCC0), width: 1.5),
                ),
                child: Text(p.passage!, style: kStyle(fs * 0.95, weight: FontWeight.w600, height: 1.55)),
              ),
            ],
          ],
        ),
      ),
    );
    // 보기는 오른쪽 칸의 맨 위부터 쌓는다(가운데로 내리지 않음). 다음 버튼만 아래에 고정.
    final answer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('upper-answers'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                switch (p.type) {
                  ProblemType.ox => _ox(b, fs),
                  ProblemType.order => _orderPad(b, fs),
                  _ => _options(b, fs),
                },
                if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), RevealFx(key: ValueKey('upper-fb-$_prob-$_fxTick-${_status.name}'), child: _feedback(b, fs))],
              ],
            ),
          ),
        ),
        if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), _action(b, fs)],
      ],
    );
    final pad = b.isPhoneLandscape ? 8.0 : (b.isTablet ? 20.0 : 12.0);
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 640 && c.maxWidth > c.maxHeight * 1.05;
        if (wide && p.type != ProblemType.order && _stackFits(b, fs, c, pad)) {
          // 넓은 화면의 O·X: 좌우로 나누지 않고 문제 → O·X → 피드백을 가운데에 위아래로.
          final w = math.min(c.maxWidth - pad * 2, kStackMaxWidth);
          return Padding(
            key: const ValueKey('upper-stacked'),
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, cc) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: cc.maxHeight),
                        child: Center(
                          child: SizedBox(
                            width: w,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                question,
                                SizedBox(height: b.spaceMd + 4),
                                if (p.type == ProblemType.ox) _ox(b, fs) else _options(b, fs),
                                if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), RevealFx(key: ValueKey('upper-fb-$_prob-$_fxTick-${_status.name}'), child: _feedback(b, fs))],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), _action(b, fs)],
              ],
            ),
          );
        }
        if (wide) {
          // 좌우 분할: 문제(왼쪽)와 보기(오른쪽)의 윗단을 같은 선에 맞춘다. 가운데로 내리지 않는다.
          return Padding(
            key: const ValueKey('upper-split'),
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, lc) => Align(
                      alignment: Alignment.topLeft,
                      // 짧은 문제는 글 높이만큼만, 긴 지문은 칸 높이에서 막히고 카드 안에서 스크롤.
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: lc.maxHeight),
                        child: question,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: b.isTablet ? 16 : 10),
                Expanded(child: answer),
              ],
            ),
          );
        }
        // 세로 화면: 문제 → 답 → 피드백을 한 줄기로 읽고, 다음 버튼만 아래에 고정.
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      question,
                      SizedBox(height: b.spaceMd + 4),
                      switch (p.type) {
                        ProblemType.ox => _ox(b, fs),
                        ProblemType.order => _orderPad(b, fs),
                        _ => _options(b, fs),
                      },
                      if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), RevealFx(key: ValueKey('upper-fb-$_prob-$_fxTick-${_status.name}'), child: _feedback(b, fs))],
                    ],
                  ),
                ),
              ),
              if (_status != _Status.idle) ...[SizedBox(height: b.spaceSm), _action(b, fs)],
            ],
          ),
        );
      },
    );
  }

  /// 정답 칸은 톡, 고른 오답 칸은 흔들기. 판정 전에는 그대로.
  Widget _judgeFx(int i, Widget child) {
    if (_status == _Status.idle) return child;
    final t = '$_prob-$_fxTick';
    if (i == p.answer && (_status == _Status.correct || _status == _Status.revealed)) return PulseFx(trigger: t, child: child);
    if (i == _picked && i != p.answer) return ShakeFx(trigger: t, child: child);
    return child;
  }

  Widget _slotsFx(Widget child) {
    final t = '$_prob-$_fxTick';
    return switch (_status) {
      _Status.correct => PulseFx(trigger: t, child: child),
      _Status.retry || _Status.revealed => ShakeFx(trigger: t, child: child),
      _Status.idle => child,
    };
  }

  /// 좌우로 나누면 O·X·짧은 선택지 단추가 옆으로 길게 늘고 빈자리가 크게 남는다.
  /// 문제·답 단추·가장 긴 피드백·버튼을 위아래로 쌓아도 높이가 실제로 들어가면 쌓고, 넘치면 좌우로 나눈다(순서 맞추기는 늘 좌우).
  bool _stackFits(ElemKoBreak b, double fs, BoxConstraints c, double pad) {
    final scaler = MediaQuery.textScalerOf(context);
    final w = math.min(c.maxWidth - pad * 2, kStackMaxWidth);
    double h(String t, TextStyle st, double width) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: st),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout(maxWidth: math.max(40, width));
      final v = tp.height;
      tp.dispose();
      return v;
    }

    final inner = w - (b.isPhoneLandscape ? 20 : (b.isTablet ? 36 : 24)) - 5;
    var q =
        h(p.stem, kStyle(fs * 1.05, weight: FontWeight.w800, height: 1.4), inner) +
        h('문제', kStyle(b.isTablet ? 15 : 12), inner) +
        6 +
        b.spaceSm +
        (b.isPhoneLandscape ? 20 : (b.isTablet ? 36 : 24)) +
        5;
    if (p.passage != null) q += b.spaceSm + h(p.passage!, kStyle(fs * 0.95, weight: FontWeight.w600, height: 1.55), inner - 28) + 31;
    final double ans;
    if (p.type == ProblemType.ox) {
      ans = b.isPhoneLandscape ? 78.0 : (b.isTablet ? 130.0 : 96.0);
    } else {
      // 고르기·문장 찾기: 단추 하나하나의 글 높이를 재서 더한다(_options와 같은 치수).
      final minH = b.isPhoneLandscape ? 40.0 : (b.isTablet ? 64.0 : 46.0);
      final vpad = b.isPhoneLandscape ? 4.0 : 8.0;
      final textW = w - 24 - 5 - fs * 1.5 - 10;
      var sum = 0.0;
      for (final o in p.options) {
        sum += math.max(minH, h(o, kStyle(fs * 0.95, weight: FontWeight.w700, height: 1.35), textW) + vpad * 2 + 5);
      }
      ans = sum + (p.options.length - 1) * (b.isPhoneLandscape ? 5.0 : 8.0);
    }
    final longest = [p.hint, p.explain].reduce((a, z) => a.length >= z.length ? a : z);
    final answerText = p.type == ProblemType.ox ? 'O' : p.options[p.answer];
    final fb =
        (b.isTablet ? 32 : 24) +
        h('정답은 「$answerText」', kStyle(fs, weight: FontWeight.w800, height: 1.3), inner - 70) +
        2 +
        h(longest, kStyle(fs * 0.9, weight: FontWeight.w600, height: 1.45), inner - 70);
    final action = (b.isPhoneLandscape ? 40.0 : (b.isTablet ? 58.0 : 48.0)) + 4 + b.spaceSm;
    return q + b.spaceMd + 4 + ans + b.spaceSm + fb + action <= c.maxHeight - pad;
  }

  Widget _tag(ElemKoBreak b, String t, Color bg, Color fg, {Key? key}) => Container(
    key: key,
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: b.isPhoneLandscape ? 1 : 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
    child: Text(t, style: kStyle(b.isPhoneLandscape ? 11 : (b.isTablet ? 15 : 12), color: fg, height: 1.2)),
  );

  (Color, Color) _optColors(int i) {
    final reveal = _status == _Status.correct || _status == _Status.revealed;
    if (reveal && i == p.answer) return (kGreenSoft, kGreen);
    if (_picked == i && _status != _Status.idle && i != p.answer) return (kCoralSoft, kWrong);
    return (Colors.white, const Color(0xFFE0CBA8));
  }

  Widget _options(ElemKoBreak b, double fs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < p.options.length; i++) ...[
          if (i > 0) SizedBox(height: b.isPhoneLandscape ? 5 : 8),
          Builder(
            builder: (_) {
              final (bg, line) = _optColors(i);
              return _judgeFx(
                i,
                BigButton(
                  key: ValueKey('upper-opt-$i'),
                  onTap: () => _choose(i),
                  color: bg,
                  borderColor: line,
                  shadow: false,
                  minHeight: b.isPhoneLandscape ? 40 : (b.isTablet ? 64 : 46),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: b.isPhoneLandscape ? 4 : 8),
                  child: Row(
                    children: [
                      Container(
                        width: fs * 1.5,
                        height: fs * 1.5,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: line.withValues(alpha: 0.25)),
                        child: Text('${i + 1}', style: kStyle(fs * 0.8, height: 1)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(p.options[i], style: kStyle(fs * 0.95, weight: FontWeight.w700, height: 1.35)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _ox(ElemKoBreak b, double fs) {
    final h = b.isPhoneLandscape ? 78.0 : (b.isTablet ? 130.0 : 96.0);
    return Row(
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) SizedBox(width: b.spaceSm),
          Expanded(
            child: Builder(
              builder: (_) {
                final (bg, line) = _optColors(i);
                return _judgeFx(
                  i,
                  BigButton(
                    key: ValueKey('upper-opt-$i'),
                    onTap: () => _choose(i),
                    color: bg,
                    borderColor: line,
                    minHeight: h,
                    semanticLabel: i == 0 ? '맞아요, O' : '틀려요, X',
                    child: Icon(i == 0 ? Icons.circle_outlined : Icons.close_rounded, size: h * 0.55, color: i == 0 ? const Color(0xFF3B82C4) : kWrong),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _orderPad(ElemKoBreak b, double fs) {
    final reveal = _status == _Status.revealed;
    final slots = reveal ? List<int>.generate(p.options.length, (i) => i) : _order;
    final display = p.display.isEmpty ? List<int>.generate(p.options.length, (i) => i) : p.display;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _slotsFx(
          Container(
            key: const ValueKey('upper-ord-slots'),
            padding: const EdgeInsets.all(8),
            constraints: BoxConstraints(minHeight: b.isPhoneLandscape ? 44 : 60),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEBDCC0), width: 1.5),
            ),
            child: slots.isEmpty
                ? Text(
                    '아래 카드를 차례대로 눌러 보세요.',
                    style: kStyle(fs * 0.85, color: kSubText, weight: FontWeight.w600),
                  )
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var k = 0; k < slots.length; k++)
                        RevealFx(
                          key: ValueKey('upper-slot-$k-${slots[k]}'),
                          dy: 6,
                          child: _ordTile(b, fs, '${k + 1}. ${p.options[slots[k]]}', _status == _Status.idle ? const Color(0xFFE6F0FA) : (_status == _Status.retry ? kCoralSoft : kGreenSoft)),
                        ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: b.spaceSm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final orig in display)
              if (!_order.contains(orig) && !reveal)
                GestureDetector(
                  key: ValueKey('upper-ord-$orig'),
                  onTap: () => _pickOrder(orig),
                  child: PressScale(child: _ordTile(b, fs, p.options[orig], Colors.white, border: true)),
                ),
          ],
        ),
        if (_order.isNotEmpty && _status == _Status.idle)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('upper-ord-reset'),
              onPressed: () => setState(_order.clear),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('처음부터', style: kStyle(fs * 0.85, color: kSubText)),
            ),
          ),
      ],
    );
  }

  Widget _ordTile(ElemKoBreak b, double fs, String text, Color bg, {bool border = false}) => Container(
    constraints: BoxConstraints(minHeight: b.isPhoneLandscape ? 36 : 46),
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: b.isPhoneLandscape ? 6 : 9),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border ? const Color(0xFFE0CBA8) : Colors.transparent, width: 2),
    ),
    child: Text(text, style: kStyle(fs * 0.9, weight: FontWeight.w700, height: 1.3)),
  );

  Widget _feedback(ElemKoBreak b, double fs) {
    final answerText = p.type == ProblemType.order ? p.options.join(' → ') : (p.type == ProblemType.ox ? (p.answer == 0 ? 'O' : 'X') : p.options[p.answer]);
    final (bg, line, head, body) = switch (_status) {
      _Status.correct => (kGreenSoft, kGreen, _attempts == 1 ? '맞았어요!' : '이번엔 맞았어요!', p.explain),
      _Status.retry => (kSunSoft, const Color(0xFFF2C66D), '한 번 더 생각해 볼까?', p.hint),
      _Status.revealed => (const Color(0xFFFFF1EA), const Color(0xFFF0B79A), '정답은 「$answerText」', p.explain),
      _Status.idle => (Colors.white, Colors.white, '', ''),
    };
    return Container(
      key: ValueKey('upper-feedback-${_status.name}'),
      padding: EdgeInsets.all(b.isTablet ? 14 : 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: line, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HorongAvatar(size: b.isPhoneLandscape ? 28 : (b.isTablet ? 44 : 34)),
          SizedBox(width: b.spaceSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(head, style: kStyle(fs, weight: FontWeight.w800, height: 1.3)),
                const SizedBox(height: 2),
                Text(body, style: kStyle(fs * 0.9, weight: FontWeight.w600, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(ElemKoBreak b, double fs) {
    final retry = _status == _Status.retry;
    final last = _prob == u.problems.length - 1;
    return Align(
      alignment: Alignment.centerRight,
      child: BigButton(
        key: ValueKey(retry ? 'upper-retry' : 'upper-next'),
        onTap: retry ? _retry : _nextProblem,
        color: retry ? kSun : kGreen,
        borderColor: retry ? const Color(0xFFE0A41F) : kGreen,
        minHeight: b.isPhoneLandscape ? 40 : (b.isTablet ? 58 : 48),
        padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 26 : 16, vertical: 6),
        child: Text(retry ? '다시 풀기' : (last ? '정리하러 가기' : '다음 문제'), style: kStyle(fs, color: retry ? kText : Colors.white, height: 1.2)),
      ),
    );
  }

  // ───────── 정리 ─────────
  Widget _summary(ElemKoBreak b) {
    final fs = b.isPhoneLandscape ? 15.0 : (b.isTablet ? 21.0 : 16.0);
    final remember = u.rememberCard;
    final ratio = u.problems.isEmpty ? 0.0 : _firstTry / u.problems.length;
    final shards = ratio >= 0.9 ? 2 : (ratio >= 0.5 ? 1 : 0);
    final rewards = <RewardItem>[
      if (!widget.reviewOnly) RewardItem(kind: RewardKind.orb, name: '오브', qty: 2, reason: '${u.unitCode} 단원을 끝까지 했어요'),
      if (!widget.reviewOnly && shards > 0) RewardItem(kind: RewardKind.shard, name: '조각', qty: shards, reason: '첫 도전에 $_firstTry문제 맞혔어요'),
    ];
    final right = Container(
      padding: EdgeInsets.all(b.isPhoneLandscape ? 10 : (b.isTablet ? 18 : 12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8D6B5), width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CountUp(
                    key: const ValueKey('upper-score'),
                    value: _firstTry,
                    builder: (context, n) => Text('첫 도전에 $n / ${u.problems.length} 맞혔어요', style: kStyle(fs * 1.1, weight: FontWeight.w800, height: 1.3)),
                  ),
                  SizedBox(height: b.spaceSm),
                  Text('오늘 배운 말', style: kStyle(fs * 0.85, color: kSubText, height: 1.2)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final w in u.learnedWords)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: kGreenSoft, borderRadius: BorderRadius.circular(12)),
                          child: Text(w, style: kStyle(fs * 0.85, color: const Color(0xFF2C6E3F), height: 1.2)),
                        ),
                    ],
                  ),
                  SizedBox(height: b.spaceSm),
                  if (widget.reviewOnly)
                    Text(
                      '복습한 단원이라 보상 없이 기록만 남겨요.',
                      style: kStyle(fs * 0.85, color: kSubText, weight: FontWeight.w600),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final r in rewards)
                          GestureDetector(
                            key: ValueKey('upper-reward-${r.kind.name}'),
                            onTap: () => widget.onRewardTap?.call(r),
                            child: PressScale(
                              child: RevealFx(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(16)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      RewardIcon(kind: r.kind, size: b.isPhoneLandscape ? 24 : 34),
                                      const SizedBox(width: 4),
                                      CountUp(
                                        value: r.qty,
                                        builder: (context, n) => Text('${r.name} +$n', style: kStyle(fs * 0.9, color: const Color(0xFF8A5A00), height: 1.2)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (u.advancedNote != null) ...[
                    SizedBox(height: b.spaceSm),
                    Text(
                      '심화 알림 · ${u.advancedNote}',
                      key: const ValueKey('upper-advanced-note'),
                      style: kStyle(fs * 0.8, color: const Color(0xFF7B3FA6), weight: FontWeight.w600, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: b.spaceSm),
          Align(
            alignment: Alignment.centerRight,
            child: BigButton(
              key: const ValueKey('upper-done'),
              onTap: widget.onClose,
              color: kGreen,
              borderColor: kGreen,
              minHeight: b.isPhoneLandscape ? 40 : (b.isTablet ? 58 : 48),
              padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 26 : 16, vertical: 6),
              child: Text('단원 고르기로', style: kStyle(fs, color: Colors.white, height: 1.2)),
            ),
          ),
        ],
      ),
    );
    final board = _board(b, remember?.title ?? u.title, remember?.board ?? [u.goal], '꼭 기억해!', key: const ValueKey('upper-summary-board'));
    return KeyedSubtree(
      key: const ValueKey('upper-summary'),
      child: _split(b, left: board, right: right, leftFlex: 1, rightFlex: 1),
    );
  }
}
