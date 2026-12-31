/// 대단원 평가(가로 맵 오른쪽 끝 노드): 난이도 하 · 중 · 상 중 하나를 골라 **정확히 20문제**를 푼다.
///
/// 심화 사다리([ElemAdvancedLadder])가 등록된 대단원이면 어디서나 같은 틀로 쓴다(초5 · 초6 공통).
/// - 하: 기본(Lv 1) 14 + 응용(Lv 2) 6
/// - 중: 기본 4 + 응용 8 + 심화(Lv 3) 8
/// - 상: 응용 4 + 심화 8 + 최상위(Lv 4) 8
/// - Lv 1 문항은 그 대단원 1순환 소단원의 기존 단계 생성기([ElemStage.gen])를 번갈아 쓰고,
///   Lv 2~4 문항은 사다리 생성기를 쓴다. 문항 글이 겹치지 않게 뽑는다.
/// - 기본 통과([ElemAdvanced.basicPassed])로 열린다(개발자 계정은 바로 열림). 하늘 별은 쓰지 않는다.
/// - 저장 id는 `<기준 트리id>/exam-low|mid|high`로 기존 진도 키와 겹치지 않는다.
/// - 첫 통과 보상: 중 별빛 결정 +1, 상 +2(내 학년 이상 정책 동일 적용 — `elem_advanced_rewards.dart`).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

enum ElemExamDifficulty {
  low('low', '하', '기본 중심 + 응용 조금', [(1, 14), (2, 6)], 0),
  mid('mid', '중', '응용 · 심화 중심', [(1, 4), (2, 8), (3, 8)], 1),
  high('high', '상', '심화 · 최상위 중심', [(2, 4), (3, 8), (4, 8)], 2);

  const ElemExamDifficulty(this.id, this.labelKo, this.descKo, this.parts, this.crystalReward);

  final String id;

  /// 하 · 중 · 상.
  final String labelKo;
  final String descKo;

  /// (레벨, 문항 수). 합은 늘 [ElemUnitExam.questionCount].
  final List<(int, int)> parts;

  /// 처음 통과하면 받는 별빛 결정.
  final int crystalReward;

  /// 「기본 14 · 응용 6」처럼 짧게.
  String get mixKo => [
        for (final (lv, n) in parts) '${ElemAdvancedLevel.of(lv)?.labelKo ?? 'Lv $lv'} $n',
      ].join(' · ');

  static ElemExamDifficulty? byId(String id) {
    for (final d in values) {
      if (d.id == id) return d;
    }
    return null;
  }
}

abstract final class ElemUnitExam {
  static const int questionCount = 20;
  static const String title = '대단원 평가';
  static const String idInfix = '/exam-';

  static String stageId(String treeId, ElemExamDifficulty d) => '$treeId$idInfix${d.id}';

  /// 대단원 평가 단계 id면 (트리 id, 난이도), 아니면 null.
  static (String, ElemExamDifficulty)? parseStageId(String id) {
    final at = id.lastIndexOf(idInfix);
    if (at <= 0) return null;
    final d = ElemExamDifficulty.byId(id.substring(at + idInfix.length));
    return d == null ? null : (id.substring(0, at), d);
  }

  /// 기본 통과로 열린다(개발자 계정은 바로).
  static bool unlocked(ElemUnit unit, bool Function(String stageId) passed, {bool admin = false}) =>
      admin || ElemAdvanced.basicPassed(unit, passed);

  /// 난이도 [d]의 20문항(쉬운 레벨부터, 같은 레벨 안은 섞어서).
  ///
  /// 중복 판정은 [ElemSessionDedup] 하나를 레벨 구간 전체에 같이 쓴다. 글 · 답 · 그림이 같은 문항은
  /// (오답 보기만 달라도) 다른 레벨 구간까지 통틀어 한 번만 넣는다.
  /// 생성기 가짓수가 모자라 못 채우면 같은 문항을 2번 · 3번째로 최소한만 되풀이하고,
  /// 그래도 모자랄 때만(상한 안에서) 문항 수 20을 지키려고 완전히 같은 문항도 허용한다.
  static List<ElemProblem> build(
    ElemUnit unit,
    ElemAdvancedLadder ladder,
    ElemExamDifficulty d,
    Random random,
  ) {
    final basics = [for (final t in unit.trees) ...t.stages];
    final dedup = ElemSessionDedup();
    final out = <ElemProblem>[];
    for (final (level, n) in d.parts) {
      final part = <ElemProblem>[];
      final step = level <= 1 ? null : _stepOrNearest(ladder, level);
      if (step == null && basics.isEmpty) continue;
      ElemProblem draw(int i) {
        if (step == null) {
          final s = basics[i % basics.length];
          return elemOrderChoices(s.gen(random, (i ~/ basics.length) % 10), choiceSeed: nextHardDbChoiceSeed());
        }
        return elemOrderChoices(step.gen(random, i % 10).problem, choiceSeed: nextHardDbChoiceSeed());
      }

      // 1단계: 학생 눈에 같은 문항이 없게.
      var i = 0;
      var tries = 0;
      while (part.length < n && tries < n * 200) {
        tries++;
        final p = draw(i++);
        if (dedup.tryAdd(p)) part.add(p);
      }
      // 2단계: 가짓수 부족. 같은 문항을 가장 적게 되풀이한다.
      for (var maxShown = 2; part.length < n && maxShown <= n; maxShown++) {
        final before = part.length;
        var t = 0;
        while (part.length < n && t < n * 40) {
          t++;
          final p = draw(i++);
          if (dedup.tryAdd(p, maxShown: maxShown)) part.add(p);
        }
        if (part.length == before) break;
      }
      // 3단계(최후): 문항 수 20을 지키려고 완전히 같은 문항도 허용한다.
      var fill = 0;
      while (part.length < n && fill < n * 50) {
        fill++;
        part.add(draw(i++));
      }
      part.shuffle(random);
      out.addAll(part);
    }
    return out;
  }
  static ElemAdvancedStep? _stepOrNearest(ElemAdvancedLadder ladder, int level) {
    for (var lv = level; lv >= 2; lv--) {
      final s = ladder.step(lv);
      if (s != null) return s;
    }
    return ladder.steps.isEmpty ? null : ladder.steps.first;
  }

  /// 평균 기준 시간: 섞인 레벨의 기준 시간을 문항 수로 가중 평균한다.
  static double secondsFor(ElemUnit unit, ElemAdvancedLadder ladder, ElemExamDifficulty d) {
    final basics = [for (final t in unit.trees) ...t.stages];
    final base = basics.isEmpty ? 20.0 : basics.map((s) => s.seconds).reduce((a, b) => a + b) / basics.length;
    var sum = 0.0;
    var n = 0;
    for (final (level, k) in d.parts) {
      final sec = level <= 1 ? base : (_stepOrNearest(ladder, level)?.seconds ?? base);
      sum += sec * k;
      n += k;
    }
    return n == 0 ? base : (sum / n).ceilToDouble();
  }

  /// 연습 화면에 그대로 넘길 한 단계짜리 트리(저장 id는 [stageId], 늘 20문항).
  static ElemTree treeFor(ElemUnit unit, ElemAdvancedLadder ladder, ElemTree base, ElemExamDifficulty d) {
    final id = stageId(base.id, d);
    return ElemTree(
      id: id,
      title: unit.title,
      cycle: base.cycle,
      achievementCodes: unit.achievementCodes,
      summary: '$title · 난이도 ${d.labelKo}',
      screens: const [],
      stages: [
        ElemExamStage(
          id: id,
          title: '$title · 난이도 ${d.labelKo}',
          seconds: secondsFor(unit, ladder, d),
          build: (random) => build(unit, ladder, d, random),
        ),
      ],
    );
  }
}

/// 문항 구성이 정해진 단계: [buildSet]이 레벨별 문항 수를 그대로 지켜 20문항을 만든다.
class ElemExamStage extends ElemStage {
  // id를 typeId에도 넘기므로 일반 매개변수로 둔다.
  // ignore: use_super_parameters
  ElemExamStage({
    required String id,
    required String title,
    required double seconds,
    required this.build,
  }) : super(
          id: id,
          title: title,
          seconds: seconds,
          kind: ElemStageKind.applied,
          typeId: id,
          gen: (random, index) {
            final xs = build(random);
            return xs[index % xs.length];
          },
          questionCount: ElemUnitExam.questionCount,
          passCorrect: 18,
        );

  final List<ElemProblem> Function(Random random) build;

  /// 문항 수 선택과 관계없이 늘 [ElemUnitExam.questionCount]문항.
  @override
  List<ElemProblem> buildSet(Random random, {int? count}) => build(random);
}
