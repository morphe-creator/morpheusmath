/// 친구 8인 순위결정 토너먼트(3라운드, 1~8위 전 순위 확정). 경기 하나하나는 기본 1:1 대전이다.
///
/// - 1라운드(8강): 무작위 대진 4경기 → 승자조 4명 / 패자조 4명.
/// - 2라운드: 승자조 준결승 2경기(W1·W2) + 패자조 준결승 2경기(L1·L2).
/// - 3라운드(순위결정전): 1·2위전(W1승 vs W2승) · 3·4위전(W1패 vs W2패)
///   · 5·6위전(L1승 vs L2승) · 7·8위전(L1패 vs L2패).
library;

import 'dart:math' as math;

class PvpTournamentPlayer {
  const PvpTournamentPlayer({required this.id, required this.name});
  final String id;
  final String name;

  Map<String, Object?> toMap() => {'id': id, 'name': name};
  static PvpTournamentPlayer fromMap(Map<Object?, Object?> m) =>
      PvpTournamentPlayer(id: m['id'] as String, name: (m['name'] as String?) ?? '');
}

/// 경기 자리.
enum PvpTournamentSlot {
  r1m1('8강 1경기', 1),
  r1m2('8강 2경기', 1),
  r1m3('8강 3경기', 1),
  r1m4('8강 4경기', 1),
  winnersSemi1('승자조 준결승 1', 2),
  winnersSemi2('승자조 준결승 2', 2),
  losersSemi1('패자조 준결승 1', 2),
  losersSemi2('패자조 준결승 2', 2),
  place1('1·2위전', 3),
  place3('3·4위전', 3),
  place5('5·6위전', 3),
  place7('7·8위전', 3);

  const PvpTournamentSlot(this.label, this.round);
  final String label;
  final int round;

  /// 순위결정전에서 이긴 쪽/진 쪽 순위.
  (int, int)? get places => switch (this) {
    place1 => (1, 2),
    place3 => (3, 4),
    place5 => (5, 6),
    place7 => (7, 8),
    _ => null,
  };
}

class PvpTournamentMatch {
  PvpTournamentMatch({required this.slot, required this.a, required this.b});

  final PvpTournamentSlot slot;
  final String a;
  final String b;
  String? winner;
  int scoreA = 0;
  int scoreB = 0;

  bool get done => winner != null;
  String? get loser => winner == null ? null : (winner == a ? b : a);
  bool involves(String id) => a == id || b == id;

  Map<String, Object?> toMap() => {
    'slot': slot.name,
    'a': a,
    'b': b,
    'winner': winner,
    'scoreA': scoreA,
    'scoreB': scoreB,
  };

  static PvpTournamentMatch fromMap(Map<Object?, Object?> m) {
    final x = PvpTournamentMatch(
      slot: PvpTournamentSlot.values.byName(m['slot'] as String),
      a: m['a'] as String,
      b: m['b'] as String,
    );
    x.winner = m['winner'] as String?;
    x.scoreA = (m['scoreA'] as num?)?.toInt() ?? 0;
    x.scoreB = (m['scoreB'] as num?)?.toInt() ?? 0;
    return x;
  }
}

class PvpTournament {
  PvpTournament._(this.players, this.seed);

  static const int size = 8;

  /// 8명을 [seed]로 섞어 8강 대진(2:2:2:2)을 만든다.
  factory PvpTournament.seeded(List<PvpTournamentPlayer> players, {required int seed}) {
    if (players.length != size) {
      throw ArgumentError('토너먼트는 정확히 $size명이 필요해요(지금 ${players.length}명).');
    }
    if (players.map((p) => p.id).toSet().length != size) {
      throw ArgumentError('같은 선수가 두 번 들어갔어요.');
    }
    final t = PvpTournament._(List.unmodifiable(players), seed);
    final order = [...players]..shuffle(math.Random(seed));
    const r1 = [PvpTournamentSlot.r1m1, PvpTournamentSlot.r1m2, PvpTournamentSlot.r1m3, PvpTournamentSlot.r1m4];
    for (var i = 0; i < 4; i++) {
      t._matches[r1[i]] = PvpTournamentMatch(slot: r1[i], a: order[i * 2].id, b: order[i * 2 + 1].id);
    }
    return t;
  }

  final List<PvpTournamentPlayer> players;
  final int seed;
  final Map<PvpTournamentSlot, PvpTournamentMatch> _matches = {};

  PvpTournamentPlayer player(String id) => players.firstWhere((p) => p.id == id);

  PvpTournamentMatch? match(PvpTournamentSlot slot) => _matches[slot];

  List<PvpTournamentMatch> matchesOf(int round) => [
    for (final s in PvpTournamentSlot.values)
      if (s.round == round && _matches[s] != null) _matches[s]!,
  ];

  bool roundDone(int round) {
    final ms = matchesOf(round);
    return ms.length == 4 && ms.every((m) => m.done);
  }

  /// 지금 진행 중인 라운드(1~3), 다 끝났으면 4.
  int get currentRound {
    for (var r = 1; r <= 3; r++) {
      if (!roundDone(r)) return r;
    }
    return 4;
  }

  bool get finished => currentRound == 4;

  /// [id] 선수의 아직 끝나지 않은 경기.
  PvpTournamentMatch? pendingMatchOf(String id) {
    for (final m in matchesOf(currentRound)) {
      if (!m.done && m.involves(id)) return m;
    }
    return null;
  }

  /// 경기 결과를 기록한다. 라운드가 다 끝나면 다음 라운드 대진을 만든다.
  void report(PvpTournamentSlot slot, {required String winner, int scoreA = 0, int scoreB = 0}) {
    final m = _matches[slot];
    if (m == null) throw StateError('${slot.label} 대진이 아직 없어요.');
    if (m.done) throw StateError('${slot.label}은 이미 끝났어요.');
    if (!m.involves(winner)) throw ArgumentError('$winner는 ${slot.label} 선수가 아니에요.');
    m
      ..winner = winner
      ..scoreA = scoreA
      ..scoreB = scoreB;
    _advance();
  }

  void _advance() {
    PvpTournamentMatch m(PvpTournamentSlot s) => _matches[s]!;
    void make(PvpTournamentSlot s, String a, String b) =>
        _matches.putIfAbsent(s, () => PvpTournamentMatch(slot: s, a: a, b: b));
    if (roundDone(1) && _matches[PvpTournamentSlot.winnersSemi1] == null) {
      final r1 = [
        PvpTournamentSlot.r1m1,
        PvpTournamentSlot.r1m2,
        PvpTournamentSlot.r1m3,
        PvpTournamentSlot.r1m4,
      ].map(m).toList();
      make(PvpTournamentSlot.winnersSemi1, r1[0].winner!, r1[1].winner!);
      make(PvpTournamentSlot.winnersSemi2, r1[2].winner!, r1[3].winner!);
      make(PvpTournamentSlot.losersSemi1, r1[0].loser!, r1[1].loser!);
      make(PvpTournamentSlot.losersSemi2, r1[2].loser!, r1[3].loser!);
    }
    if (roundDone(2) && _matches[PvpTournamentSlot.place1] == null) {
      final w1 = m(PvpTournamentSlot.winnersSemi1);
      final w2 = m(PvpTournamentSlot.winnersSemi2);
      final l1 = m(PvpTournamentSlot.losersSemi1);
      final l2 = m(PvpTournamentSlot.losersSemi2);
      make(PvpTournamentSlot.place1, w1.winner!, w2.winner!);
      make(PvpTournamentSlot.place3, w1.loser!, w2.loser!);
      make(PvpTournamentSlot.place5, l1.winner!, l2.winner!);
      make(PvpTournamentSlot.place7, l1.loser!, l2.loser!);
    }
  }

  /// 확정된 순위(id → 1~8). 3라운드 경기가 끝난 자리만 들어간다.
  Map<String, int> get placements {
    final out = <String, int>{};
    for (final s in [
      PvpTournamentSlot.place1,
      PvpTournamentSlot.place3,
      PvpTournamentSlot.place5,
      PvpTournamentSlot.place7,
    ]) {
      final mm = _matches[s];
      if (mm == null || !mm.done) continue;
      final (w, l) = s.places!;
      out[mm.winner!] = w;
      out[mm.loser!] = l;
    }
    return out;
  }

  /// 1위부터 8위까지(다 끝났을 때만 8명).
  List<PvpTournamentPlayer> get standings {
    final p = placements;
    final ids = p.keys.toList()..sort((a, b) => p[a]!.compareTo(p[b]!));
    return [for (final id in ids) player(id)];
  }

  /// 시간 종료 동점 같은 무승부는 토너먼트에서 최대 콤보 → 보낸 함정 → 시드 동전 순으로 가른다.
  static String tieBreak({
    required String a,
    required String b,
    required int comboA,
    required int comboB,
    required int sentA,
    required int sentB,
    required int seed,
  }) {
    if (comboA != comboB) return comboA > comboB ? a : b;
    if (sentA != sentB) return sentA > sentB ? a : b;
    return math.Random(seed).nextBool() ? a : b;
  }

  Map<String, Object?> toMap() => {
    'seed': seed,
    'players': [for (final p in players) p.toMap()],
    'matches': [for (final mm in _matches.values) mm.toMap()],
  };

  static PvpTournament fromMap(Map<Object?, Object?> m) {
    final t = PvpTournament._(
      List.unmodifiable([
        for (final p in (m['players'] as List)) PvpTournamentPlayer.fromMap(p as Map<Object?, Object?>),
      ]),
      (m['seed'] as num).toInt(),
    );
    for (final raw in (m['matches'] as List)) {
      final mm = PvpTournamentMatch.fromMap(raw as Map<Object?, Object?>);
      t._matches[mm.slot] = mm;
    }
    return t;
  }
}
