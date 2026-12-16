// 고3 「확률과 통계」 2단원 「확률」 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 · 심화 사다리 Lv 2~5 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~5(응용 · 심화 Lv1 · 심화 Lv2 · 최상위)에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 확률 기호 P(B|A) · 여사건 Aᶜ · 조합 ₅C₂ · 독립시행 지수 ⁿ⁻ʳ 조판과 읽어 주기, 조사 / 음수 기호 / 내부 코드 없음
//   (모든 문항의 수학 검산은 H3_PROB_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_prob_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_prob.dart';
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


int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

String _frac(int n, int d) {
  final g = _gcd(n, d);
  return d ~/ g == 1 ? '${n ~/ g}' : '{${n ~/ g}/${d ~/ g}}';
}

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  // 두 주사위의 합이 s일 확률.
  final a = RegExp(r'^서로 다른 두 개의 주사위를 동시에 던질 때, 나오는 두 눈의 수의 합이 (\d+)일 확률은\?').firstMatch(s);
  if (a != null) {
    final t = int.parse(a.group(1)!);
    var k = 0;
    for (var x = 1; x <= 6; x++) {
      for (var y = 1; y <= 6; y++) {
        if (x + y == t) k++;
      }
    }
    expect(p.answer, _frac(k, 36), reason: s);
    return '두 주사위의 합';
  }
  // 여사건의 확률.
  final b = RegExp(r'^사건 A에 대하여 P\(A\) = \{(\d+)/(\d+)\}일 때, P\(Aᶜ\)의 값은\?').firstMatch(s);
  if (b != null) {
    final n = int.parse(b.group(1)!), d = int.parse(b.group(2)!);
    expect(p.answer, _frac(d - n, d), reason: s);
    return '여사건';
  }
  // 동전 n번 중 앞면 k번.
  final c = RegExp(r'^한 개의 동전을 (\d+)번 던질 때, 앞면이 (\d+)번 나올 확률은\?').firstMatch(s);
  if (c != null) {
    final n = int.parse(c.group(1)!), k = int.parse(c.group(2)!);
    var cnk = 1;
    for (var i = 0; i < k; i++) {
      cnk = cnk * (n - i) ~/ (i + 1);
    }
    expect(p.answer, _frac(cnk, 1 << n), reason: s);
    return '동전';
  }
  return null;
}


final _innerCode = RegExp(r'H2-|h2-|H3-|h3-|고2-지수로|고2-수열|고2-극한|고2-미분|고2-적분|고3-확률|[A-Z]{2,}-\d');

void _checkText(String t, String where) {
  expect(t.replaceAll('^{', '').contains('^'), isFalse, reason: '$where: ^는 ^{…}로만, 정수 지수는 위첨자: $t');
  expect(RegExp(r'\^\{\d+\}').hasMatch(t), isFalse, reason: '$where: 정수 지수는 위첨자로: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(t.contains('풀이: 풀이'), isFalse, reason: where);
  expect(t.contains('함의'), isFalse, reason: '$where: 교과서 용어만: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(t.contains('+ −'), isFalse, reason: '$where: + − 겹침: $t');
  expect(t.contains('− −'), isFalse, reason: '$where: − − 겹침: $t');
  expect(t.contains('¹√') || t.contains('²√'), isFalse, reason: '$where: 제곱근은 √{…}: $t');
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
    test('단원 · 고3 코스 · 사다리 Lv 2~5 · 선수 단원', () {
      expect(unitH3Prob.id, 'h3-prob');
      expect(unitH3Prob.grade, 12);
      expect(unitH3Prob.term, 1);
      expect(unitH3Prob.title, '확률');
      expect(unitH3Prob.achievementCodes.length, 6);
      expect(ElemCourses.forGrade(12), same(high3Course));
      // 고3 코스: h3-prob 하나(h3-comb 패키지를 함께 반영했다면 그 뒤에 이어 붙는다).
      final ids = high3Course.units.map((u) => u.id).toList();
      expect(ids.where((id) => id != 'h3-comb' && id != 'h3-stat' && id != 'h3-seqlim' && id != 'h3-diff2' && id != 'h3-integ2' && id != 'h3-conic' && id != 'h3-vec' && id != 'h3-space'), ['h3-prob']);
      if (ids.contains('h3-comb')) expect(ids.indexOf('h3-comb') < ids.indexOf('h3-prob'), isTrue);
      expect(ElemCourses.highGrades, [10, 11, 12]);
      expect(elemCourseTitle(12), '고3 수학');
      expect(high2Course.units.any((u) => u.id.startsWith('h3-')), isFalse, reason: '고2 코스는 그대로');
      for (final t in unitH3Prob.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h3-prob');
      expect(ladder, same(h3ProbLadder));
      expect(ElemAdvancedRegistry.forTree('고3-확률-01'), same(h3ProbLadder));
      expect(ladder!.levels, [1, 2, 3, 4, 5]);
      expect(ladder.steps.last.level, ElemAdvancedLevel.challenge);
      expect(ladder.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2', '최상위']);
      expect(ladder.steps.map((s) => s.seconds), [80, 100, 120, 150]);
      for (final id in ['h2-explog', 'h2-seq', 'h2-limit', 'h2-diff', 'h2-integ']) {
        expect(ElemAdvancedRegistry.forUnit(id), isNotNull, reason: '$id 사다리는 그대로');
      }
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h3ProbLadder));
      // 선수 단원: 중2 확률 · 집합(h3-comb 패키지를 함께 반영했다면 경우의 수가 맨 앞에 온다).
      final pre = ElemPrereqMap.lowerUnits['h3-prob']!;
      expect(pre.where((id) => id != 'h3-comb'), ['m2-prob', 'h1-set']);
      expect(ElemPrereqMap.lowerOf('h3-prob').length, pre.length, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('확률 단원 문항', () {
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
      expect(unitH3Prob.trees.map((t) => t.id), ['고3-확률-01', '고3-확률-02', '고3-확률-03', '고3-확률-04', '고3-확률-05']);
      expect(unitH3Prob.trees.map((t) => t.title), ['시행과 사건 · 확률의 뜻', '확률의 덧셈정리와 여사건의 확률', '조건부확률과 확률의 곱셈정리', '사건의 독립과 종속', '독립시행의 확률']);
      expect(unitH3Prob.applied.id, '고3-확률-응용');
      for (final t in unitH3Prob.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음 · 원고 글 모양 · docs와 assets 원고가 같음', () {
      for (final t in unitH3Prob.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final file = File('docs/elementary_concepts/h3-prob.md');
      final asset = File('assets/elementary_concepts/h3-prob.md');
      if (asset.existsSync()) expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
      final md = file.readAsLinesSync();
      var unsure = 0;
      for (final line in md) {
        if (line.startsWith('반응 잘 모르겠다:')) unsure++;
        if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
        expect(line.replaceAll('^{', '').contains('^'), isFalse, reason: line);
        expect(RegExp(r'\^\{\d+\}').hasMatch(line), isFalse, reason: line);
        expect(_stripFrac(line).contains('/'), isFalse, reason: line);
        expect(line.contains('함의'), isFalse, reason: line);
        expect(_innerCode.hasMatch(line), isFalse, reason: line);
        expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(line), isFalse, reason: line);
      }
      expect(unsure, greaterThanOrEqualTo(5), reason: '원고 O/X 물음마다 「잘 모르겠다」 반응');
      expect(md.where((l) => l.startsWith('## 인트로')).length, 5, reason: '트리마다 인트로');
      expect(md.where((l) => l.startsWith('## Step ')).length, 30, reason: '트리마다 6 Step');
      expect(md.where((l) => l.startsWith('물음:')).length, 30, reason: 'Step마다 물음');
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH3Prob.trees) {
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
      final base = unitH3Prob.trees.first;
      for (final step in h3ProbLadder.steps) {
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

    test('최상위: 조건부확률 + 분할 · 독립/배반 판별 합답형 · 독립시행 + 이동 · 두 풀이 비교', () {
      final top = h3ProbLadder.steps.last;
      final set = ElemAdvanced.treeFor(unitH3Prob.trees.first, top).stages.single.buildSet(Random(4), count: 40);
      expect(set.any((p) => p.prompt.contains('을 때, ') && p.prompt.contains('이었을 확률') && p.prompt.contains('p + q')), isTrue, reason: '조건부확률 + 분할(수능 꼴)');
      expect(set.any((p) => p.prompt.contains('〈보기〉') && p.prompt.contains('서로 독립') ), isTrue, reason: '독립 판별 합답형');
      expect(set.any((p) => p.prompt.contains('점 P')), isTrue, reason: '이동');
      expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH3Prob.trees.first;
      for (final step in h3ProbLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH3Prob, h3ProbLadder, d, Random(seed));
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

    test('검산용 문항 내보내기(H3_PROB_DUMP가 있을 때만)', () {
      final path = Platform.environment['H3_PROB_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H3_PROB_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH3Prob.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH3Prob.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h3ProbLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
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
          for (final p in ElemUnitExam.build(unitH3Prob, h3ProbLadder, d, Random(seed))) {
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

  group('조판 · 읽어 주기', () {
    testWidgets('조건부확률 · 여사건 · 조합 · 독립시행 식은 그대로 그리고 분수는 쌓는다', (tester) async {
      await _pump(tester, 'P(B|A) = {P(A ∩ B)/P(A)}이고 P(Aᶜ ∩ Bᶜ) = 1 − P(A ∪ B), ₅C₂({1/6})²({5/6})³과 ₙCᵣpʳ(1 − p)ⁿ⁻ʳ');
      final shown = _shown(tester);
      expect(shown.contains('{'), isFalse, reason: shown);
      expect(shown.contains('P(B|A)'), isTrue, reason: shown);
      expect(shown.contains('Aᶜ'), isTrue, reason: shown);
      expect(shown.contains('₅C₂'), isTrue, reason: shown);
      expect(shown.contains('ⁿ⁻ʳ'), isTrue, reason: shown);
      expect(tester.takeException(), isNull);
    });

    test('읽어 주기: 조건부확률 · 여사건 · 조합 · 독립시행 지수', () {
      final a = elemSpeechText('P(B|A) = {P(A ∩ B)/P(A)}의 값은?');
      expect(a.contains('바'), isTrue, reason: a);
      expect(a.contains('교집합'), isTrue, reason: a);
      expect(a.contains('|'), isFalse, reason: a);
      expect(a.contains('('), isFalse, reason: a);
      final b = elemSpeechText('P(Aᶜ ∪ Bᶜ)를 구하면 ₅C₂({1/6})²이다.');
      expect(b.contains('여사건') && b.contains('합집합'), isTrue, reason: b);
      // 조합 · 순열은 이 단원 규칙(「5 C 2」) 또는 h3-comb 규칙(「5 씨 2」) 어느 쪽으로 읽어도 된다.
      expect(RegExp('5 (C|씨) 2').hasMatch(b), isTrue, reason: b);
      final perm = elemSpeechText('₄P₃ = 24');
      expect(RegExp('4 (P|피) 3').hasMatch(perm), isTrue, reason: perm);
      expect(RegExp('[₀-₉ₙₖₘᵢⱼₚ₊₋ᵣᶜ]').hasMatch(b), isFalse, reason: b);
      final c = elemSpeechText('ₙCᵣpʳ(1 − p)ⁿ⁻ʳ');
      expect(c.contains(' C ') || c.contains('씨'), isTrue, reason: c);
      expect(c.contains('빼기') && c.contains('제곱'), isTrue, reason: c);
      expect(RegExp('[ₙᵣʳⁿ⁻]').hasMatch(c), isFalse, reason: c);
      // 기존 표기(정적분)는 그대로.
      final g = elemSpeechText('∫_{0}{2} f(x) dx의 값은?');
      expect(g.contains('0부터 2까지 적분'), isTrue, reason: g);
    });

    test('단원 문항 글은 모두 읽어 주기에서 ^ · _ · | · 아래첨자 · ᶜ가 남지 않는다', () {
      final base = unitH3Prob.trees.first;
      final stages = [
        for (final t in unitH3Prob.allTrees) ...t.stages,
        for (final step in h3ProbLadder.steps) ElemAdvanced.treeFor(base, step).stages.single,
      ];
      for (final s in stages) {
        for (final p in s.buildSet(Random(1), count: 30)) {
          for (final t in [p.prompt, p.explanation]) {
            final spoken = elemSpeechText(t);
            expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('_'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('|'), isFalse, reason: '$t → $spoken');
            expect(RegExp('[₀-₉ₙₖₘᵢⱼₚ₊₋ᵣᶜ]').hasMatch(spoken), isFalse, reason: '$t → $spoken');
          }
        }
      }
    });
  });
}
