// 고3 「확률과 통계」 통계 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 grade 12 · 심화 사다리 Lv 2~5 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~5(응용 · 심화 Lv1 · 심화 Lv2 · 최상위)에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 거듭제곱은 위첨자, 분수는 {a/b}, 조사(소수 포함) / 음수 기호 / 내부 코드 없음, 표준정규분포표 그림의 값
// - 읽어 주기(엑스 바 · 시그마 · 기댓값 · 분산 · 절댓값)
//   (모든 문항의 수학 검산은 H3_STAT_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_stat_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

/// 숫자 끝소리 받침(0·1·3·6·7·8, 10의 배수는 「십」).
bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

/// 중괄호 묶음(분수 · 근호 · 로그 밑 · 식 지수)을 안쪽부터 모두 지운 뒤 /가 남아 있으면 안 된다.
String _stripFrac(String t) {
  var s = t;
  while (true) {
    final n = s.replaceAll(RegExp(r'\{[^{}]*\}'), '');
    if (n == s) return s;
    s = n;
  }
}

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  final b = RegExp(r'^확률변수 X가 이항분포 B\((\d+), \{(\d+)/(\d+)\}\)[을를] 따를 때, (E|σ)\(X\)의 값은\?$').firstMatch(s);
  if (b != null && p.choices == null) {
    final n = int.parse(b.group(1)!), a = int.parse(b.group(2)!), d = int.parse(b.group(3)!);
    if (b.group(4) == 'E') {
      expect(int.parse(p.answer) * d, n * a, reason: s);
    } else {
      final v = int.parse(p.answer);
      expect(v * v * d * d, n * a * (d - a), reason: s);
    }
    return '이항분포';
  }
  final m = RegExp(r'신뢰도 (95|99)%로 추정할 때, 신뢰구간의 길이가 (\d+) 이하가 되도록 하는 자연수 n의 최솟값은\?').firstMatch(s);
  final sg = RegExp(r'^모표준편차가 (\d+)인').firstMatch(s);
  if (m != null && sg != null && p.choices == null) {
    final k = m.group(1) == '95' ? 196 : 258, len = int.parse(m.group(2)!), sig = int.parse(sg.group(1)!);
    var n = 1;
    while ((2 * k * sig) * (2 * k * sig) > (100 * len) * (100 * len) * n) {
      n++;
    }
    expect(p.answer, '$n', reason: s);
    return '표본의 크기';
  }
  return null;
}

final _innerCode = RegExp(r'H3-|h3-|고3-통계|[A-Z]{2,}-\d');

void _checkText(String t, String where) {
  expect(t.replaceAll('^{', '').contains('^'), isFalse, reason: '$where: ^는 쓰지 않고 위첨자로: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(t.contains('풀이: 풀이'), isFalse, reason: where);
  expect(t.contains('함의'), isFalse, reason: '$where: 교과서 용어만: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(t.contains('+ −'), isFalse, reason: '$where: + − 겹침: $t');
  expect(t.contains('− −'), isFalse, reason: '$where: − − 겹침: $t');
  expect(RegExp(r'[0-9]\*\*|x\^').hasMatch(t), isFalse, reason: '$where: 거듭제곱은 위첨자: $t');
  expect(t.contains('ᵠ'), isFalse, reason: where);
  for (final m in RegExp(r'(\d)\)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) {
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      _ => bat ? '이' : '가',
    };
    expect(j, want, reason: '$where: ${m.group(0)} (괄호 뒤 받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9\-−/{])(\d+\.\d+)(이에요|예요|은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) {
      '이에요' || '예요' => bat ? '이에요' : '예요',
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      _ => bat ? '이' : '가',
    };
    expect(j, want, reason: '$where: ${m.group(0)} (소수 받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(이에요|예요)').allMatches(t)) {
    final want = _digitBatchim(m.group(1)!) ? '이에요' : '예요';
    expect(m.group(2), want, reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) {
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      _ => bat ? '이' : '가',
    };
    expect(j, want, reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
}

void _checkShape(ElemProblem p, String where) {
  for (final t in [p.prompt, p.answer, p.explanation, ...?p.choices]) {
    _checkText(t, where);
  }
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.answer.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  final c = p.choices;
  if (c == null) {
    expect(int.tryParse(p.answer), isNotNull, reason: '$where: 단답은 정수 키패드 입력: ${p.prompt} → ${p.answer}');
    expect(int.parse(p.answer), greaterThanOrEqualTo(0), reason: where);
    return;
  }
  expect(c.toSet().length, c.length, reason: '$where: 보기 중복 ${p.prompt} $c');
  expect(c.where((e) => e == p.answer).length, 1, reason: '$where: 정답이 보기에 정확히 한 번 ${p.prompt} $c / ${p.answer}');
  if (p.ox) {
    expect(c, ElemProblem.oxChoices, reason: where);
    expect(c, contains('잘 모르겠다'), reason: where);
    expect(p.answer == ElemProblem.oxO || p.answer == ElemProblem.oxX, isTrue, reason: where);
    expect(RegExp(r'다\.( \(단, [^()]*(\([^()]*\)[^()]*)*\))?$').hasMatch(p.prompt.trimRight()), isTrue, reason: '$where: O/X 문장은 ~다.: ${p.prompt}');
  } else {
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
    if (RegExp(r'^−?\{\d+/\d+\}$').hasMatch(p.answer)) {
      expect(p.prompt.contains('기약분수') || p.prompt.contains('ㄱ.'), isTrue, reason: '$where: 분수 정답 표기 안내: ${p.prompt}');
    }
  }
}

/// 한 세트 안에서 같은 문제(문장 + 그림)가 두 번 나오면 안 된다.
void _noDuplicateStem(List<ElemProblem> set, String where) {
  final stems = [for (final p in set) '${p.prompt}#${elemFigureKey(p.figure)}'];
  expect(stems.toSet().length, stems.length, reason: '$where: 같은 문제가 두 번 나옴');
}

Map<String, Object?> _json(ElemProblem p, String stage, int seed) => {
      'stage': stage,
      'seed': seed,
      'prompt': p.prompt,
      'answer': p.answer,
      'choices': p.choices,
      'ox': p.ox,
      'explanation': p.explanation,
      'figure': elemFigureKey(p.figure),
    };

Future<void> _pump(WidgetTester tester, String s) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 700,
          child: elemMathText(s, key: const ValueKey('para'), style: const TextStyle(fontSize: 24, color: Colors.black, height: 1.4)),
        ),
      ),
    ),
  ));
  await tester.pump();
}

/// 화면에 그려진 모든 글(RichText 평문)을 모은다.
String _shown(WidgetTester tester) => [for (final w in tester.widgetList<RichText>(find.byType(RichText))) w.text.toPlainText()].join('|');

/// 표준정규분포표 그림이 있으면 값이 표(0.1915 · 0.3413 · 0.4332 · 0.4772 · 0.4938 · 0.4987)와 같고,
/// 문제가 쓰는 표준화 값은 그림이 담고 있어야 한다(설명의 「P(0 ≤ Z ≤ z) = …」 꼴).
void _checkTable(ElemProblem p, String where) {
  final f = p.figure;
  if (f is! ElemTableFigure || f.header.first != 'z') return;
  const want = {'0.5': '0.1915', '1.0': '0.3413', '1.5': '0.4332', '2.0': '0.4772', '2.5': '0.4938', '3.0': '0.4987'};
  for (var i = 1; i < f.header.length; i++) {
    expect(f.rows.single[i], want[f.header[i]], reason: '$where: 표 값 ${f.header[i]}');
  }
}

void main() {
  group('등록', () {
    test('단원 · 고3 코스(grade 12) · 사다리 Lv 2~5 · 선수 단원', () {
      expect(unitH3Stat.id, 'h3-stat');
      expect(unitH3Stat.grade, 12);
      expect(unitH3Stat.term, 2);
      expect(unitH3Stat.title, '통계');
      expect(unitH3Stat.achievementCodes, ['12확통03-01', '12확통03-02', '12확통03-03', '12확통03-04', '12확통03-05', '12확통03-06']);
      expect(ElemCourses.forGrade(12), same(high3Course));
      expect(high3Course.grade, 12);
      expect(high3Course.units.map((u) => u.id), contains('h3-stat'));
      expect(high3Course.units.lastWhere((u) => !const {'h3-seqlim', 'h3-diff2', 'h3-integ2', 'h3-conic', 'h3-vec', 'h3-space'}.contains(u.id)).id, 'h3-stat', reason: '경우의 수 · 확률 뒤에 통계');
      expect(ElemCourses.highGrades, contains(12));
      expect(elemCourseTitle(12), '고3 수학');
      for (final t in unitH3Stat.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h3-stat');
      expect(ladder, same(h3StatLadder));
      expect(ElemAdvancedRegistry.forTree('고3-통계-01'), same(h3StatLadder));
      expect(ladder!.levels, [1, 2, 3, 4, 5]);
      expect(ladder.steps.last.level, ElemAdvancedLevel.challenge);
      expect(ladder.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2', '최상위']);
      expect(ladder.steps.map((s) => s.seconds), [80, 100, 120, 150]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h3StatLadder));
      // h3-prob(2단원 확률) 패키지를 함께 반영했다면 맨 앞에 'h3-prob'가 붙는다.
      final pre = ElemPrereqMap.lowerUnits['h3-stat']!;
      expect(pre.where((id) => id != 'h3-prob'), ['m3-stat', 'm2-prob', 'h2-integ']);
      expect(ElemPrereqMap.lowerOf('h3-stat').length, pre.length, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('통계 단원 문항', () {
    final checked = <String, int>{};
    var total = 0;

    void runStage(ElemStage stage, String where, {int seeds = 12}) {
      for (var seed = 0; seed < seeds; seed++) {
        final set = stage.buildSet(Random(seed));
        expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
        _noDuplicateStem(set, '$where seed $seed');
        for (final p in set) {
          total++;
          _checkShape(p, where);
          _checkTable(p, where);
          final kind = _recheck(p);
          if (kind != null) checked[kind] = (checked[kind] ?? 0) + 1;
        }
      }
      final big = stage.buildSet(Random(99), count: 30);
      expect(big.length, 30, reason: '$where: 30문항 회');
      _noDuplicateStem(big, '$where 30');
    }

    test('소단원 5개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH3Stat.trees.map((t) => t.id), ['고3-통계-01', '고3-통계-02', '고3-통계-03', '고3-통계-04', '고3-통계-05']);
      expect(unitH3Stat.trees.map((t) => t.title), ['이산확률변수와 기댓값 · 분산', '이항분포', '연속확률변수와 정규분포', '이항분포와 정규분포의 관계', '통계적 추정']);
      expect(unitH3Stat.applied.id, '고3-통계-응용');
      expect(unitH3Stat.applied.stages.length, 5, reason: '응용 5유형');
      for (final t in unitH3Stat.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음 · 원고 글 모양 · docs와 assets 원고가 같음', () {
      for (final t in unitH3Stat.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final file = File('docs/elementary_concepts/h3-stat.md');
      final asset = File('assets/elementary_concepts/h3-stat.md');
      if (asset.existsSync()) expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
      final md = file.readAsLinesSync();
      var unsure = 0, careful = 0;
      for (final line in md) {
        if (line.startsWith('반응 잘 모르겠다:')) unsure++;
        if (line.startsWith('호롱: 조심!')) careful++;
        if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
        expect(line.replaceAll('^{', '').contains('^'), isFalse, reason: line);
        expect(_stripFrac(line).contains('/'), isFalse, reason: line);
        expect(line.contains('함의'), isFalse, reason: line);
        expect(_innerCode.hasMatch(line), isFalse, reason: line);
        expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(line), isFalse, reason: line);
        expect(line.startsWith('주의:'), isFalse, reason: '원고의 「조심할 점」은 화면에 보이는 「호롱: 조심!」 줄로: $line');
      }
      expect(unsure, greaterThanOrEqualTo(5), reason: '원고 O/X 물음마다 「잘 모르겠다」 반응');
      expect(careful, 30, reason: 'Step마다 조심할 점');
      expect(md.where((l) => l.startsWith('## 인트로')).length, 5, reason: '트리마다 인트로');
      expect(md.where((l) => l.startsWith('## Step ')).length, 30, reason: '트리마다 6 Step');
    });

    test('심화 요령 원고에도 「주의:」 줄이 없고 글 모양이 같다', () {
      for (final step in h3StatLadder.steps) {
        for (final line in step.guideSource.split('\n')) {
          expect(line.startsWith('주의:'), isFalse, reason: line);
          if (line.startsWith('@') || line.startsWith('#')) continue;
          _checkText(line, 'Lv ${step.level.number} 요령');
        }
      }
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH3Stat.trees) {
        final set = t.stages.first.buildSet(Random(5), count: 20);
        expect(set.any((p) => p.ox && p.choices!.contains(ElemProblem.oxUnsure)), isTrue, reason: t.id);
        expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
        var o = 0, ox = 0;
        for (var seed = 0; seed < 40; seed++) {
          for (final p in t.stages.first.buildSet(Random(seed), count: 20)) {
            if (!p.ox) continue;
            ox++;
            if (p.answer == ElemProblem.oxO) o++;
          }
        }
        final ratio = o / ox;
        expect(ratio, inInclusiveRange(0.4, 0.6), reason: '${t.id} O 비율 $ratio');
      }
    });

    test('심화 Lv 2 · 3 · 4 · 5: 합답형 · 풀이 비교 · 발상 트리거 포함', () {
      final base = unitH3Stat.trees.first;
      for (final step in h3StatLadder.steps) {
        final tree = ElemAdvanced.treeFor(base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
        expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: 'Lv ${step.level.number} 풀이 비교');
        expect(set.every((p) => p.explanation.contains('발상 트리거')), isTrue, reason: 'Lv ${step.level.number} 발상 트리거');
      }
    });

    test('최상위: 대칭성 확률 비교 · 두 정규분포 표준화 · 신뢰구간 길이와 표본의 크기 · 두 풀이 비교가 모두 나온다', () {
      final top = ElemAdvanced.treeFor(unitH3Stat.trees.first, h3StatLadder.steps.last).stages.single;
      final ps = [for (var seed = 0; seed < 6; seed++) ...top.buildSet(Random(seed), count: 30)];
      final prompts = ps.map((p) => p.prompt).toList();
      expect(prompts.any((s) => s.contains('(가) f(') && s.contains('(나) P(')), isTrue, reason: '대칭성 확률 비교');
      expect(prompts.any((s) => s.contains('두 확률변수 X, Y가 각각 정규분포') && !s.contains('ㄱ.')), isTrue, reason: '두 정규분포 표준화');
      expect(prompts.any((s) => s.contains('신뢰구간의 길이가') && s.contains('n의 최솟값은?')), isTrue, reason: '표본의 크기');
      expect(prompts.any((s) => s.contains('풀이 1') && s.contains('n의 최솟값')), isTrue, reason: '표본의 크기 두 풀이');
      expect(prompts.any((s) => s.contains('ㄱ.') && s.contains('Y')), isTrue, reason: '두 정규분포 ㄱ·ㄴ·ㄷ');
      expect(ps.where((p) => p.figure is ElemTableFigure).length, greaterThan(0), reason: '표준정규분포표');
      final lv4 = ElemAdvanced.treeFor(unitH3Stat.trees.first, h3StatLadder.steps[2]).stages.single.buildSet(Random(2), count: 30);
      expect(lv4.any((p) => p.prompt.contains('신뢰도 99%의 신뢰구간의 길이는?')), isTrue, reason: '표본의 크기 · 신뢰도가 바뀐 길이');
    });

    test('풀이 비교: 틀린 풀이가 낸 값은 정답과 다르다(모호한 보기 없음)', () {
      final base = unitH3Stat.trees.first;
      for (final step in h3StatLadder.steps) {
        final stage = ElemAdvanced.treeFor(base, step).stages.single;
        for (var seed = 0; seed < 10; seed++) {
          for (final p in stage.buildSet(Random(seed), count: 30).where((p) => p.prompt.contains('풀이 1'))) {
            final ans = RegExp(r'답은 (−?[\d.]+?)(이에요|예요)').firstMatch(p.explanation)!.group(1)!;
            final lines = p.prompt.split('\n').where((l) => l.startsWith('풀이 ')).toList();
            expect(lines.length, 2, reason: p.prompt);
            for (final l in lines) {
              final last = RegExp(r'(−?[\d.]+)이다\.$').firstMatch(l)!.group(1)!;
              final ok = p.answer == '두 풀이 모두 옳다.' || (p.answer == '풀이 1만 옳다.' && l.startsWith('풀이 1')) || (p.answer == '풀이 2만 옳다.' && l.startsWith('풀이 2'));
              expect(last == ans, ok, reason: '${p.answer}\n$l\n답 $ans');
            }
          }
        }
      }
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH3Stat.trees.first;
      for (final step in h3StatLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH3Stat, h3StatLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          _noDuplicateStem(set, 'exam-${d.name}');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _checkTable(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    test('검산용 문항 내보내기(H3_STAT_DUMP가 있을 때만)', () {
      final path = Platform.environment['H3_STAT_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H3_STAT_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH3Stat.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH3Stat.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h3StatLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
      ];
      for (final (name, s) in stages) {
        for (var seed = 0; seed < seeds; seed++) {
          try {
            for (final p in s.buildSet(Random(seed), count: 30)) {
              out.add(_json(p, name, seed));
            }
          } catch (e) {
            out.add({'stage': name, 'seed': seed, 'error': '$e'});
          }
        }
      }
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 10; seed++) {
          for (final p in ElemUnitExam.build(unitH3Stat, h3StatLadder, d, Random(seed))) {
            out.add(_json(p, 'exam-${d.name}', seed));
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(2), reason: '$checked');
    });
  });

  group('표기 · 읽어 주기 · 그림', () {
    testWidgets('화면: 위첨자 · 쌓은 분수 · 표본평균 기호', (tester) async {
      await _pump(tester, 'V(X̄) = {σ²/n}이고 N(50, 4²)을 따른다.');
      final shown = _shown(tester);
      expect(shown.contains('{'), isFalse, reason: shown);
      expect(shown.contains('X\u0304'), isTrue, reason: shown);
      expect(tester.takeException(), isNull);
    });

    test('도구: 표준정규분포표 · 수 표기 · 조사', () {
      expect(phi(10), 3413);
      expect(cdf(-15), 668);
      expect(pGe(20), 228);
      expect(pBetween(-10, 20), 8185);
      expect(d4(228), '0.0228');
      expect(d4(8185), '0.8185');
      expect(d2(392), '3.92');
      expect(d2(5000), '50');
      expect(zT(15), '1.5');
      expect(zT(-5), '−0.5');
      expect(zT(20), '2');
      expect(nT(50, 4), 'N(50, 4²)');
      expect(nT(0, 1), 'N(0, 1)');
      expect(bT(10, const Fr.c(1, 2)), 'B(10, {1/2})');
      expect(seul(bT(10, const Fr.c(1, 2))), 'B(10, {1/2})을');
      expect(seul(bT(9, const Fr.c(2, 3))), 'B(9, {2/3})를');
      expect(syo('0.3413'), '0.3413이에요');
      expect(syo('0.0228'), '0.0228이에요');
      expect(syo('0.95'), '0.95예요');
      expect(seul('0.1587'), '0.1587을');
      expect(syo('3.92'), '3.92예요');
      expect(sen('σ'), 'σ는');
      expect(sga('m'), 'm이');
      expect(linT(-2, 3), '−2X + 3');
      expect(binom(10, 3), 120);
      expect(isqrt(49), 7);
      final d = (const [0, 1, 2], const [Fr.c(1, 4), Fr.c(1, 2), Fr.c(1, 4)]);
      expect(distE(d).text, '1');
      expect(distV(d).text, '{1/2}');
    });

    test('표준정규분포표 그림: 4칸 · 표의 값 · 머리글', () {
      final f = normTable([15, 5]);
      expect(f.header.first, 'z');
      expect(f.header.length, 5);
      expect(f.header, containsAll(['0.5', '1.5']));
      expect(f.rows.single.first, 'P(0 ≤ Z ≤ z)');
    });

    test('읽어 주기: 엑스 바 · 시그마 · 기댓값 · 분산 · 절댓값', () {
      final a = elemSpeechText('E(X̄) = m이고 σ(X̄) = {σ/√{n}}이다.');
      expect(a.contains('엑스 바'), isTrue, reason: a);
      expect(a.contains('시그마'), isTrue, reason: a);
      expect(a.contains('기댓값'), isTrue, reason: a);
      expect(a.contains('표준편차'), isTrue, reason: a);
      final b = elemSpeechText('P(|Z| ≤ 1.96) = 0.95');
      expect(b.contains('절댓값'), isTrue, reason: b);
      expect(b.contains('|'), isFalse, reason: b);
      final c = elemSpeechText('확률변수 X가 이항분포 B(10, {1/2})을 따를 때, V(X)의 값은?');
      expect(c.contains('분산'), isTrue, reason: c);
      // 다른 단원 글은 그대로(통계 기호가 없으면 손대지 않는다).
      expect(elemStatSpoken('정답이에요!'), '정답이에요!');
      expect(elemStatSpoken('|x − 1| < 3'), '|x − 1| < 3');
    });

    test('단원 문항 글은 모두 읽어 주기에서 기호(σ · ̄ · |)가 남지 않는다', () {
      final base = unitH3Stat.trees.first;
      final stages = [
        for (final t in unitH3Stat.allTrees) ...t.stages,
        for (final step in h3StatLadder.steps) ElemAdvanced.treeFor(base, step).stages.single,
      ];
      for (final s in stages) {
        for (final p in s.buildSet(Random(1), count: 30)) {
          for (final t in [p.prompt, p.explanation]) {
            final spoken = elemSpeechText(t);
            expect(spoken.contains('σ'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('\u0304'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('|'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
          }
        }
      }
    });
  });
}
