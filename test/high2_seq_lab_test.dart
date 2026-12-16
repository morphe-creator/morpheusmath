// 고2 1학기 「대수」 수열 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고2 코스 1학기 둘째 단원 · 심화 사다리 Lv 2~5 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~5(응용 · 심화 Lv1 · 심화 Lv2 · 최상위)에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 아래첨자 aₙ₊₁ · 합의 기호 ∑_{k=1}{n} 조판과 읽어 주기, 조사 / 음수 기호 / 내부 코드 없음
//   (모든 문항의 수학 검산은 H2_SEQ_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_seq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_seq.dart';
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
  // 첫째항이 a, 공차가 d인 등차수열의 제n항.
  final a = RegExp(r'^첫째항이 (−?\d+), 공차가 (−?\d+)인 등차수열의 제(\d+)항은\?').firstMatch(s);
  if (a != null) {
    int v(String t) => int.parse(t.replaceAll('−', '-'));
    final x = v(a.group(1)!) + (int.parse(a.group(3)!) - 1) * v(a.group(2)!);
    expect(p.answer, x < 0 ? '−${-x}' : '$x', reason: s);
    return '등차 일반항';
  }
  // ∑_{k=1}{n} k² · k³의 값.
  final b = RegExp(r'^∑_\{k=1\}\{(\d+)\} k([²³])의 값은\?').firstMatch(s);
  if (b != null) {
    final n = int.parse(b.group(1)!);
    final want = b.group(2) == '²' ? n * (n + 1) * (2 * n + 1) ~/ 6 : pow(n * (n + 1) ~/ 2, 2).toInt();
    expect(p.answer, '$want', reason: s);
    return '거듭제곱의 합';
  }
  return null;
}


final _innerCode = RegExp(r'H2-|h2-|고2-지수로|고2-수열|고2-극한|고2-미분|고2-적분|[A-Z]{2,}-\d');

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
    test('단원 · 고2 코스(1학기 둘째 단원) · 사다리 Lv 2~5 · 선수 단원', () {
      expect(unitH2Seq.id, 'h2-seq');
      expect(unitH2Seq.grade, 11);
      expect(unitH2Seq.term, 1);
      expect(unitH2Seq.title, '수열');
      expect(unitH2Seq.achievementCodes.length, 7);
      expect(ElemCourses.forGrade(11), same(high2Course));
      expect(high2Course.units.map((u) => u.id), ['h2-explog', 'h2-trig', 'h2-seq', 'h2-limit', 'h2-diff', 'h2-integ', 'h2-absfn']);
      for (final t in unitH2Seq.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h2-seq');
      expect(ladder, same(h2SeqLadder));
      expect(ElemAdvancedRegistry.forTree('고2-수열-01'), same(h2SeqLadder));
      expect(ladder!.levels, [1, 2, 3, 4, 5]);
      expect(ladder.steps.last.level, ElemAdvancedLevel.challenge);
      expect(ladder.steps.map((s) => s.level.labelForGrade(11)), ['응용', '심화 Lv1', '심화 Lv2', '최상위']);
      expect(ladder.steps.map((s) => s.seconds), [80, 100, 120, 150]);
      for (final id in ['h2-explog', 'h2-limit', 'h2-diff', 'h2-integ']) {
        expect(ElemAdvancedRegistry.forUnit(id), isNotNull, reason: '$id 사다리는 그대로');
      }
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h2SeqLadder));
      expect(ElemPrereqMap.lowerUnits['h2-seq'], ['h1-fn', 'm2-linfn', 'h2-explog']);
      expect(ElemPrereqMap.lowerOf('h2-seq').length, 3, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('수열 단원 문항', () {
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
      expect(unitH2Seq.trees.map((t) => t.id), ['고2-수열-01', '고2-수열-02', '고2-수열-03', '고2-수열-04', '고2-수열-05']);
      expect(unitH2Seq.trees.map((t) => t.title), ['등차수열', '등비수열', '합의 기호 ∑와 거듭제곱의 합', '여러 가지 수열의 합', '수열의 귀납적 정의와 수학적 귀납법']);
      expect(unitH2Seq.applied.id, '고2-수열-응용');
      for (final t in unitH2Seq.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음 · 원고 글 모양 · docs와 assets 원고가 같음', () {
      for (final t in unitH2Seq.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final file = File('docs/elementary_concepts/h2-seq.md');
      final asset = File('assets/elementary_concepts/h2-seq.md');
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
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH2Seq.trees) {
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
      final base = unitH2Seq.trees.first;
      for (final step in h2SeqLadder.steps) {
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

    test('최상위: 나뉜 관계식 거꾸로 따라가기 · |aₙ|과 Sₙ의 부호 · 두 풀이 비교', () {
      final top = h2SeqLadder.steps.last;
      final set = ElemAdvanced.treeFor(unitH2Seq.trees.first, top).stages.single.buildSet(Random(4), count: 30);
      expect(set.any((p) => p.prompt.contains('cases{') && p.prompt.contains('가능한 모든 a₁')), isTrue, reason: '거꾸로 따라가기');
      expect(set.any((p) => p.prompt.contains('|a')), isTrue, reason: '|aₙ|');
      expect(set.any((p) => p.prompt.contains('Sₙ')), isTrue, reason: 'Sₙ');
      expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH2Seq.trees.first;
      for (final step in h2SeqLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH2Seq, h2SeqLadder, d, Random(seed));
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

    test('검산용 문항 내보내기(H2_SEQ_DUMP가 있을 때만)', () {
      final path = Platform.environment['H2_SEQ_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H2_SEQ_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH2Seq.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH2Seq.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h2SeqLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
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
          for (final p in ElemUnitExam.build(unitH2Seq, h2SeqLadder, d, Random(seed))) {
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
    testWidgets('합의 기호 ∑_{k=1}{n}은 ∑ 아래 · 위에 끝을 쌓아 그린다', (tester) async {
      await _pump(tester, '∑_{k=1}{n}(2k − 1) = n²이고 ∑_{k=1}{10} {1/k(k + 1)}의 값은?');
      expect(find.byKey(const ValueKey('elem-sum-k=1-n')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-sum-k=1-10')), findsOneWidget);
      final shown = _shown(tester);
      expect(shown.contains('∑_'), isFalse, reason: shown);
      expect(shown.contains('{'), isFalse, reason: shown);
      expect(tester.takeException(), isNull);
    });

    testWidgets('아래첨자 aₙ₊₁ · 나뉜 관계식은 그대로 그린다', (tester) async {
      await _pump(tester, '수열 {aₙ}이 aₙ₊₁ = cases{{aₙ/2} | aₙ이 짝수인 경우 ; aₙ + 3 | aₙ이 홀수인 경우}를 만족시킨다.');
      final shown = _shown(tester);
      expect(shown.contains('cases'), isFalse, reason: shown);
      expect(shown.contains('aₙ₊₁'), isTrue, reason: shown);
      expect(tester.takeException(), isNull);
    });

    test('elemHasMath는 합의 기호를 알아본다', () {
      expect(elemHasMath('∑_{k=1}{n} k'), isTrue);
      expect(elemHasMath('a₁ + a₂'), isFalse);
    });

    test('읽어 주기: 아래첨자 · 합의 기호 · 식 지수', () {
      final a = elemSpeechText('aₙ₊₁ = 2aₙ + 1이고 S₁₀의 값은?');
      expect(a.contains('엔 더하기 1'), isTrue, reason: a);
      expect(a.contains('10'), isTrue, reason: a);
      expect(RegExp('[₀-₉ₙₖₘ₊₋]').hasMatch(a), isFalse, reason: a);
      final b = elemSpeechText('∑_{k=1}{n−1} f(k)의 값은?');
      expect(b.contains('시그마') && b.contains('1부터') && b.contains('빼기 1까지'), isTrue, reason: b);
      expect(b.contains('_'), isFalse, reason: b);
      final c = elemSpeechText('aₙ = ar^{n−1}');
      expect(c.contains('^'), isFalse, reason: c);
      expect(c.contains('제곱'), isTrue, reason: c);
      // 기존 표기(정적분)는 그대로.
      final g = elemSpeechText('∫_{0}{2} f(x) dx의 값은?');
      expect(g.contains('0부터 2까지 적분'), isTrue, reason: g);
    });

    test('단원 문항 글은 모두 읽어 주기에서 ^ · _ · ∑ · 아래첨자가 남지 않는다', () {
      final base = unitH2Seq.trees.first;
      final stages = [
        for (final t in unitH2Seq.allTrees) ...t.stages,
        for (final step in h2SeqLadder.steps) ElemAdvanced.treeFor(base, step).stages.single,
      ];
      for (final s in stages) {
        for (final p in s.buildSet(Random(1), count: 30)) {
          for (final t in [p.prompt, p.explanation]) {
            final spoken = elemSpeechText(t);
            expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('_'), isFalse, reason: '$t → $spoken');
            expect(spoken.contains('∑'), isFalse, reason: '$t → $spoken');
            expect(RegExp('[₀-₉ₙₖₘᵢⱼₚ₊₋]').hasMatch(spoken), isFalse, reason: '$t → $spoken');
          }
        }
      }
    });
  });
}
