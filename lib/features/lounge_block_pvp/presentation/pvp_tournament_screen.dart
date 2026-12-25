/// 친구 8인 순위결정 토너먼트 화면(16:9). 대기실(8명 모으기) → 무작위 대진 → 3라운드 → 1~8위.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_tournament_service.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_tournament.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';

/// 오프라인 하네스에서 빈자리를 채울 친구 이름.
const List<String> kPvpTournamentAiNames = [
  '서윤',
  '도윤',
  '하린',
  '지호',
  '민준',
  '예린',
  '시우',
  '채원',
];

class LoungePvpTournamentScreen extends ConsumerStatefulWidget {
  const LoungePvpTournamentScreen({
    super.key,
    required this.settings,
    required this.myName,
    this.service,
    this.initialLobby,
  });

  final PvpMatchSettings settings;
  final String myName;

  /// 없으면 이 기기 인메모리 토너먼트(오프라인 시뮬레이션).
  final PvpTournamentService? service;
  final PvpTournamentLobby? initialLobby;

  @override
  ConsumerState<LoungePvpTournamentScreen> createState() =>
      _LoungePvpTournamentScreenState();
}

class _LoungePvpTournamentScreenState
    extends ConsumerState<LoungePvpTournamentScreen> {
  late final PvpTournamentService _service =
      widget.service ?? InMemoryPvpTournamentService('me');
  PvpTournamentLobby? _lobby;
  StreamSubscription<PvpTournamentLobby>? _sub;
  bool _busy = false;

  bool get _offline => _service is InMemoryPvpTournamentService;

  @override
  void initState() {
    super.initState();
    final init = widget.initialLobby;
    if (init != null) {
      _attach(init);
    } else {
      unawaited(
        _service.create(name: widget.myName, settings: widget.settings).then((
          t,
        ) {
          if (mounted) _attach(t);
        }),
      );
    }
  }

  void _attach(PvpTournamentLobby t) {
    setState(() => _lobby = t);
    unawaited(_sub?.cancel());
    _sub = _service.watch(t.code).listen((x) {
      if (mounted) setState(() => _lobby = x);
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _fillAi() => _run(() async {
    final t = _lobby!;
    var i = 0;
    while ((_lobby?.players.length ?? 8) < PvpTournament.size &&
        i < kPvpTournamentAiNames.length) {
      await _service.join(
        t.code,
        name: kPvpTournamentAiNames[i],
        asUid: 'ai-${i + 1}',
      );
      i++;
    }
  });

  Future<void> _start() => _run(() async {
    await _service.start(
      _lobby!.code,
      seed: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
    );
  });

  String _winnerOf(
    PvpTournamentMatch m,
    PvpPlayerResult a,
    PvpPlayerResult b,
    int seed,
  ) {
    final o = pvpJudge(
      myScore: a.score,
      oppScore: b.score,
      myKo: a.ko,
      oppKo: b.ko,
    );
    if (o == PvpOutcome.win) return m.a;
    if (o == PvpOutcome.lose) return m.b;
    return PvpTournament.tieBreak(
      a: m.a,
      b: m.b,
      comboA: a.maxCombo,
      comboB: b.maxCombo,
      sentA: a.trapsSent,
      sentB: b.trapsSent,
      seed: seed,
    );
  }

  /// 오프라인: 내 경기를 뺀 이번 라운드 경기를 AI 모의 경기로 채운다.
  Future<void> _simulateOthers() => _run(() async {
    final t = _lobby!;
    final br = t.bracket!;
    for (final m in br.matchesOf(br.currentRound)) {
      if (m.done || m.involves(_service.myUid)) continue;
      final seed = br.seed + m.slot.index * 101;
      final r = pvpQuickSim(
        aId: m.a,
        bId: m.b,
        settings: t.settings,
        seed: seed,
        maxMoves: 40,
      );
      await _service.report(
        t.code,
        m.slot,
        winner: _winnerOf(m, r.a, r.b, seed),
        scoreA: r.a.score,
        scoreB: r.b.score,
      );
    }
  });

  Future<void> _playMine() async {
    final t = _lobby!;
    final br = t.bracket!;
    final m = br.pendingMatchOf(_service.myUid);
    if (m == null) return;
    final oppId = m.a == _service.myUid ? m.b : m.a;
    final opp = br.player(oppId);
    if (_offline) {
      final setup = await createPvpPracticeMatch(
        settings: t.settings,
        myName: widget.myName,
        aiName: '${opp.name} (AI 대역)',
        seed: br.seed + m.slot.index,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
          builder: (_) => LoungePvpBattleScreen(
            controller: setup.controller,
            ai: setup.ai,
            onFinished: (s) => unawaited(_reportMine(m, s)),
          ),
        ),
      );
      return;
    }
    // 온라인: 경기 번호로 정해진 1:1 방에서 만난다(먼저 온 사람이 만들고, 나중 사람이 들어간다).
    final rooms = ref.read(pvpOnlineRoomServiceProvider);
    if (rooms == null) return;
    final room = await rooms.createRoom(
      settings: t.settings,
      displayName: widget.myName,
      fixedCode: pvpTournamentRoomCode(t.code, m.slot),
    );
    await rooms.setReady(room.code, true);
    final playing = await rooms
        .watchRoom(room.code)
        .firstWhere((r) => r.status == PvpRoomStatus.playing && r.full);
    if (!mounted) return;
    final stats = PvpPlayerStats.resolve(
      t.settings.mode,
      ref.read(loungeBlockUpgradeControllerProvider),
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
        builder: (_) => LoungePvpBattleScreen(
          controller: createPvpRoomMatch(
            service: rooms,
            room: playing,
            myStats: stats,
            mySkills: ref.read(loungeSkillControllerProvider).equippedSkills,
          ),
          onFinished: (s) => unawaited(_reportMine(m, s)),
        ),
      ),
    );
  }

  Future<void> _reportMine(PvpTournamentMatch m, PvpMatchSummary s) async {
    final meIsA = m.a == _service.myUid;
    final a = meIsA ? s.me : s.opponent;
    final b = meIsA ? s.opponent : s.me;
    try {
      await _service.report(
        _lobby!.code,
        m.slot,
        winner: _winnerOf(m, a, b, _lobby!.bracket!.seed + m.slot.index),
        scoreA: a.score,
        scoreB: b.score,
      );
    } on StateError {
      // 상대가 먼저 보고했으면 그대로 둔다.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _lobby;
    return LoungeBlockBgmScope(
      child: Scaffold(
        backgroundColor: PvpPalette.bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final barH = (box.maxHeight * 0.1).clamp(40.0, 56.0);
              return Padding(
                padding: EdgeInsets.all(box.maxHeight < 420 ? 6 : 10),
                child: Column(
                  children: [
                    SizedBox(height: barH, child: _topBar(t, barH)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: t == null
                          ? const Center(child: CircularProgressIndicator())
                          : (t.bracket == null
                                ? _waiting(t)
                                : _bracket(t, t.bracket!)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar(PvpTournamentLobby? t, double h) {
    final br = t?.bracket;
    final round = br?.currentRound ?? 0;
    final mine = br?.pendingMatchOf(_service.myUid);
    return Row(
      children: [
        IconButton(
          key: const ValueKey('pvp-tour-back'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, color: PvpPalette.ink),
        ),
        Expanded(
          child: PvpFitText(
            '친구 8인 순위결정 토너먼트${t == null ? '' : ' · 코드 ${t.code}'}',
            style: TextStyle(
              color: PvpPalette.ink,
              fontWeight: FontWeight.w900,
              fontSize: h * 0.42,
            ),
          ),
        ),
        if (t != null) ...[
          PvpBadge(
            '${t.settings.mode.label} · ${t.settings.timeLimit.label} · ${t.settings.colors.label}',
            fontSize: 11,
          ),
          const SizedBox(width: 6),
        ],
        if (br != null && !br.finished) ...[
          PvpBadge(
            '$round라운드 진행 중',
            key: const ValueKey('pvp-tour-round'),
            color: PvpPalette.me,
            fontSize: 11,
          ),
          const SizedBox(width: 6),
          if (mine != null)
            FilledButton(
              key: const ValueKey('pvp-tour-play'),
              onPressed: _busy ? null : () => unawaited(_run(_playMine)),
              style: FilledButton.styleFrom(
                backgroundColor: PvpPalette.accent,
                foregroundColor: PvpPalette.bg,
              ),
              child: const Text(
                '내 경기 시작',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          if (_offline) ...[
            const SizedBox(width: 6),
            OutlinedButton(
              key: const ValueKey('pvp-tour-sim'),
              onPressed: _busy ? null : _simulateOthers,
              style: OutlinedButton.styleFrom(
                foregroundColor: PvpPalette.ink,
                side: const BorderSide(color: PvpPalette.line),
              ),
              child: const Text('다른 경기 진행'),
            ),
          ],
        ],
        if (br != null && br.finished)
          const PvpBadge(
            '전 순위 확정!',
            key: ValueKey('pvp-tour-done'),
            color: PvpPalette.accent,
            fontSize: 12,
          ),
      ],
    );
  }

  Widget _waiting(PvpTournamentLobby t) {
    final host = t.hostUid == _service.myUid;
    return PvpPanel(
      key: const ValueKey('pvp-tour-waiting'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            '친구 ${t.players.length}/8명 모임 · 8명이 모이면 무작위 대진(2:2:2:2)을 만들어요',
            style: const TextStyle(
              color: PvpPalette.ink,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - 3 * 8) / 4;
                final h = math.max(30.0, (c.maxHeight - 8) / 2);
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < 8; i++)
                      SizedBox(
                        width: w,
                        height: math.min(h, 80),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: PvpPalette.panelSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: i < t.players.length
                                  ? PvpPalette.me
                                  : PvpPalette.line,
                            ),
                          ),
                          child: PvpFitText(
                            i < t.players.length ? t.players[i].name : '빈자리',
                            alignment: Alignment.center,
                            style: TextStyle(
                              color: i < t.players.length
                                  ? PvpPalette.ink
                                  : PvpPalette.soft,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Row(
            children: [
              if (_offline)
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('pvp-tour-fill-ai'),
                    onPressed: _busy || t.full ? null : _fillAi,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PvpPalette.ink,
                      side: const BorderSide(color: PvpPalette.line),
                    ),
                    child: const PvpFitText(
                      '빈자리 AI 친구로 채우기(오프라인)',
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('pvp-tour-start'),
                  onPressed: _busy || !t.full || !host ? null : _start,
                  style: FilledButton.styleFrom(
                    backgroundColor: PvpPalette.accent,
                    foregroundColor: PvpPalette.bg,
                  ),
                  child: const PvpFitText(
                    '무작위 대진 만들기',
                    alignment: Alignment.center,
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bracket(PvpTournamentLobby t, PvpTournament br) {
    Widget col(String title, List<(String?, PvpTournamentSlot)> slots) =>
        SizedBox(
          width: 268,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 34,
                child: PvpFitText(
                  title,
                  style: const TextStyle(
                    color: PvpPalette.accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              for (final (group, slot) in slots) ...[
                SizedBox(
                  height: 22,
                  child: group == null
                      ? null
                      : PvpFitText(
                          group,
                          style: const TextStyle(
                            color: PvpPalette.soft,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                ),
                _card(br, slot),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
    Widget arrow() => const SizedBox(
      width: 26,
      child: Center(
        child: Icon(
          Icons.chevron_right_rounded,
          color: PvpPalette.line,
          size: 30,
        ),
      ),
    );
    final content = SizedBox(
      width: 1240,
      height: 560,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          col('1라운드 · 8강', const [
            (null, PvpTournamentSlot.r1m1),
            (null, PvpTournamentSlot.r1m2),
            (null, PvpTournamentSlot.r1m3),
            (null, PvpTournamentSlot.r1m4),
          ]),
          arrow(),
          col('2라운드 · 승자조/패자조', const [
            ('승자조 (1~4위 다툼)', PvpTournamentSlot.winnersSemi1),
            (null, PvpTournamentSlot.winnersSemi2),
            ('패자조 (5~8위 다툼)', PvpTournamentSlot.losersSemi1),
            (null, PvpTournamentSlot.losersSemi2),
          ]),
          arrow(),
          col('3라운드 · 순위결정전', const [
            (null, PvpTournamentSlot.place1),
            (null, PvpTournamentSlot.place3),
            (null, PvpTournamentSlot.place5),
            (null, PvpTournamentSlot.place7),
          ]),
          const SizedBox(width: 18),
          Expanded(child: _standings(br)),
        ],
      ),
    );
    return FittedBox(
      key: const ValueKey('pvp-tour-bracket'),
      fit: BoxFit.contain,
      child: content,
    );
  }

  Widget _card(PvpTournament br, PvpTournamentSlot slot) {
    final m = br.match(slot);
    final places = slot.places;
    Widget row(String? id, int score, bool top) {
      final name = id == null ? '대기 중' : br.player(id).name;
      final won = m != null && m.done && m.winner == id;
      final me = id == _service.myUid;
      final place = places == null || m == null || !m.done
          ? null
          : (won ? places.$1 : places.$2);
      return SizedBox(
        height: 30,
        child: Row(
          children: [
            Container(
              width: 6,
              height: 22,
              decoration: BoxDecoration(
                color: won ? PvpPalette.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: PvpFitText(
                '$name${me ? ' (나)' : ''}',
                style: TextStyle(
                  color: id == null
                      ? PvpPalette.soft
                      : (me
                            ? PvpPalette.me
                            : (won ? PvpPalette.ink : PvpPalette.soft)),
                  fontWeight: won ? FontWeight.w900 : FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            if (m != null && m.done)
              PvpFitText(
                formatPvpScore(score),
                style: TextStyle(
                  color: won ? PvpPalette.ink : PvpPalette.soft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (place != null) ...[
              const SizedBox(width: 6),
              PvpBadge(
                '$place위',
                color: place <= 3 ? PvpPalette.accent : PvpPalette.soft,
                fontSize: 11,
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      key: ValueKey('pvp-tour-match-${slot.name}'),
      height: 96,
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
      decoration: BoxDecoration(
        color: PvpPalette.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: m != null && m.involves(_service.myUid)
              ? PvpPalette.me
              : (m?.done ?? false ? PvpPalette.line : PvpPalette.panelSoft),
          width: m != null && m.involves(_service.myUid) ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 22,
            child: PvpFitText(
              '${slot.label}${m == null ? '' : (m.done ? ' · 종료' : ' · 진행 대기')}',
              style: const TextStyle(
                color: PvpPalette.soft,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          row(m?.a, m?.scoreA ?? 0, true),
          row(m?.b, m?.scoreB ?? 0, false),
        ],
      ),
    );
  }

  Widget _standings(PvpTournament br) {
    final p = br.placements;
    final byPlace = {for (final e in p.entries) e.value: e.key};
    return PvpPanel(
      key: const ValueKey('pvp-tour-standings'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(
            height: 34,
            child: PvpFitText(
              '최종 순위',
              style: TextStyle(
                color: PvpPalette.accent,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ),
          for (var place = 1; place <= 8; place++)
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 46,
                    child: PvpFitText(
                      '$place위',
                      style: TextStyle(
                        color: switch (place) {
                          1 => const Color(0xFFFFD54F),
                          2 => const Color(0xFFCFD8DC),
                          3 => const Color(0xFFE0A15E),
                          _ => PvpPalette.soft,
                        },
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    child: PvpFitText(
                      byPlace[place] == null
                          ? '—'
                          : br.player(byPlace[place]!).name +
                                (byPlace[place] == _service.myUid
                                    ? ' (나)'
                                    : ''),
                      key: ValueKey('pvp-tour-place-$place'),
                      style: TextStyle(
                        color: byPlace[place] == _service.myUid
                            ? PvpPalette.me
                            : PvpPalette.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
