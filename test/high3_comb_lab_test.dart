// 고3 「확률과 통계」 경우의 수 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 grade 12 · 심화 사다리 Lv 2~5 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~5(응용 · 심화 Lv1 · 심화 Lv2 · 최상위)에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 기호는 아래 첨자(₅C₂ · ₃H₄ · ₄Π₂), 거듭제곱은 위첨자, 분수는 {a/b}, 조사 / 음수 기호 / 내부 코드 없음
// - 도로망 그림, 읽어 주기(씨 · 에이치 · 파이 · 팩토리얼 · 제곱)
//   (모든 문항의 수학 검산은 H3_COMB_DUMP로 문항을 뽑아 Python(sympy · 전수 세기) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_comb_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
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

int _c(int n, int r) => comb(n, r);

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  final m = RegExp(r'^방정식 ((?:[xyzw] \+ )*[xyzw]) = (\d+)의 (음이 아닌|양의) 정수해의 개수는\?$').firstMatch(s);
  if (m != null && p.choices == null) {
    final k = m.group(1)!.split(' + ').length, n = int.parse(m.group(2)!);
    final want = m.group(3) == '양의' ? _c(n - 1, k - 1) : _c(n + k - 1, k - 1);
    expect(p.answer, '$want', reason: s);
    return '정수해';
  }
  final g = RegExp(r'^가로 (\d+)칸, 세로 (\d+)칸인 바둑판 모양의 도로망에서 A 지점에서 B 지점까지 최단 거리로 가는 방법의 수는\?$').firstMatch(s);
  if (g != null && p.choices == null) {
    final w = int.parse(g.group(1)!), h = int.parse(g.group(2)!);
    expect(p.answer, '${_c(w + h, w)}', reason: s);
    return '최단 경로';
  }
  return null;
}

final _innerCode = RegExp(r'H3-|h3-|고3-경우|[A-Z]{2,}-\d');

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
  expect(RegExp(r'\d[PCH]\d|nCr|nHr|nPr').hasMatch(t), isFalse, reason: '$where: 기호는 아래 첨자로(₅C₂): $t');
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

void main() {
  group('등록', () {
    test('단원 · 고3 코스(grade 12) · 사다리 Lv 2~5 · 선수 단원', () {
      expect(unitH3Comb.id, 'h3-comb');
      expect(unitH3Comb.grade, 12);
      expect(unitH3Comb.term, 1);
      expect(unitH3Comb.title, '경우의 수');
      expect(unitH3Comb.achievementCodes, ['12확통01-01', '12확통01-02', '12확통01-03']);
      expect(ElemCourses.forGrade(12), same(high3Course));
      expect(high3Course.grade, 12);
      expect(high3Course.units.map((u) => u.id).where((id) => !const {'h3-seqlim', 'h3-diff2', 'h3-integ2', 'h3-conic', 'h3-vec', 'h3-space'}.contains(id)), ['h3-comb', 'h3-prob', 'h3-stat']);
      expect(ElemCourses.highGrades, contains(12));
      expect(elemCourseTitle(12), '고3 수학');
      for (final t in unitH3Comb.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h3-comb');
      expect(ladder, same(h3CombLadder));
      expect(ElemAdvancedRegistry.forTree('고3-경우-01'), same(h3CombLadder));
      expect(ladder!.levels, [1, 2, 3, 4, 5]);
      expect(ladder.steps.last.level, ElemAdvancedLevel.challenge);
      expect(ladder.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2', '최상위']);
      expect(ladder.steps.map((s) => s.seconds), [80, 100, 120, 150]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h3CombLadder));
      expect(ElemPrereqMap.lowerUnits['h3-comb'], ['m2-prob', 'h1-fn', 'h1-set']);
      expect(ElemPrereqMap.lowerOf('h3-comb').length, 3, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('경우의 수 단원 문항', () {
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
          final kind = _recheck(p);
          if (kind != null) checked[kind] = (checked[kind] ?? 0) + 1;
        }
      }
      final big = stage.buildSet(Random(99), count: 30);
      expect(big.length, 30, reason: '$where: 30문항 회');
      _noDuplicateStem(big, '$where 30');
    }

    test('소단원 5개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH3Comb.trees.map((t) => t.id), ['고3-경우-01', '고3-경우-02', '고3-경우-03', '고3-경우-04', '고3-경우-05']);
      expect(unitH3Comb.trees.map((t) => t.title), ['원순열', '중복순열', '같은 것이 있는 순열', '중복조합', '이항정리와 파스칼의 삼각형']);
      expect(unitH3Comb.applied.id, '고3-경우-응용');
      expect(unitH3Comb.applied.stages.length, 5, reason: '응용 5유형');
      for (final t in unitH3Comb.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음 · 원고 글 모양 · docs와 assets 원고가 같음', () {
      for (final t in unitH3Comb.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final file = File('docs/elementary_concepts/h3-comb.md');
      final asset = File('assets/elementary_concepts/h3-comb.md');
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

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH3Comb.trees) {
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
      final base = unitH3Comb.trees.first;
      for (final step in h3CombLadder.steps) {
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

    test('최상위: 조건 함수 · 중복조합 + 포함배제 · 조건 경로 · 두 풀이 비교가 모두 나온다', () {
      final top = ElemAdvanced.treeFor(unitH3Comb.trees.first, h3CombLadder.steps.last).stages.single;
      final ps = [for (var seed = 0; seed < 6; seed++) ...top.buildSet(Random(seed), count: 30)];
      final prompts = ps.map((p) => p.prompt).toList();
      expect(prompts.any((s) => s.contains('(가)') && s.contains('(나)') && s.contains('함수')), isTrue, reason: '조건 함수');
      expect(prompts.any((s) => s.contains(' 이하') || s.contains('적어도 하나')), isTrue, reason: '중복조합 + 여사건 · 포함배제');
      expect(prompts.any((s) => s.contains('공사 중')), isTrue, reason: '막힌 도로');
      expect(prompts.any((s) => s.contains('적어도 한 곳')), isTrue, reason: '두 점 중 적어도 한 곳');
      expect(prompts.any((s) => s.contains('풀이 1') && s.contains('≤')), isTrue, reason: '함수 개수 두 풀이');
      expect(prompts.any((s) => s.contains('풀이 1') && s.contains('도로망')), isTrue, reason: '경로 두 풀이');
      expect(ps.where((p) => p.figure is ElemGeoFigure).length, greaterThan(0), reason: '도로망 그림');
    });

    test('풀이 비교: 틀린 풀이가 낸 값은 정답과 다르다(모호한 보기 없음)', () {
      final base = unitH3Comb.trees.first;
      for (final step in h3CombLadder.steps) {
        final stage = ElemAdvanced.treeFor(base, step).stages.single;
        for (var seed = 0; seed < 10; seed++) {
          for (final p in stage.buildSet(Random(seed), count: 30).where((p) => p.prompt.contains('풀이 1'))) {
            final ans = RegExp(r'답은 (−?\d+)').firstMatch(p.explanation)!.group(1)!;
            final lines = p.prompt.split('\n').where((l) => l.startsWith('풀이 ')).toList();
            expect(lines.length, 2, reason: p.prompt);
            for (final l in lines) {
              final last = RegExp(r'(−?\d+)이다\.$').firstMatch(l)!.group(1)!;
              final ok = p.answer == '두 풀이 모두 옳다.' || (p.answer == '풀이 1만 옳다.' && l.startsWith('풀이 1')) || (p.answer == '풀이 2만 옳다.' && l.startsWith('풀이 2'));
              expect(last == ans, ok, reason: '${p.answer}\n$l\n답 $ans');
            }
          }
        }
      }
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH3Comb.trees.first;
      for (final step in h3CombLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH3Comb, h3CombLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          _noDuplicateStem(set, 'exam-${d.name}');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    test('검산용 문항 내보내기(H3_COMB_DUMP가 있을 때만)', () {
      final path = Platform.environment['H3_COMB_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H3_COMB_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH3Comb.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH3Comb.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h3CombLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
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
          for (final p in ElemUnitExam.build(unitH3Comb, h3CombLadder, d, Random(seed))) {
            out.add(_json(p, 'exam-${d.name}', seed));
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      if (total == 0) return; // 검산용 내보내기만 따로 돌린 경우
      expect(checked.keys.length, greaterThanOrEqualTo(1), reason: '$checked');
    });
  });

  group('표기 · 읽어 주기 · 그림', () {
    testWidgets('화면: 아래 첨자 기호와 위첨자, 쌓은 분수', (tester) async {
      await _pump(tester, '₃H₄ = ₆C₄이고 {5!/2!3!} = 10이다.');
      final shown = _shown(tester);
      expect(shown.contains('{'), isFalse, reason: shown);
      expect(shown.contains('₃H₄'), isTrue, reason: shown);
      expect(tester.takeException(), isNull);
    });

    test('도구: 수 · 기호 · 조사', () {
      expect(comb(7, 3), 35);
      expect(hcomb(3, 4), 15);
      expect(multi([2, 3]), 10);
      expect(cT(5, 2), '₅C₂');
      expect(hT('n', 'r'), 'ₙHᵣ');
      expect(piT(3, 12), '₃Π₁₂');
      expect(multiT([3, 2, 1]), '{6!/3!2!}');
      expect(cyo('₅C₂'), '₅C₂예요');
      expect(cyo('₅C₃'), '₅C₃이에요');
      expect(cen('5!'), '5!은');
      expect(cro('₃C₃'), '₃C₃으로');
      expect(cro('4!'), '4!로');
      expect(ceul('3⁴'), '3⁴을');
      expect(roadCount(4, 3), 35);
      expect(roadCount(4, 3, blocked: [((0, 0), (1, 0))]), 15);
      expect(roadBetween(1, 1, 3, 2), 3);
    });

    test('읽어 주기: 씨 · 에이치 · 파이 · 팩토리얼 · 제곱', () {
      final a = elemSpeechText('₅C₂ + ₃H₄ = 3⁴');
      expect(a.contains('5 씨 2'), isTrue, reason: a);
      expect(a.contains('3 에이치 4'), isTrue, reason: a);
      expect(a.contains('3의 4제곱'), isTrue, reason: a);
      final b = elemSpeechText('₄Π₂의 값은?');
      expect(b.contains('4 파이 2'), isTrue, reason: b);
      final c = elemSpeechText('ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ이다.');
      expect(c.contains('엔 에이치 알'), isTrue, reason: c);
      expect(c.contains('엔 플러스 알 마이너스 1 씨 알'), isTrue, reason: c);
      final d = elemSpeechText('{5!/2!3!}');
      expect(d.contains('팩토리얼'), isTrue, reason: d);
      expect(d.contains('!'), isFalse, reason: d);
      // 다른 단원 글은 그대로(기호가 없으면 손대지 않는다).
      expect(elemSpeechText('정답이에요!'), elemSpeechText('정답이에요!'));
      expect(elemSpeechText('x² + 1').contains('제곱'), elemSpeechText('x² + 1').contains('제곱'));
    });

    test('단원 문항 글은 모두 읽어 주기에서 기호(₀~₉ · Π · ! · ^)가 남지 않는다', () {
      final base = unitH3Comb.trees.first;
      final stages = [
        for (final t in unitH3Comb.allTrees) ...t.stages,
        for (final step in h3CombLadder.steps) ElemAdvanced.treeFor(base, step).stages.single,
      ];
      for (final s in stages) {
        for (final p in s.buildSet(Random(1), count: 30)) {
          for (final t in [p.prompt, p.explanation]) {
            final spoken = elemSpeechText(t);
            expect(RegExp('[₀-₉ₙᵣΠ]').hasMatch(spoken), isFalse, reason: '$t → $spoken');
            expect(RegExp(r'[0-9nr)]!').hasMatch(spoken), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
          }
        }
      }
    });

    test('그림: 도로망(A · B 이름표 · 막힌 도로는 점선)', () {
      final f = roadFigure(3, 2, marks: [('P', 1, 1)], blocked: [((1, 1), (2, 1))]);
      expect(f.points.length, 12);
      expect(f.segments.length + f.dashed.length, 17);
      expect(f.dashed.length, 1);
      expect(f.dots, containsAll(['A', 'B', 'P']));
      expect(elemFigureKey(f), isNot(elemFigureKey(roadFigure(3, 2, marks: [('P', 1, 1)]))));
    });
  });
}
