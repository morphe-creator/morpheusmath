// 고2 1학기 「대수」 지수함수와 로그함수 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고2 코스 1학기 · 심화 사다리 Lv 2~5 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~5(응용 · 심화 Lv1 · 심화 Lv2 · 최상위)에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - ^는 `^{…}`(식 · 분수 지수)로만, / 는 {a/b} · log_{1/2} · ^{2/3} 안에서만, 조사 / 음수 기호 / 내부 코드 없음
// - 거듭제곱근 `³√{8}` · 로그 밑 `log_{2} 8` · 분수 지수 `2^{2/3}` 조판과 읽어 주기, 구간함수 · 정적분 표기는 그대로
//   (모든 문항의 수학 검산은 H2_EXPLOG_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_explog_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog.dart';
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

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  // ⁿ√{bᵉ}이 자연수가 되는 n의 개수 = e의 2 이상 약수 개수.
  final m = RegExp(r'^ⁿ√\{\d([⁰¹²³⁴⁵⁶⁷⁸⁹]+)\}의 값이 자연수가 되도록 하는 2 이상의 자연수 n의 개수는\?').firstMatch(s);
  if (m != null) {
    const sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    final e = int.parse([for (final ch in m.group(1)!.split('')) '${sups.indexOf(ch)}'].join());
    final c = [for (var d = 2; d <= e; d++) if (e % d == 0) d].length;
    expect(p.answer, '$c', reason: s);
    return '근호가 자연수';
  }
  // log N의 정수 부분이 k이면 (k + 1)자리.
  final d = RegExp(r'^log N의 정수 부분이 (\d+)일 때, 자연수 N은 몇 자리의 수인가\?').firstMatch(s);
  if (d != null) {
    expect(p.answer, '${int.parse(d.group(1)!) + 1}', reason: s);
    return '자릿수';
  }
  return null;
}

final _innerCode = RegExp(r'H2-|h2-|고2-지수로|고2-극한|고2-미분|고2-적분|[A-Z]{2,}-\d');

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
    test('단원 · 고2 코스(1학기 첫 단원) · 사다리 Lv 2~5 · 선수 단원', () {
      expect(unitH2ExpLog.id, 'h2-explog');
      expect(unitH2ExpLog.grade, 11);
      expect(unitH2ExpLog.term, 1);
      expect(unitH2ExpLog.title, '지수함수와 로그함수');
      expect(unitH2ExpLog.achievementCodes.length, 8);
      expect(ElemCourses.forGrade(11), same(high2Course));
      expect(high2Course.units.map((u) => u.id), ['h2-explog', 'h2-trig', 'h2-seq', 'h2-limit', 'h2-diff', 'h2-integ', 'h2-absfn']);
      for (final t in unitH2ExpLog.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h2-explog');
      expect(ladder, same(h2ExpLogLadder));
      expect(ElemAdvancedRegistry.forTree('고2-지수로-01'), same(h2ExpLogLadder));
      expect(ladder!.levels, [1, 2, 3, 4, 5]);
      expect(ladder.steps.last.level, ElemAdvancedLevel.challenge);
      expect(ladder.steps.map((s) => s.level.labelForGrade(11)), ['응용', '심화 Lv1', '심화 Lv2', '최상위']);
      for (final id in ['h2-limit', 'h2-diff', 'h2-integ']) {
        expect(ElemAdvancedRegistry.forUnit(id), isNotNull, reason: '$id 사다리는 그대로');
      }
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h2ExpLogLadder));
      expect(ElemPrereqMap.lowerUnits['h2-explog'], ['h1-fn', 'm3-radical', 'm2-expr']);
      expect(ElemPrereqMap.lowerOf('h2-explog').length, 3, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('지수함수와 로그함수 단원 문항', () {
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

    test('소단원 9개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH2ExpLog.trees.map((t) => t.id), ['고2-지수로-01', '고2-지수로-02', '고2-지수로-03', '고2-지수로-06', '고2-지수로-07', '고2-지수로-08', '고2-지수로-09', '고2-지수로-10', '고2-지수로-05']);
      expect(unitH2ExpLog.trees.map((t) => t.title), ['거듭제곱근과 지수의 확장', '로그의 뜻과 성질', '상용로그', '지수함수 ① 기본형 y = aˣ', '지수함수 ② 평행이동과 대칭이동 (q, p 따로)', '로그함수 ① 기본형 y = log_{a} x', '로그함수 ② 평행이동 · 점근선 · 정의역 (q, p 따로)', '지수 · 로그함수의 최대 · 최소와 대소 비교', '지수 · 로그 방정식과 부등식']);
      expect(unitH2ExpLog.applied.id, '고2-지수로-응용');
      for (final t in unitH2ExpLog.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 9개 트리 모두 있음 · 원고 글 모양 · docs와 assets 원고가 같음', () {
      for (final t in unitH2ExpLog.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final file = File('docs/elementary_concepts/h2-explog.md');
      final asset = File('assets/elementary_concepts/h2-explog.md');
      if (asset.existsSync()) expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
      final md = file.readAsLinesSync();
      var unsure = 0;
      for (final line in md) {
        if (line.startsWith('반응 잘 모르겠다:')) unsure++;
        if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
        expect(line.replaceAll('^{', '').contains('^'), isFalse, reason: line);
        expect(_stripFrac(line).contains('/'), isFalse, reason: line);
        expect(line.contains('함의'), isFalse, reason: line);
        expect(_innerCode.hasMatch(line), isFalse, reason: line);
        expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(line), isFalse, reason: line);
      }
      expect(unsure, greaterThanOrEqualTo(5), reason: '원고 O/X 물음마다 「잘 모르겠다」 반응');
      expect(md.where((l) => l.startsWith('## 인트로')).length, 9, reason: '트리마다 인트로');
      expect(md.where((l) => l.startsWith('## Step ')).length, 54, reason: '트리마다 6 Step');
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH2ExpLog.trees) {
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
      final base = unitH2ExpLog.trees.first;
      for (final step in h2ExpLogLadder.steps) {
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

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH2ExpLog.trees.first;
      for (final step in h2ExpLogLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH2ExpLog, h2ExpLogLadder, d, Random(seed));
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

    test('검산용 문항 내보내기(H2_EXPLOG_DUMP가 있을 때만)', () {
      final path = Platform.environment['H2_EXPLOG_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H2_EXPLOG_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH2ExpLog.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH2ExpLog.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h2ExpLogLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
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
          for (final p in ElemUnitExam.build(unitH2ExpLog, h2ExpLogLadder, d, Random(seed))) {
            out.add(_json(p, 'exam-${d.name}', seed));
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(1), reason: '$checked');
    });
  });

  group('조판 · 읽어 주기', () {
    testWidgets('로그 밑 log_{2} 8은 작은 밑으로, 분수 밑 log_{1/2} x도 그린다', (tester) async {
      await _pump(tester, 'log_{2} 8 + log_{1/2} x의 값은?');
      expect(find.byKey(const ValueKey('elem-log-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-log-1/2')), findsOneWidget);
      final shown = _shown(tester);
      expect(shown.contains('log_'), isFalse, reason: shown);
      expect(shown.contains('{'), isFalse, reason: shown);
      expect(tester.takeException(), isNull);
    });

    testWidgets('거듭제곱근 ³√{8}은 작은 지수가 붙은 근호, √{2}는 그대로 제곱근', (tester) async {
      await _pump(tester, '³√{8} × √{2} × ⁿ√{a}');
      expect(find.byKey(const ValueKey('elem-radical-index-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-radical-index-n')), findsOneWidget);
      expect(find.byType(ElemRadical), findsNWidgets(3));
      final shown = _shown(tester);
      expect(shown.contains('√{'), isFalse, reason: shown);
      expect(tester.takeException(), isNull);
    });

    testWidgets('분수 지수 2^{2/3}과 식 지수 3^{x+1}, 로그 지수 2^{log_{2} 3}', (tester) async {
      await _pump(tester, '2^{2/3} × 3^{x+1} × 2^{log_{2} 3}');
      expect(find.byType(ElemSuperscript), findsNWidgets(3));
      final shown = _shown(tester);
      expect(shown.contains('^'), isFalse, reason: shown);
      expect(shown.contains('2/3'), isFalse, reason: '분수 지수는 쌓아서: $shown');
      expect(tester.takeException(), isNull);
    });

    testWidgets('구간함수 · 정적분 표기는 그대로 그린다', (tester) async {
      await _pump(tester, '함수 f(x) = cases{2x + 1 | x < 1 ; x² + k | x ≥ 1}에 대하여 ∫_{0}{2} f(x)dx의 값은?');
      final shown = _shown(tester);
      expect(shown.contains('cases'), isFalse, reason: shown);
      expect(shown.contains('∫_'), isFalse, reason: shown);
      expect(tester.takeException(), isNull);
    });

    test('elemHasMath는 로그 · 거듭제곱근을 알아본다', () {
      expect(elemHasMath('log_{2} 8'), isTrue);
      expect(elemHasMath('³√{8}'), isTrue);
      expect(elemHasMath('2^{2/3}'), isTrue);
      expect(elemHasMath('log 2 = 0.3010'), isFalse);
    });

    test('읽어 주기: 로그 · 거듭제곱근 · 분수 지수', () {
      final a = elemSpeechText('log_{2} 8의 값은?');
      expect(a.contains('로그 2의 8'), isTrue, reason: a);
      expect(a.contains('_'), isFalse, reason: a);
      final b = elemSpeechText('³√{8}의 값은?');
      expect(b.contains('3제곱근 8'), isTrue, reason: b);
      expect(b.contains('√'), isFalse, reason: b);
      final c = elemSpeechText('2^{2/3}의 값은?');
      expect(c.contains('3분의 2'), isTrue, reason: c);
      expect(c.contains('^'), isFalse, reason: c);
      final d = elemSpeechText('부등식 3^{x+1} > 9를 푸시오.');
      expect(d.contains('^'), isFalse, reason: d);
      expect(d.contains('제곱'), isTrue, reason: d);
      final e = elemSpeechText('log 2 = 0.3010일 때');
      expect(e.contains('로그 2'), isTrue, reason: e);
      final f = elemSpeechText('a^{m/n} = ⁿ√{aᵐ}');
      expect(f.contains('엔분의 엠'), isTrue, reason: f);
      expect(f.contains('엔제곱근'), isTrue, reason: f);
      expect(f.contains('ᵐ'), isFalse, reason: f);
      final r2 = elemSpeechText('2^{√{2}}의 값');
      expect(r2.contains('루트 2'), isTrue, reason: r2);
      expect(r2.contains('^'), isFalse, reason: r2);
      // 기존 표기(음의 정수 지수 · 정적분)는 그대로.
      final g = elemSpeechText('∫_{0}{2} f(x) dx의 값은?');
      expect(g.contains('0부터 2까지 적분'), isTrue, reason: g);
      final h = elemSpeechText('a^{−3}');
      expect(h.contains('마이너스 3제곱'), isTrue, reason: h);
    });

    test('단원 문항 글은 모두 읽어 주기에서 ^ · _ · √{ 가 남지 않는다', () {
      final base = unitH2ExpLog.trees.first;
      final stages = [
        for (final t in unitH2ExpLog.allTrees) ...t.stages,
        for (final step in h2ExpLogLadder.steps) ElemAdvanced.treeFor(base, step).stages.single,
      ];
      for (final s in stages) {
        for (final p in s.buildSet(Random(1), count: 30)) {
          for (final t in [p.prompt, p.explanation]) {
            final spoken = elemSpeechText(t);
            expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('log_'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('√{'), isFalse, reason: '$t → $spoken');
          }
        }
      }
    });

    test('그림: 지수 · 로그 곡선 원고 그림을 읽는다', () {
      const f = ElemPlaneCurve.exp(2, 1, -1);
      expect(f.at(1), closeTo(0, 1e-9));
      expect(f.at(3), closeTo(3, 1e-9));
      const g = ElemPlaneCurve.log(2, 0, 0);
      expect(g.at(8), closeTo(3, 1e-9));
    });
  });
}
