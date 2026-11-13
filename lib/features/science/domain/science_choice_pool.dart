import 'dart:math';

import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 보기 풀의 후보 하나(정답 후보 또는 오답 후보).
class ScienceChoiceCandidate {
  const ScienceChoiceCandidate({
    required this.id,
    required this.text,
    required this.note,
    this.tag,
    this.conflictGroup,
    this.conflictsWith = const [],
  });

  /// 풀 안에서 고유한 id(예: `A1`, `D3`).
  final String id;

  /// 학생에게 보이는 보기 문장.
  final String text;

  /// 해설 조각. 정답 후보는 왜 맞는지, 오답 후보는 왜 아닌지 한 줄.
  final String note;

  /// 오답 후보의 오개념 태그(예: `질량과 혼동`). 오답 후보는 필수.
  final String? tag;

  /// 같은 그룹 id를 가진 후보끼리는 한 문항에 함께 나오지 않는다.
  final String? conflictGroup;

  /// 함께 나오면 안 되는 후보 id(한쪽에만 적어도 양쪽에 적용된다).
  final List<String> conflictsWith;

  bool conflictsWithCandidate(ScienceChoiceCandidate other) {
    if (other.id == id) return false;
    if (conflictsWith.contains(other.id) || other.conflictsWith.contains(id)) {
      return true;
    }
    return conflictGroup != null && conflictGroup == other.conflictGroup;
  }
}

/// 보기 풀 문항(개념 문제). 정답 후보 N개와 오답 후보 M개 중에서
/// 정답 1 + 오답 (보기 수 − 1)을 뽑고 순서를 섞어 SciencePredictItem을 만든다.
class ScienceChoicePool implements ScienceItemSource {
  const ScienceChoicePool({
    required this.slotId,
    required this.question,
    required this.corrects,
    required this.wrongs,
    this.choiceCount = 4,
    this.explainWrongCount = 2,
    this.explainAllWrong = false,
    this.tables = const [],
    this.whyPoints,
    this.imageAsset,
    this.sceneAsset,
  });

  /// 정답 후보 하한·오답 후보 하한·해설 길이 범위(품질 규칙).
  static const int minCorrects = 3;
  static const int minWrongs = 8;
  static const int minWhyLength = 40;
  static const int maxWhyLength = 130;

  /// [explainAllWrong]인 문항의 정답 설명·틀린 이유 한 줄 길이 범위.
  static const int minCorrectNoteLength = 20;
  static const int maxCorrectNoteLength = 130;
  static const int minReasonLength = 10;
  static const int maxReasonLength = 110;

  @override
  final String slotId;

  /// 질문 틀(stem).
  final String question;
  final List<ScienceChoiceCandidate> corrects;
  final List<ScienceChoiceCandidate> wrongs;

  @override
  final int choiceCount;

  /// 해설에 붙일 오답 해설 조각 수(뽑힌 오답 앞에서부터).
  final int explainWrongCount;

  /// true면 정답 설명([ScienceChoiceCandidate.note])만 해설로 두고,
  /// 틀린 보기마다 「틀린 이유」([SciencePredictItem.wrongReasons])를 따로 붙인다.
  /// 이때 오답 후보의 note가 그 보기가 틀린 이유 한두 문장이다.
  final bool explainAllWrong;

  /// 문제에 딸린 표. 문제 영역에 표로 그린다(지문에 글자로 넣지 않는다).
  final List<ScienceTheoryTable> tables;
  final String? whyPoints;
  final String? imageAsset;
  final String? sceneAsset;

  @override
  String get kindLabel => 'pool';

  /// 정답 후보 [correct]와 충돌하지 않는 오답 후보.
  List<ScienceChoiceCandidate> compatibleWrongs(ScienceChoiceCandidate correct) =>
      [
        for (final w in wrongs)
          if (!w.conflictsWithCandidate(correct)) w,
      ];

  /// 오답 [need]개를 서로 충돌 없이 뽑는다. 없으면 null.
  List<ScienceChoiceCandidate>? pickWrongs(
    ScienceChoiceCandidate correct,
    int need,
    Random random,
  ) {
    final pool = compatibleWrongs(correct)..shuffle(random);
    List<ScienceChoiceCandidate>? search(
      List<ScienceChoiceCandidate> chosen,
      int start,
    ) {
      if (chosen.length == need) return chosen;
      for (var i = start; i < pool.length; i++) {
        final next = pool[i];
        if (chosen.any(next.conflictsWithCandidate)) continue;
        final found = search([...chosen, next], i + 1);
        if (found != null) return found;
      }
      return null;
    }

    return search(const [], 0);
  }

  @override
  ScienceMaterializedItem materialize(Random random, {int? seed}) {
    final correct = corrects[random.nextInt(corrects.length)];
    final picked = pickWrongs(correct, choiceCount - 1, random);
    if (picked == null) {
      throw StateError('$slotId: ${correct.id}와 충돌 없이 오답 ${choiceCount - 1}개를 뽑을 수 없다');
    }
    final choices = [correct, ...picked]..shuffle(random);
    final why = explainAllWrong
        ? correct.note
        : [
            correct.note,
            for (final w in picked.take(explainWrongCount)) w.note,
          ].join(' ');
    final ids = [for (final w in picked) w.id]..sort();
    return ScienceMaterializedItem(
      item: SciencePredictItem(
        id: slotId,
        question: question,
        choices: [for (final c in choices) c.text],
        correctIndex: choices.indexOf(correct),
        why: why,
        whyPoints: whyPoints,
        imageAsset: imageAsset,
        sceneAsset: sceneAsset,
        tables: tables,
        wrongReasons: explainAllWrong
            ? [for (final c in choices) identical(c, correct) ? null : c.note]
            : null,
      ),
      signature: '${correct.id}|${ids.join(',')}',
      seed: seed,
    );
  }

  @override
  List<String> validate() {
    final problems = <String>[];
    void add(String message) => problems.add('$slotId: $message');

    if (question.trim().isEmpty) add('질문 틀이 비었다');
    if (choiceCount < 3 || choiceCount > 6) add('보기 수는 3~6이어야 한다($choiceCount)');
    if (corrects.length < minCorrects) {
      add('정답 후보 ${corrects.length}개 < 하한 $minCorrects');
    }
    if (wrongs.length < minWrongs) {
      add('오답 후보 ${wrongs.length}개 < 하한 $minWrongs');
    }
    final all = [...corrects, ...wrongs];
    final ids = <String>{};
    final texts = <String>{};
    for (final c in all) {
      if (c.id.trim().isEmpty) add('빈 후보 id');
      if (!ids.add(c.id)) add('후보 id 중복 ${c.id}');
      if (c.text.trim().isEmpty) add('${c.id} 보기 문장이 비었다');
      if (!texts.add(c.text.trim())) add('보기 문장 중복 「${c.text}」');
      if (c.note.trim().isEmpty) add('${c.id} 해설 조각이 비었다');
    }
    for (final w in wrongs) {
      if (w.tag == null || w.tag!.trim().isEmpty) add('${w.id} 오개념 태그가 없다');
    }
    for (final c in all) {
      for (final other in c.conflictsWith) {
        if (!ids.contains(other)) add('${c.id}의 충돌 대상 $other 이(가) 풀에 없다');
      }
    }
    // 정답 후보마다 충돌 없는 오답 조합이 있어야 한다.
    final feasible = Random(1);
    for (final c in corrects) {
      if (pickWrongs(c, choiceCount - 1, feasible) == null) {
        add('${c.id}와 충돌 없이 오답 ${choiceCount - 1}개를 뽑을 수 없다');
      }
    }
    if (explainAllWrong) {
      // 정답 설명은 따로, 틀린 이유는 보기마다 한 줄씩 붙는다.
      for (final c in corrects) {
        final n = c.note.trim().length;
        if (n < minCorrectNoteLength || n > maxCorrectNoteLength) {
          add('${c.id} 정답 설명 길이 $n (범위 $minCorrectNoteLength~$maxCorrectNoteLength)');
        }
      }
      for (final w in wrongs) {
        final n = w.note.trim().length;
        if (n < minReasonLength || n > maxReasonLength) {
          add('${w.id} 틀린 이유 길이 $n (범위 $minReasonLength~$maxReasonLength)');
        }
      }
      return problems;
    }
    // 해설 조각 결합 길이(정답 조각 + 오답 조각 explainWrongCount개).
    if (corrects.isNotEmpty && wrongs.length >= explainWrongCount) {
      final cLens = [for (final c in corrects) c.note.length]..sort();
      final wLens = [for (final w in wrongs) w.note.length]..sort();
      final minLen = cLens.first +
          wLens.take(explainWrongCount).fold<int>(0, (a, b) => a + b) +
          explainWrongCount;
      final maxLen = cLens.last +
          wLens.reversed.take(explainWrongCount).fold<int>(0, (a, b) => a + b) +
          explainWrongCount;
      if (minLen < minWhyLength) add('해설 결합 길이가 $minWhyLength자보다 짧아질 수 있다($minLen)');
      if (maxLen > maxWhyLength) add('해설 결합 길이가 $maxWhyLength자를 넘을 수 있다($maxLen)');
    }
    return problems;
  }
}
