/// 한 세션 문항 뽑기 규칙.
///
/// - 같은 세션 안에서 같은 문항(id·문장)은 다시 나오지 않는다.
/// - O/X 정답 비율은 40~60%로 맞추고, OXOX·XOXO처럼 번갈아 나오는
///   순서와 같은 답 3번 연속은 피한다.
/// - 객관식 보기는 매번 섞는다(분류 바구니는 자리를 고정한다).
library;

import 'dart:math';

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

class ElemScienceSession {
  ElemScienceSession._();

  static List<ElemScienceProblem> build(ElemScienceTree tree, {Random? random}) {
    final rnd = random ?? Random();
    final ox = tree.pool.where((p) => p.isOx).toList();
    final others = tree.pool.where((p) => !p.isOx).toList();
    final trues = ox.where((p) => p.oxTrue == true).toList()..shuffle(rnd);
    final falses = ox.where((p) => p.oxTrue == false).toList()..shuffle(rnd);
    final oxCount = min(tree.oxPerSession, ox.length);
    var t = (oxCount / 2).round();
    var f = oxCount - t;
    if (t > trues.length) {
      t = trues.length;
      f = oxCount - t;
    }
    if (f > falses.length) {
      f = falses.length;
      t = min(trues.length, oxCount - f);
    }
    final pickedOx = [...trues.take(t), ...falses.take(f)];
    others.shuffle(rnd);
    final pickedOther = others.take(tree.otherPerSession).toList();

    var order = [...pickedOx, ...pickedOther];
    for (var tries = 0; tries < 200; tries++) {
      order.shuffle(rnd);
      if (oxPatternOk(order)) break;
    }
    final seen = <String>{};
    final out = <ElemScienceProblem>[];
    for (final p in order) {
      if (!seen.add(p.id) || !seen.add('prompt:${p.prompt}')) continue;
      out.add(p.kind == ElemSciKind.choice ? shuffleChoices(p, rnd) : p);
    }
    return out;
  }

  static ElemScienceProblem shuffleChoices(ElemScienceProblem p, Random rnd) {
    final idx = List<int>.generate(p.choices.length, (i) => i)..shuffle(rnd);
    return p.withChoices(
      [for (final i in idx) p.choices[i]],
      idx.indexOf(p.answer),
    );
  }

  /// O/X 답 순서가 완전히 번갈아 나오거나 3번 연속 같으면 false.
  static bool oxPatternOk(List<ElemScienceProblem> order) {
    final seq = [
      for (final p in order)
        if (p.isOx) p.oxTrue!,
    ];
    if (seq.length >= 4) {
      var alternating = true;
      for (var i = 1; i < seq.length; i++) {
        if (seq[i] == seq[i - 1]) alternating = false;
      }
      if (alternating) return false;
    }
    for (var i = 2; i < seq.length; i++) {
      if (seq[i] == seq[i - 1] && seq[i] == seq[i - 2]) return false;
    }
    return true;
  }

  /// 미니게임 판 고르기(중복 없이, 보기 순서도 섞는다).
  static List<ElemSciGameRound> gameRounds(
    ElemScienceMiniGame game, {
    Random? random,
  }) {
    final rnd = random ?? Random();
    final rounds = [...game.rounds]..shuffle(rnd);
    final picked = _balancedPick(game, rounds, rnd);
    if (game.balanceAnswers && picked.isNotEmpty && picked.every((r) => r.options != null)) {
      return _placeBalanced(picked, rnd);
    }
    return [
      for (final r in picked)
        if (r.options == null)
          r
        else
          _shuffleRound(r, rnd),
    ];
  }

  /// [n]판을 보기 [k]개에 고르게 나눈 정답 번호 목록(같은 번호 3번 연속 없음).
  static List<int> _balancedSlots(int n, int k, Random rnd) {
    final want = List<int>.filled(k, n ~/ k);
    final order = List<int>.generate(k, (i) => i)..shuffle(rnd);
    for (var i = 0; i < n - (n ~/ k) * k; i++) {
      want[order[i]]++;
    }
    final slots = [for (var a = 0; a < k; a++) ...List<int>.filled(want[a], a)];
    for (var tries = 0; tries < 200; tries++) {
      slots.shuffle(rnd);
      if (!_hasRun3(slots)) break;
    }
    return slots;
  }

  static bool _hasRun3(List<int> seq) {
    for (var i = 2; i < seq.length; i++) {
      if (seq[i] == seq[i - 1] && seq[i] == seq[i - 2]) return true;
    }
    return false;
  }

  /// 판마다 보기가 다른 게임: 정답 자리를 고르게 정해 두고 나머지 보기는 섞는다.
  static List<ElemSciGameRound> _placeBalanced(List<ElemSciGameRound> picked, Random rnd) {
    final k = picked.map((r) => r.options!.length).reduce(min);
    final slots = _balancedSlots(picked.length, k, rnd);
    return [
      for (var i = 0; i < picked.length; i++) _placeAnswer(picked[i], slots[i], rnd),
    ];
  }

  static ElemSciGameRound _placeAnswer(ElemSciGameRound r, int target, Random rnd) {
    final opts = r.options!;
    final others = [
      for (var i = 0; i < opts.length; i++)
        if (i != r.answer) opts[i],
    ]..shuffle(rnd);
    final next = [...others]..insert(target, opts[r.answer]);
    return ElemSciGameRound(
      id: r.id,
      emoji: r.emoji,
      label: r.label,
      prompt: r.prompt,
      answer: target,
      why: r.why,
      options: next,
      target: r.target,
    );
  }

  /// 보기가 둘인 분류형 게임(생물·무생물, 뜰까·가라앉을까, 낮·밤)은 두 답이 고르게
  /// 섞이고 같은 답이 3번 이어지지 않게 고른다. 그 밖의 게임은 섞은 순서 그대로 뽑는다.
  static List<ElemSciGameRound> _balancedPick(
    ElemScienceMiniGame game,
    List<ElemSciGameRound> shuffled,
    Random rnd,
  ) {
    final n = game.roundsPerPlay;
    final commonOnly = game.rounds.every((r) => r.options == null);
    final twoWay = game.options.length == 2 && commonOnly;
    if (!twoWay && game.balanceAnswers && commonOnly && game.options.length > 2) {
      return _balancedPickK(game, shuffled, rnd);
    }
    if (!twoWay) return shuffled.take(n).toList();
    final first = shuffled.where((r) => r.answer == 0).toList();
    final second = shuffled.where((r) => r.answer == 1).toList();
    final extraFirst = rnd.nextBool();
    var nFirst = extraFirst ? (n + 1) ~/ 2 : n ~/ 2;
    var nSecond = n - nFirst;
    if (nFirst > first.length) {
      nFirst = first.length;
      nSecond = n - nFirst;
    }
    if (nSecond > second.length) {
      nSecond = second.length;
      nFirst = n - nSecond;
    }
    final picked = [...first.take(nFirst), ...second.take(nSecond)];
    for (var tries = 0; tries < 200; tries++) {
      picked.shuffle(rnd);
      var run = true;
      for (var i = 2; i < picked.length; i++) {
        if (picked[i].answer == picked[i - 1].answer && picked[i].answer == picked[i - 2].answer) run = false;
      }
      if (run) break;
    }
    return picked;
  }

  /// 공통 보기가 셋 이상인 분류형(얼음·물·수증기, 땅 위·땅속·물속 등):
  /// 답마다 판 수를 고르게(차이 1 이하) 나누고 같은 답 3번 연속을 피한다.
  static List<ElemSciGameRound> _balancedPickK(
    ElemScienceMiniGame game,
    List<ElemSciGameRound> shuffled,
    Random rnd,
  ) {
    final n = min(game.roundsPerPlay, shuffled.length);
    final k = game.options.length;
    final buckets = [
      for (var a = 0; a < k; a++) shuffled.where((r) => r.answer == a).toList(),
    ];
    final want = List<int>.filled(k, n ~/ k);
    final order = List<int>.generate(k, (i) => i)..shuffle(rnd);
    for (var i = 0; i < n - (n ~/ k) * k; i++) {
      want[order[i]]++;
    }
    var deficit = 0;
    for (var a = 0; a < k; a++) {
      if (want[a] > buckets[a].length) {
        deficit += want[a] - buckets[a].length;
        want[a] = buckets[a].length;
      }
    }
    for (final a in order) {
      while (deficit > 0 && want[a] < buckets[a].length) {
        want[a]++;
        deficit--;
      }
    }
    final picked = [for (var a = 0; a < k; a++) ...buckets[a].take(want[a])];
    for (var tries = 0; tries < 200; tries++) {
      picked.shuffle(rnd);
      if (!_hasRun3([for (final r in picked) r.answer])) break;
    }
    return picked;
  }

  static ElemSciGameRound _shuffleRound(ElemSciGameRound r, Random rnd) {
    final idx = List<int>.generate(r.options!.length, (i) => i)..shuffle(rnd);
    return ElemSciGameRound(
      id: r.id,
      emoji: r.emoji,
      label: r.label,
      prompt: r.prompt,
      answer: idx.indexOf(r.answer),
      why: r.why,
      options: [for (final i in idx) r.options![i]],
      target: r.target,
    );
  }

  /// 별 개수: 90% 이상 3개, 70% 이상 2개, 그 밖에 하나라도 맞히면 1개.
  static int starsFor(int correct, int total) {
    if (total <= 0) return 0;
    final rate = correct / total;
    if (rate >= 0.9) return 3;
    if (rate >= 0.7) return 2;
    if (correct > 0) return 1;
    return 0;
  }
}
