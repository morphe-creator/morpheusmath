// ════════════════════════════════════════════════════════════════════
//  공용 인터랙션 게임 노드 — GameSpec 데이터만 받아 실제 조작 · 판정 · 점수를 처리한다.
//   · SliderGame : 슬라이더(+/− 버튼) 조작 → 좌측 자료 · 지표가 실시간으로 바뀜 → [판정하기]
//   · SortGame   : 카드를 칸(또는 저울 접시)에 분류 → 즉시 판정 · 해설
//   · ChoiceGame : 상황마다 선택 → 지표 변화 · 호롱이 피드백
//  레이아웃은 다른 노드와 같은 좌(자료) · 우(호롱이 · 조작) 반응형 2단 + 태블릿 분기.
// ════════════════════════════════════════════════════════════════════
part of 'template.dart';

enum GamePhase { intro, play, done }

class GameNodeScreen extends StatefulWidget {
  /// demo: 0 = 설명(시작 전) · 1 = 첫 미션 · 2 = 첫 미션 판정 피드백(정답 예 적용) · 3 = 결과
  const GameNodeScreen({super.key, required this.unit, this.demo = 0});
  final UnitSpec unit;
  final int demo;
  @override
  State<GameNodeScreen> createState() => GameNodeState();
}

class GameNodeState extends State<GameNodeScreen> {
  GameSpec get g => widget.unit.game!;
  Color get acc => widget.unit.area.color;
  GamePhase phase = GamePhase.intro;
  int round = 0, score = 0, tries = 0;
  bool judged = false; // 현재 미션 판정 완료(다음으로 넘어갈 수 있음)
  bool? lastOk;
  String? feedback;
  late List<int> vals; // 슬라이더 값
  late List<int> meters; // 선택 게임 지표
  final placed = <int, int>{}; // 분류 게임: 카드 → 놓인 칸
  int? chosen;

  @override
  void initState() {
    super.initState();
    _reset();
    final d = widget.demo;
    if (d >= 1) phase = GamePhase.play;
    if (d >= 2) {
      switch (g) {
        case SliderGame(:final rounds):
          vals = [...rounds[0].example];
          judge();
        case SortGame(:final cards):
          for (var i = 0; i < 3 && i < cards.length; i++) {
            sortPick(cards[i].bin);
            if (i < 2) next();
          }
        case ChoiceGame(:final rounds):
          choose(rounds[0].options.indexWhere((o) => o.ok));
      }
    }
    if (d >= 3) {
      phase = GamePhase.done;
      score = g.total;
    }
  }

  void _reset() {
    phase = GamePhase.intro;
    round = 0;
    score = 0;
    tries = 0;
    judged = false;
    lastOk = null;
    feedback = null;
    chosen = null;
    placed.clear();
    final gg = g;
    vals = gg is SliderGame ? [for (final s in gg.sliders) s.init] : const [];
    meters = gg is ChoiceGame ? [...gg.init] : const [];
  }

  // ── 조작 ──
  void start() => setState(() => phase = GamePhase.play);

  void setVal(int i, int v) {
    final s = (g as SliderGame).sliders[i];
    setState(() {
      vals = [...vals]..[i] = v.clamp(s.min, s.max);
      if (judged && lastOk == false) judged = false;
    });
  }

  void judge() {
    final sg = g as SliderGame;
    final r = sg.rounds[round];
    final ok = r.check(vals);
    setState(() {
      tries++;
      lastOk = ok;
      if (ok) {
        if (tries == 1) score++;
        judged = true;
        feedback = '${tries == 1 ? '한 번에 성공! +1점' : '성공! ($tries번째 시도)'}  ${r.success}';
      } else {
        feedback = '아직이에요. ${r.hint}';
      }
    });
  }

  void sortPick(int bin) {
    final sg = g as SortGame;
    if (judged) return;
    final c = sg.cards[round];
    final ok = c.bin == bin;
    setState(() {
      tries++;
      chosen = bin;
      lastOk = ok;
      if (!ok) {
        final hint = c.retryHint ?? '카드에서 판단할 단서를 찾고 칸마다 무엇이 다른지 비교해 봐요.';
        feedback = '${sg.bins[bin]} 칸은 아니에요. $hint 다시 골라 봐요.';
        return;
      }
      placed[round] = bin;
      judged = true;
      if (tries == 1) score++;
      feedback = '${tries == 1 ? '정답! +1점' : '다시 골라 맞혔어요!'}  ${c.why}';
    });
  }

  void choose(int i) {
    final cg = g as ChoiceGame;
    if (judged) return;
    final o = cg.rounds[round].options[i];
    setState(() {
      chosen = i;
      judged = true;
      lastOk = o.ok;
      if (o.ok) score++;
      meters = [for (var k = 0; k < meters.length; k++) (meters[k] + (o.effects[k] ?? 0)).clamp(0, 100)];
      feedback = '${o.ok ? '좋은 판단! +1점' : '다시 생각해 봐요.'}  ${o.feedback}';
    });
  }

  void next() {
    if (g is SortGame && (phase != GamePhase.play || !judged)) return;
    setState(() {
      if (round + 1 >= g.total) {
        phase = GamePhase.done;
        return;
      }
      round++;
      tries = 0;
      judged = false;
      lastOk = null;
      feedback = null;
      chosen = null;
    });
  }

  void retry() => setState(_reset);

  // ── 화면 ──
  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final acc = unit.area.color;
    return NodeShell(
      accent: acc,
      badge: unit.badge,
      title: unit.title,
      step: phase == GamePhase.intro ? 0 : (phase == GamePhase.done ? g.total : round + 1),
      total: g.total,
      strip: Row(children: [
        _nodePill('게임', acc, icon: Icons.sports_esports_rounded),
        SizedBox(width: u(10)),
        _nodePill(g.kind, acc, filled: false),
        SizedBox(width: u(12)),
        Expanded(child: MT(g.title, size: 21, weight: FontWeight.w800, height: 1.2)),
        Container(
          key: const ValueKey('gameScore'),
          padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(5)),
          decoration: BoxDecoration(color: const Color(0xFFFFF3DC), borderRadius: BorderRadius.circular(u(30)), border: Border.all(color: kOrange, width: 1.6)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.star_rounded, size: u(20), color: kOrange),
            SizedBox(width: u(4)),
            MT('점수 $score / ${g.total}', size: 18, color: const Color(0xFF8A4A00), weight: FontWeight.w800, height: 1.2),
          ]),
        ),
      ]),
      body: _twoCol(_left(context), _right(context)),
    );
  }

  // 좌측: 실시간 자료 · 보드 · 지표
  Widget _left(BuildContext context) {
    final gg = g;
    switch (gg) {
      case SliderGame():
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _fittedCard(gg.view(vals), key: const ValueKey('gameView')),
        ]);
      case SortGame():
        return CardBox(pad: MatLayout.cardPad, child: gg.scale ? _scaleBoard(gg) : _binBoard(gg));
      case ChoiceGame():
        final r = gg.rounds[phase == GamePhase.done ? gg.rounds.length - 1 : round];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: MaterialCard(PassageSpec([('', r.situation)], kind: '상황', title: r.title))),
          SizedBox(height: MatLayout.gap),
          _meterCard([for (var k = 0; k < gg.meters.length; k++) GameMeter(gg.meters[k], meters[k], goal: 50)], delta: chosen == null ? null : r.options[chosen!].effects),
        ]);
    }
  }

  Widget _meterCard(List<GameMeter> ms, {Map<int, int>? delta}) {
    return Container(
      key: const ValueKey('gameMeters'),
      padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(compact ? 4 : 10)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(16)), border: Border.all(color: acc, width: 1.6)),
      child: Column(children: [
        for (var i = 0; i < ms.length; i++)
          Padding(
            padding: EdgeInsets.symmetric(vertical: u(compact ? 1 : 3)),
            child: Row(children: [
              SizedBox(width: u(compact ? 120 : 130), child: MT(ms[i].label, size: compact ? 15 : 17, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2)),
              Expanded(
                child: LayoutBuilder(builder: (c, box) {
                  final f = (ms[i].value / ms[i].max).clamp(0.0, 1.0);
                  final goal = ms[i].goal;
                  return SizedBox(
                    height: u(compact ? 12 : 16),
                    child: Stack(children: [
                      Container(decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(u(8)), border: Border.all(color: acc.withValues(alpha: .35)))),
                      FractionallySizedBox(widthFactor: f, child: Container(decoration: BoxDecoration(color: acc, borderRadius: BorderRadius.circular(u(8))))),
                      if (goal != null) Positioned(left: box.maxWidth * goal / ms[i].max - 1, top: 0, bottom: 0, child: Container(width: 2, color: const Color(0xFF1A2332))),
                    ]),
                  );
                }),
              ),
              SizedBox(width: u(8)),
              SizedBox(
                width: u(compact ? 78 : 92),
                child: MT('${ms[i].value}${ms[i].unit}${delta != null && (delta[i] ?? 0) != 0 ? ' ${delta[i]! > 0 ? '▲' : '▼'}' : ''}', size: compact ? 15 : 17, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2, align: TextAlign.end),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _binBoard(SortGame sg) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MT(sg.boardTitle, size: compact ? 16 : 19, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2, align: TextAlign.center),
      SizedBox(height: u(compact ? 4 : 8)),
      Expanded(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var b = 0; b < sg.bins.length; b++) ...[
            if (b > 0) SizedBox(width: u(8)),
            Expanded(
              child: Container(
                key: ValueKey('board_$b'),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: acc, width: 1.6)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    padding: EdgeInsets.symmetric(vertical: u(compact ? 3 : 7), horizontal: u(4)),
                    decoration: BoxDecoration(color: const Color(0xFFF8FAFC), border: Border(bottom: BorderSide(color: acc, width: 1.5)), borderRadius: BorderRadius.vertical(top: Radius.circular(u(11)))),
                    child: MT(sg.bins[b], size: compact ? 14 : 17, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2, align: TextAlign.center),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(u(compact ? 3 : 6)),
                      child: Wrap(spacing: u(4), runSpacing: u(4), alignment: WrapAlignment.center, children: [
                        for (final e in placed.entries)
                          if (e.value == b) _tagChip(sg.cards[e.key].tag, e.key == round && judged ? (lastOk! ? kGreen : kRed) : acc),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ]),
      ),
    ]);
  }

  Widget _tagChip(String t, Color c) => ClipRRect(
      borderRadius: BorderRadius.circular(u(8)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: u(8), vertical: u(compact ? 2 : 4)),
        decoration: BoxDecoration(color: Colors.white, border: Border(left: BorderSide(color: c, width: u(4)), top: BorderSide(color: c.withValues(alpha: .4)), right: BorderSide(color: c.withValues(alpha: .4)), bottom: BorderSide(color: c.withValues(alpha: .4)))),
        child: MT(t, size: compact ? 13 : 15, color: const Color(0xFF1A2332), weight: FontWeight.w700, height: 1.2),
      ));

  Widget _scaleBoard(SortGame sg) {
    final l = placed.values.where((b) => b == 0).length, r = placed.values.where((b) => b == 1).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MT(sg.boardTitle, size: compact ? 16 : 19, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2, align: TextAlign.center),
      Expanded(flex: 5, child: CustomPaint(key: const ValueKey('scale'), painter: _ScalePainter(l - r, acc, sg.bins), child: const SizedBox.expand())),
      Expanded(
        flex: 4,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var b = 0; b < 2; b++) ...[
            if (b > 0) SizedBox(width: u(8)),
            Expanded(
              child: Wrap(spacing: u(4), runSpacing: u(4), alignment: WrapAlignment.center, children: [
                for (final e in placed.entries)
                  if (e.value == b) _tagChip(sg.cards[e.key].tag, e.key == round && judged ? (lastOk! ? kGreen : kRed) : acc),
              ]),
            ),
          ],
        ]),
      ),
    ]);
  }

  // 우측: 호롱이 설명 · 미션 · 조작 · 피드백
  Widget _right(BuildContext context) {
    final gap = u(compact ? 6 : 10);
    final children = <Widget>[];
    Widget? bottom;
    if (phase == GamePhase.intro) {
      children.add(HoroBubble(children: [
        if (compact) MT(g.introShort, size: 22)
        else
          for (var i = 0; i < g.intro.length; i++) ...[
            if (i > 0) SizedBox(height: u(8)),
            MT(g.intro[i], size: gTablet ? 22 : 21),
          ],
      ]));
      bottom = _btn('게임 시작하기  ›', start, key: 'gameStart', primary: true);
    } else if (phase == GamePhase.done) {
      children.add(HoroBubble(children: [
        MT('**${g.total}점 만점에 $score점!** ${score == g.total ? '완벽해요.' : '틀린 미션은 다시 도전해 봐요.'}', size: 22),
        SizedBox(height: u(8)),
        MT(g.wrap, size: compact ? 22 : 21),
      ]));
      bottom = Row(children: [
        Expanded(child: _btn('다시 도전', retry, key: 'gameRetry', icon: Icons.replay_rounded)),
        SizedBox(width: u(8)),
        Expanded(flex: 2, child: _btn('실전 문항으로  ›', () => SocFlowScope.maybeOf(context)?.onGameDone?.call(score, g.total), key: 'gameExit', primary: true)),
      ]);
    } else {
      final gg = g;
      switch (gg) {
        case SliderGame():
          final r = gg.rounds[round];
          children.add(HoroBubble(children: [
            MT('**미션 ${round + 1}** · ${compact && r.short != null ? r.short! : r.prompt}', size: compact ? 22 : 21),
            if (feedback != null) ...[SizedBox(height: u(6)), _fb()],
          ]));
          for (var i = 0; i < gg.sliders.length; i++) {
            children.add(_sliderRow(i, gg.sliders[i]));
          }
          final ms = gg.meters(vals);
          if (ms.isNotEmpty) children.add(_meterCard(ms));
          bottom = judged ? _btn(round + 1 >= gg.total ? '결과 보기  ›' : '다음 미션  ›', next, key: 'gameNext', primary: true) : _btn('판정하기', judge, key: 'gameJudge', primary: true, icon: Icons.gavel_rounded);
        case SortGame():
          final c = gg.cards[round];
          children.add(HoroBubble(children: [
            MT(feedback ?? '**카드 ${round + 1} / ${gg.cards.length}** · 어느 칸에 놓을까요?', size: compact ? 22 : 21),
          ]));
          children.add(CardBox(
            key: const ValueKey('sortCard'),
            line: acc,
            child: MT(c.text, size: compact ? 20 : 21, color: const Color(0xFF1A2332), weight: FontWeight.w700, height: 1.4),
          ));
          children.add(Row(children: [
            for (var b = 0; b < gg.bins.length; b++) ...[
              if (b > 0) SizedBox(width: u(6)),
              Expanded(
                child: _btn(
                  gg.bins[b],
                  () => sortPick(b),
                  key: 'bin_$b',
                  state: judged
                      ? (chosen == b ? OptState.correct : OptState.muted)
                      : (lastOk == false && chosen == b ? OptState.wrong : OptState.normal),
                  icon: lastOk == false && chosen == b ? Icons.close_rounded : null,
                  size: compact ? 17 : 18,
                ),
              ),
            ],
          ]));
          bottom = judged ? _btn(round + 1 >= gg.total ? '결과 보기  ›' : '다음 카드  ›', next, key: 'gameNext', primary: true) : _btn('칸을 눌러 분류해요', () {}, state: OptState.muted);
        case ChoiceGame():
          final r = gg.rounds[round];
          children.add(HoroBubble(children: [
            MT(feedback ?? '**상황 ${round + 1} / ${gg.rounds.length}** · ${r.prompt}', size: compact ? 22 : 21),
          ]));
          for (var i = 0; i < r.options.length; i++) {
            final o = r.options[i];
            children.add(_btn(o.label, () => choose(i), key: 'opt_$i', size: compact ? 18 : 19, state: !judged ? OptState.normal : (o.ok ? OptState.correct : (chosen == i ? OptState.wrong : OptState.muted))));
          }
          bottom = judged ? _btn(round + 1 >= gg.total ? '결과 보기  ›' : '다음 상황  ›', next, key: 'gameNext', primary: true) : _btn('선택지를 골라 보세요', () {}, state: OptState.muted);
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: LayoutBuilder(builder: (c, box) {
          return SingleChildScrollView(
            key: const ValueKey('rightScroll'),
            physics: gText > 1.0 ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
              ]),
            ),
          );
        }),
      ),
      SizedBox(height: u(8)),
      bottom,
    ]);
  }

  Widget _fb() => Container(
        key: const ValueKey('gameFeedback'),
        padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(6)),
        decoration: BoxDecoration(
          color: lastOk == true ? const Color(0xFFE5F6EC) : const Color(0xFFFFF1DC),
          borderRadius: BorderRadius.circular(u(10)),
          border: Border(left: BorderSide(color: lastOk == true ? kGreen : kOrange, width: u(4))),
        ),
        child: MT(feedback!, size: compact ? 20 : 19, color: const Color(0xFF1A2332), height: 1.4),
      );

  Widget _sliderRow(int i, GameSlider s) {
    Widget step(IconData ic, int d, String k) => GestureDetector(
          key: ValueKey(k),
          onTap: () => setVal(i, vals[i] + d * s.step),
          child: Container(
            width: u(compact ? 30 : 36),
            height: u(compact ? 30 : 36),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: acc, width: 1.6)),
            child: Icon(ic, size: u(compact ? 18 : 22), color: acc),
          ),
        );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(compact ? 0 : 2)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: acc.withValues(alpha: .45), width: 1.4)),
      child: Row(children: [
        SizedBox(width: u(compact ? 128 : 140), child: MT(s.label, size: compact ? 16 : 17, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2)),
        step(Icons.remove_rounded, -1, 'sl_${i}_minus'),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(trackHeight: u(5), thumbShape: RoundSliderThumbShape(enabledThumbRadius: u(9)), overlayShape: RoundSliderOverlayShape(overlayRadius: u(14)), activeTrackColor: acc, thumbColor: acc, inactiveTrackColor: acc.withValues(alpha: .2)),
            child: SizedBox(
              height: u(compact ? 30 : 40),
              child: Slider(
                key: ValueKey('sl_$i'),
                min: s.min.toDouble(),
                max: s.max.toDouble(),
                divisions: ((s.max - s.min) ~/ s.step).clamp(1, 1000),
                value: vals[i].toDouble(),
                onChanged: (x) => setVal(i, (s.min + ((x - s.min) / s.step).round() * s.step)),
              ),
            ),
          ),
        ),
        step(Icons.add_rounded, 1, 'sl_${i}_plus'),
        SizedBox(width: u(8)),
        SizedBox(width: u(compact ? 64 : 72), child: MT('${vals[i]}${s.unit}', key: ValueKey('sl_${i}_val'), size: compact ? 17 : 19, color: const Color(0xFF1A2332), weight: FontWeight.w800, height: 1.2, align: TextAlign.end)),
      ]),
    );
  }

  Widget _btn(String t, VoidCallback onTap, {String? key, bool primary = false, IconData? icon, OptState state = OptState.normal, double size = 20}) =>
      GestureDetector(key: key == null ? null : ValueKey(key), onTap: onTap, child: OptBtn(t, primary: primary, icon: icon, state: state, size: size));
}

/// 저울: tilt = 왼쪽 카드 수 − 오른쪽 카드 수 (양수면 왼쪽 접시가 내려감)
class _ScalePainter extends CustomPainter {
  _ScalePainter(this.tilt, this.color, this.labels);
  final int tilt;
  final Color color;
  final List<String> labels;
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width / 2, top = s.height * .22;
    final ang = (tilt.clamp(-4, 4)) * 0.07;
    final half = s.width * .36;
    final line = Paint()
      ..color = const Color(0xFF1A2332)
      ..strokeWidth = u(4)
      ..strokeCap = StrokeCap.round;
    // 기둥 · 받침
    c.drawLine(Offset(cx, top), Offset(cx, s.height * .92), line);
    c.drawLine(Offset(cx - u(50), s.height * .92), Offset(cx + u(50), s.height * .92), line);
    final dx = half * math.cos(ang), dy = half * math.sin(ang);
    final l = Offset(cx - dx, top + dy), r = Offset(cx + dx, top - dy);
    c.drawLine(l, r, line..color = color);
    c.drawCircle(Offset(cx, top), u(7), Paint()..color = const Color(0xFF1A2332));
    for (var i = 0; i < 2; i++) {
      final p = i == 0 ? l : r;
      final pan = Paint()
        ..color = color
        ..strokeWidth = u(2.5)
        ..style = PaintingStyle.stroke;
      final w = s.width * .2, h = s.height * .32;
      c.drawLine(p, Offset(p.dx - w / 2, p.dy + h), pan);
      c.drawLine(p, Offset(p.dx + w / 2, p.dy + h), pan);
      final rect = Rect.fromLTWH(p.dx - w / 2 - u(6), p.dy + h, w + u(12), u(10));
      c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(u(5))), Paint()..color = color);
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: u(compact ? 14 : 17) * gText, fontWeight: FontWeight.w800, color: const Color(0xFF1A2332))),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: w + u(40));
      tp.paint(c, Offset(p.dx - tp.width / 2, rect.bottom + u(4)));
    }
  }

  @override
  bool shouldRepaint(covariant _ScalePainter o) => o.tilt != tilt;
}
