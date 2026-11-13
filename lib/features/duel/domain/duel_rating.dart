import 'dart:math';

import 'package:morpheusmath/features/duel/domain/duel_models.dart';

/// 학습대결 급수(레이팅).
///
/// - 처음 점수는 100점(10급)이다.
/// - 50점마다 한 단계씩 오른다: 100 10급, 150 9급 … 550 1급, 600 초단, 650 2단 … 1000 9단.
/// - 100점 밑은 10급, 1000점 위는 9단으로 고정한다. 점수는 0 밑으로 내려가지 않는다.
abstract final class DuelRating {
  static const int initial = 100;
  static const int step = 50;
  static const int minRating = 0;
  /// 인원별 1등 상승폭(=꼴찌 하락폭) = 8 + 인원. 2명 ±10 … 8명 ±16.
  static int maxDeltaFor(int players) => players < 2 ? 0 : 8 + players;

  static const List<String> gradeLabels = [
    '10급', '9급', '8급', '7급', '6급', '5급', '4급', '3급', '2급', '1급',
    '초단', '2단', '3단', '4단', '5단', '6단', '7단', '8단', '9단',
  ];

  static int gradeIndex(int rating) {
    if (rating <= initial) return 0;
    return ((rating - initial) ~/ step).clamp(0, gradeLabels.length - 1);
  }

  static String gradeLabel(int rating) => gradeLabels[gradeIndex(rating)];

  /// 등수별 점수 변화. 1등 +M, 꼴찌 −M(M = 8 + 인원), 그 사이는 고르게 나눠 반올림한다.
  ///
  /// | 인원 | 1등 | 2등 | 3등 | 4등 | 5등 | 6등 | 7등 | 8등 |
  /// | 2 | +10 | −10 |
  /// | 3 | +11 | 0 | −11 |
  /// | 4 | +12 | +4 | −4 | −12 |
  /// | 5 | +13 | +7 | 0 | −7 | −13 |
  /// | 6 | +14 | +8 | +3 | −3 | −8 | −14 |
  /// | 7 | +15 | +10 | +5 | 0 | −5 | −10 | −15 |
  /// | 8 | +16 | +11 | +7 | +2 | −2 | −7 | −11 | −16 |
  static int positionDelta(int position, int players) {
    if (players < 2) return 0;
    final m = maxDeltaFor(players);
    final p = position.clamp(1, players);
    return (m - 2 * m * (p - 1) / (players - 1)).round();
  }

  static int apply(int rating, int delta) => max(minRating, rating + delta);

  /// 끝난 판의 등수와 점수 변화.
  /// 정답 수가 많을수록, 같으면 빨리 낸 사람이 앞선다.
  /// 시간 안에 끝내지 못한 사람(기권)은 모두 꼴찌로 묶는다.
  /// 같은 등수로 묶인 사람들은 그 자리들의 점수 변화를 평균해 나눠 갖는다.
  static Map<String, DuelPlacement> placements(Iterable<DuelMember> live) {
    final all = live.toList();
    final n = all.length;
    final finishers = all.where((m) => !m.retired).toList()
      ..sort((a, b) {
        final byScore = b.correctCount.compareTo(a.correctCount);
        if (byScore != 0) return byScore;
        return a.elapsedMs.compareTo(b.elapsedMs);
      });
    final retired = all.where((m) => m.retired).toList();
    final groups = <List<DuelMember>>[];
    for (final m in finishers) {
      final last = groups.isEmpty ? null : groups.last.first;
      if (last != null &&
          last.correctCount == m.correctCount &&
          last.elapsedMs == m.elapsedMs) {
        groups.last.add(m);
      } else {
        groups.add([m]);
      }
    }
    if (retired.isNotEmpty) groups.add(retired);
    final out = <String, DuelPlacement>{};
    var position = 1;
    for (final g in groups) {
      var sum = 0;
      for (var k = 0; k < g.length; k++) {
        sum += positionDelta(position + k, n);
      }
      final delta = (sum / g.length).round();
      for (final m in g) {
        out[m.uid] = DuelPlacement(
          rank: position,
          players: n,
          delta: n < 2 ? 0 : delta,
          retired: m.retired,
        );
      }
      position += g.length;
    }
    return out;
  }
}

class DuelPlacement {
  const DuelPlacement({
    required this.rank,
    required this.players,
    required this.delta,
    this.retired = false,
  });

  final int rank;
  final int players;
  final int delta;
  final bool retired;
}

/// 한 판 기록.
class DuelMatchEntry {
  const DuelMatchEntry({
    required this.rank,
    required this.players,
    required this.correct,
    required this.total,
    required this.elapsedMs,
    required this.delta,
    this.retired = false,
    this.at,
  });

  final int rank;
  final int players;
  final int correct;
  final int total;
  final int elapsedMs;
  final int delta;
  final bool retired;
  final DateTime? at;

  double get accuracy => total <= 0 ? 0 : correct / total;

  /// 정답률이 높을수록, 같으면 등수가 높을수록, 같으면 빠를수록 좋은 기록이다.
  bool betterThan(DuelMatchEntry other) {
    final a = accuracy.compareTo(other.accuracy);
    if (a != 0) return a > 0;
    if (rank != other.rank) return rank < other.rank;
    return elapsedMs < other.elapsedMs;
  }

  Map<String, dynamic> toMap() => {
    'rank': rank,
    'players': players,
    'correct': correct,
    'total': total,
    'elapsedMs': elapsedMs,
    'delta': delta,
    if (retired) 'retired': true,
    if (at != null) 'at': at!.toIso8601String(),
  };

  static DuelMatchEntry? fromMap(dynamic raw) {
    if (raw is! Map) return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return DuelMatchEntry(
      rank: i('rank'),
      players: i('players'),
      correct: i('correct'),
      total: i('total'),
      elapsedMs: i('elapsedMs'),
      delta: i('delta'),
      retired: raw['retired'] == true,
      at: raw['at'] is String ? DateTime.tryParse(raw['at'] as String) : null,
    );
  }
}

/// users/{uid}.duelStats. 방에 들어갈 때 이 값을 자기 칸에 복사해 두어
/// 친구가 아닌 상대도 대기실에서 볼 수 있게 한다.
class DuelStats {
  const DuelStats({
    this.rating = DuelRating.initial,
    this.peakRating = DuelRating.initial,
    this.played = 0,
    this.best,
    this.recent = const [],
  });

  static const int recentLimit = 10;

  final int rating;
  final int peakRating;
  final int played;
  final DuelMatchEntry? best;

  /// 최근 판이 앞에 온다. 최대 10판.
  final List<DuelMatchEntry> recent;

  String get gradeLabel => DuelRating.gradeLabel(rating);
  String get peakGradeLabel => DuelRating.gradeLabel(peakRating);

  double? get recentAvgAccuracy => recent.isEmpty
      ? null
      : recent.map((e) => e.accuracy).reduce((a, b) => a + b) / recent.length;

  double? get recentAvgRank => recent.isEmpty
      ? null
      : recent.map((e) => e.rank).reduce((a, b) => a + b) / recent.length;

  double? get recentAvgCorrect => recent.isEmpty
      ? null
      : recent.map((e) => e.correct).reduce((a, b) => a + b) / recent.length;

  DuelStats record(DuelMatchEntry entry) {
    final next = DuelRating.apply(rating, entry.delta);
    final b = best;
    return DuelStats(
      rating: next,
      peakRating: max(peakRating, next),
      played: played + 1,
      best: b == null || entry.betterThan(b) ? entry : b,
      recent: [entry, ...recent].take(recentLimit).toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'rating': rating,
    'peakRating': peakRating,
    'played': played,
    if (best != null) 'best': best!.toMap(),
    'recent': [for (final e in recent) e.toMap()],
  };

  factory DuelStats.fromMap(dynamic raw) {
    if (raw is! Map) return const DuelStats();
    final rating = (raw['rating'] as num?)?.toInt() ?? DuelRating.initial;
    final recent = <DuelMatchEntry>[];
    final r = raw['recent'];
    if (r is List) {
      for (final e in r) {
        final entry = DuelMatchEntry.fromMap(e);
        if (entry != null) recent.add(entry);
      }
    }
    return DuelStats(
      rating: rating,
      peakRating: max(rating, (raw['peakRating'] as num?)?.toInt() ?? rating),
      played: (raw['played'] as num?)?.toInt() ?? 0,
      best: DuelMatchEntry.fromMap(raw['best']),
      recent: recent.take(recentLimit).toList(),
    );
  }
}