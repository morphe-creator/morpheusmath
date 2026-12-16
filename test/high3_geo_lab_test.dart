// 고3 「기하」(이차곡선 · 평면벡터 · 공간도형과 공간좌표) 학습소 검증.
//
// - 단원 3개 × 소단원(개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 grade 12 · 심화 사다리 Lv 2~4 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지(O 비율 40~60%), 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~4(응용 · 심화 Lv1 · 심화 Lv2)에 합답형 · 풀이 비교 · 발상 트리거가 있는지, 틀린 풀이의 값은 정답과 다른지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 보기: 실수 보기는 오름차순, 분수 정답은 「(기약분수로)」, 정답이 유독 긴 보기가 아님, 정답 번호가 한쪽에 몰리지 않음
// - 문제 그림에는 문제 글에 없는 이름 있는 점이 없다(보조선 · 수선의 발은 해설 그림에만)
// - 벡터 표기 a⃗ · AB⃗의 화면(화살표 위젯) · 읽어 주기(벡터 a · 벡터 a의 크기 · 내적)
//   (모든 문항의 수학 검산은 H3_GEO_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_conic_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_space_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_vec_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_conic.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_space.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_vec.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech_geo.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_vector_text.dart';

/// (단원, 사다리, 원고 이름, 소단원 ID, 소단원 제목)
final List<(ElemUnit, ElemAdvancedLadder, String, List<String>, List<String>)> _units = [
  (unitH3Conic, h3ConicLadder, 'h3-conic', ['고3-이차곡선-01', '고3-이차곡선-02', '고3-이차곡선-03', '고3-이차곡선-04'], ['포물선', '타원', '쌍곡선', '이차곡선과 직선']),
  (unitH3Vec, h3VecLadder, 'h3-vec', ['고3-벡터-01', '고3-벡터-02', '고3-벡터-03', '고3-벡터-04'], ['벡터의 연산', '평면벡터의 성분', '평면벡터의 내적', '직선과 원의 방정식']),
  (unitH3Space, h3SpaceLadder, 'h3-space', ['고3-공간-01', '고3-공간-02', '고3-공간-03', '고3-공간-04', '고3-공간-05'],
      ['직선과 평면의 위치 관계', '삼수선의 정리와 이면각', '정사영', '공간좌표', '구의 방정식']),
];

bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

String _stripFrac(String t) {
  var s = t;
  while (true) {
    final n = s.replaceAll(RegExp(r'\{[^{}]*\}'), '');
    if (n == s) return s;
    s = n;
  }
}

final _innerCode = RegExp(r'H3-|h3-|고3-(이차곡선|벡터|공간)|[A-Z]{2,}-\d');

void _checkText(String t, String where) {
  expect(t.replaceAll('^{', '').contains('^'), isFalse, reason: '$where: ^는 쓰지 않고 위첨자로: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(t.contains('+ −'), isFalse, reason: '$where: + − 겹침: $t');
  expect(t.contains('− −'), isFalse, reason: '$where: − − 겹침: $t');
  expect(RegExp(r'[0-9]\*\*|x\^').hasMatch(t), isFalse, reason: '$where: 거듭제곱은 위첨자: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('Aᶜ') || t.contains('A^c'), isFalse, reason: '$where: 여집합 표기 금지: $t');
  expect(RegExp(r'√(?!\{)').hasMatch(t), isFalse, reason: '$where: 근호는 √{…}로: $t');
  expect(RegExp(r'습니다|합니다|입니다').hasMatch(t), isFalse, reason: '$where: 해요체로: $t');
  expect(RegExp(r'은덕|흑설|은설|고양이 귀').hasMatch(t), isFalse, reason: where);
  for (final m in RegExp(r'(\d)\)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) { '은' || '는' => bat ? '은' : '는', '을' || '를' => bat ? '을' : '를', '과' || '와' => bat ? '과' : '와', _ => bat ? '이' : '가' };
    expect(j, want, reason: '$where: ${m.group(0)} (괄호 뒤 받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(이에요|예요)').allMatches(t)) {
    final want = _digitBatchim(m.group(1)!) ? '이에요' : '예요';
    expect(m.group(2), want, reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) { '은' || '는' => bat ? '은' : '는', '을' || '를' => bat ? '을' : '를', '과' || '와' => bat ? '과' : '와', _ => bat ? '이' : '가' };
    expect(j, want, reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
}

/// 보기 글의 실수 값(정수 · 분수 · 근호 · π · 도). 읽을 수 없으면 null.
double? _val(String s) => choiceValue(s);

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
  } else {
    expect(c.toSet().length, c.length, reason: '$where: 보기 중복 ${p.prompt} $c');
    expect(c.where((e) => e == p.answer).length, 1, reason: '$where: 정답이 보기에 정확히 한 번 ${p.prompt} $c / ${p.answer}');
    if (p.ox) {
      expect(c, ElemProblem.oxChoices, reason: where);
      expect(RegExp(r'다\.( \(단, [^()]*(\([^()]*\)[^()]*)*\))?$').hasMatch(p.prompt.trimRight()), isTrue, reason: '$where: O/X 문장은 ~다.: ${p.prompt}');
    } else {
      expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
      if (RegExp(r'^−?\{\d+/\d+\}$').hasMatch(p.answer)) {
        expect(p.prompt.contains('(기약분수로)'), isTrue, reason: '$where: 분수 정답 표기 안내: ${p.prompt}');
        final m = RegExp(r'\{(\d+)/(\d+)\}').firstMatch(p.answer)!;
        expect(gcd(int.parse(m[1]!), int.parse(m[2]!)), 1, reason: '$where: 기약분수: ${p.answer}');
      }
      final hap = p.prompt.contains('ㄱ.') || p.prompt.contains('풀이 1');
      final vals = [for (final x in c) _val(x)];
      if (!hap && vals.every((v) => v != null)) {
        for (var i = 1; i < vals.length; i++) {
          expect(vals[i]! > vals[i - 1]!, isTrue, reason: '$where: 실수 보기는 오름차순 $c');
        }
      }
    }
  }
  _checkFigure(p, where);
}

/// 문제 그림의 이름 있는 점(대문자로 시작, O 제외)은 문제 글에 나와야 한다.
void _checkFigure(ElemProblem p, String where) {
  final f = p.figure;
  if (f is! ElemGeoFigure) return;
  for (final (name, _, _) in f.points) {
    if (name.isEmpty || name == 'O') continue;
    if (name[0].toUpperCase() != name[0] || name[0].toLowerCase() == name[0]) continue;
    expect(p.prompt.contains(name), isTrue, reason: '$where: 문제 그림의 점 $name이 문제 글에 없음(해설 그림으로): ${p.prompt}');
  }
}

void _noDuplicateStem(List<ElemProblem> set, String where) {
  final stems = [for (final p in set) '${p.prompt}#${elemFigureKey(p.figure)}'];
  expect(stems.toSet().length, stems.length, reason: '$where: 같은 문제가 두 번 나옴');
}

Map<String, Object?> _json(ElemProblem p, String unit, String stage, int seed) => {
      'unit': unit,
      'stage': stage,
      'seed': seed,
      'prompt': p.prompt,
      'answer': p.answer,
      'choices': p.choices,
      'ox': p.ox,
      'explanation': p.explanation,
      'figure': p.figure == null ? null : elemFigureKey(p.figure),
      'solution': p.solutionFigure == null ? null : elemFigureKey(p.solutionFigure),
    };

List<(String, ElemStage)> _allStages(ElemUnit u, ElemAdvancedLadder l) => [
      for (final t in u.allTrees)
        for (final s in t.stages) (s.id, s),
      for (final step in l.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(u.trees.first, step).stages.single),
    ];

void main() {
  group('등록', () {
    test('단원 3개 · 고3 코스(grade 12) · 사다리 Lv 2~4 · 선수 단원', () {
      expect(ElemCourses.forGrade(12), same(high3Course));
      final ids = high3Course.units.map((u) => u.id).toList();
      expect(ids, containsAllInOrder(['h3-conic', 'h3-vec', 'h3-space']));
      for (final (u, l, id, trees, titles) in _units) {
        expect(u.id, id);
        expect(u.grade, 12);
        expect(u.term, 2);
        expect(u.trees.map((t) => t.id), trees);
        expect(u.trees.map((t) => t.title), titles);
        expect(u.applied.stages.length, 5, reason: '$id 응용 5유형');
        for (final t in u.trees) {
          expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
          expect(t.stages.first.kind, ElemStageKind.conceptCheck);
        }
        expect(ElemAdvancedRegistry.forUnit(id), same(l));
        expect(ElemAdvancedRegistry.forTree(trees.first), same(l));
        expect(l.steps.map((s) => s.level), [ElemAdvancedLevel.applied, ElemAdvancedLevel.deep, ElemAdvancedLevel.top]);
        expect(l.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2']);
        expect(l.steps.map((s) => s.seconds), [80, 100, 120]);
        expect(ElemAdvancedRegistry.high, contains(l));
        final pre = ElemPrereqMap.lowerUnits[id]!;
        expect(ElemPrereqMap.lowerOf(id).length, pre.length, reason: '$id 선수 단원 id가 모두 실제 단원');
      }
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      // 진행 키(트리 ID)는 다른 단원과 겹치지 않는다.
      final all = [for (final c in [10, 11, 12]) ...?ElemCourses.forGrade(c)?.units.expand((u) => u.allTrees).map((t) => t.id)];
      expect(all.toSet().length, all.length, reason: '트리 ID 중복');
    });
  });

  for (final (u, l, mdName, _, _) in _units) {
    group('${u.title} 문항', () {
      void runStage(ElemStage stage, String where, {int seeds = 12}) {
        for (var seed = 0; seed < seeds; seed++) {
          final set = stage.buildSet(Random(seed));
          expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
          _noDuplicateStem(set, '$where seed $seed');
          for (final p in set) {
            _checkShape(p, where);
          }
        }
        final big = stage.buildSet(Random(99), count: 30);
        expect(big.length, 30, reason: '$where: 30문항 회');
        _noDuplicateStem(big, '$where 30');
      }

      test('소단원 연습 · 응용 · 심화 단계 문항 모양', () {
        for (final (name, s) in _allStages(u, l)) {
          runStage(s, name);
        }
      });

      test('개념 원고: 트리마다 인트로 · 4 Step · 조심할 점 · docs와 assets가 같음', () {
        for (final t in u.trees) {
          expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
        }
        final file = File('docs/elementary_concepts/$mdName.md');
        final asset = File('assets/elementary_concepts/$mdName.md');
        expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
        final md = file.readAsLinesSync();
        var unsure = 0, careful = 0;
        for (final line in md) {
          if (line.startsWith('반응 잘 모르겠다:')) unsure++;
          if (line.startsWith('호롱: 조심!')) careful++;
          if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#')) continue;
          _checkText(line, '$mdName 원고');
          expect(line.startsWith('주의:'), isFalse, reason: line);
        }
        final n = u.trees.length;
        expect(unsure, greaterThanOrEqualTo(n), reason: '원고 O/X 물음마다 「잘 모르겠다」 반응');
        expect(careful, 4 * n, reason: 'Step마다 조심할 점');
        expect(md.where((l) => l.startsWith('## 인트로')).length, n, reason: '트리마다 인트로');
        expect(md.where((l) => l.startsWith('## Step ')).length, 4 * n, reason: '트리마다 4 Step');
      });

      test('심화 요령 원고 글 모양', () {
        for (final step in l.steps) {
          expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
          for (final line in step.guideSource.split('\n')) {
            expect(line.startsWith('주의:'), isFalse, reason: line);
            if (line.startsWith('@') || line.startsWith('#')) continue;
            _checkText(line, 'Lv ${step.level.number} 요령');
          }
        }
      });

      test('개념 이해: O/X(잘 모르겠다)와 5지선다가 섞이고 O 비율 40~60%', () {
        for (final t in u.trees) {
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
          expect(o / ox, inInclusiveRange(0.4, 0.6), reason: '${t.id} O 비율 ${o / ox}');
        }
      });

      test('5지선다 정답 번호가 고르게 퍼지고, 정답이 유독 긴 보기가 아니다', () {
        final pos = List.filled(5, 0);
        var longest = 0, total = 0;
        for (final (_, s) in _allStages(u, l)) {
          for (var seed = 0; seed < 6; seed++) {
            for (final p in s.buildSet(Random(seed), count: 30)) {
              final c = p.choices;
              if (c == null || p.ox || p.prompt.contains('ㄱ.') || p.prompt.contains('풀이 1')) continue;
              total++;
              pos[c.indexOf(p.answer)]++;
              final others = [for (final x in c) if (x != p.answer) x.length];
              if (p.answer.length > others.reduce(max) + 2) longest++;
            }
          }
        }
        expect(total, greaterThan(50));
        for (var i = 0; i < 5; i++) {
          expect(pos[i] / total, inInclusiveRange(0.08, 0.34), reason: '정답 번호 분포 $pos');
        }
        expect(longest / total, lessThan(0.12), reason: '정답만 유독 긴 보기 $longest / $total');
      });

      test('심화: 합답형 · 풀이 비교 · 발상 트리거, 틀린 풀이 값은 정답과 다르다', () {
        for (final step in l.steps) {
          final stage = ElemAdvanced.treeFor(u.trees.first, step).stages.single;
          final set = stage.buildSet(Random(3), count: 30);
          expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue, reason: 'Lv ${step.level.number} 합답형');
          expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: 'Lv ${step.level.number} 풀이 비교');
          expect(set.every((p) => p.explanation.contains('발상 트리거')), isTrue, reason: 'Lv ${step.level.number} 발상 트리거');
          for (var seed = 0; seed < 10; seed++) {
            for (final p in stage.buildSet(Random(seed), count: 30)) {
              if (p.prompt.contains('ㄱ.')) {
                expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
              }
              if (!p.prompt.contains('풀이 1')) continue;
              final ans = RegExp(r'답은 (.+?)(이에요|예요)').firstMatch(p.explanation)!.group(1)!;
              final lines = p.prompt.split('\n').where((x) => x.startsWith('풀이 ')).toList();
              expect(lines.length, 2, reason: p.prompt);
              for (final x in lines) {
                final last = RegExp(r'= ([^=]+?)이다\.$').firstMatch(x)!.group(1)!;
                final ok = p.answer == '두 풀이 모두 옳다.' || (p.answer == '풀이 1만 옳다.' && x.startsWith('풀이 1')) || (p.answer == '풀이 2만 옳다.' && x.startsWith('풀이 2'));
                expect(last == ans, ok, reason: '${p.answer}\n$x\n답 $ans');
              }
            }
          }
        }
      });

      test('대단원 평가 하 · 중 · 상 20문항', () {
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 4; seed++) {
            final set = ElemUnitExam.build(u, l, d, Random(seed));
            expect(set.length, ElemUnitExam.questionCount, reason: d.name);
            expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
            _noDuplicateStem(set, 'exam-${d.name}');
            for (final p in set) {
              _checkShape(p, 'exam-${d.name}');
            }
          }
        }
      });

      test('읽어 주기에서 기호(⃗ · ^ · |)가 남지 않는다', () {
        for (final (_, s) in _allStages(u, l)) {
          for (final p in s.buildSet(Random(1), count: 30)) {
            for (final t in [p.prompt, p.explanation]) {
              final spoken = elemSpeechText(t);
              expect(spoken.contains('\u20D7'), isFalse, reason: '$t → $spoken');
              expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
            }
          }
        }
      });

      test('검산용 문항 내보내기(H3_GEO_DUMP가 있을 때만)', () {
        final dir = Platform.environment['H3_GEO_DUMP'];
        if (dir == null || dir.isEmpty) return;
        final seeds = int.tryParse(Platform.environment['H3_GEO_SEEDS'] ?? '') ?? 40;
        final out = <Map<String, Object?>>[];
        for (final (name, s) in _allStages(u, l)) {
          for (var seed = 0; seed < seeds; seed++) {
            try {
              for (final p in s.buildSet(Random(seed), count: 30)) {
                out.add(_json(p, u.id, name, seed));
              }
            } catch (e) {
              out.add({'unit': u.id, 'stage': name, 'seed': seed, 'error': '$e'});
            }
          }
        }
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 10; seed++) {
            try {
              for (final p in ElemUnitExam.build(u, l, d, Random(seed))) {
                out.add(_json(p, u.id, 'exam-${d.name}', seed));
              }
            } catch (e) {
              out.add({'unit': u.id, 'stage': 'exam-${d.name}', 'seed': seed, 'error': '$e'});
            }
          }
        }
        File('$dir/${u.id}.json').writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
      });
    });
  }

  group('표기 · 읽어 주기', () {
    testWidgets('화면: 벡터 화살표 위젯 · 분수 안의 벡터', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            child: elemMathText('${vv('a')} + ${vv('AB')} = (2, −1)이고 cos θ = {${vdot('a', 'b')}/${vabs('a')}${vabs('b')}}', style: const TextStyle(fontSize: 24, color: Colors.black)),
          ),
        ),
      ));
      await tester.pump();
      expect(find.byType(ElemVectorText), findsNWidgets(6));
      expect(tester.takeException(), isNull);
      final shown = [for (final w in tester.widgetList<RichText>(find.byType(RichText))) w.text.toPlainText()].join('|');
      expect(shown.contains('\u20D7'), isFalse, reason: shown);
    });

    test('읽어 주기: 벡터 · 크기 · 내적', () {
      expect(elemGeoSpoken('${vv('a')} + ${vv('b')}').contains('벡터 a'), isTrue);
      expect(elemSpeechText('${vabs('AB')} = 5').contains('벡터 AB의 크기'), isTrue);
      expect(elemSpeechText('${vdot('a', 'b')} = 3').contains('내적'), isTrue);
      expect(elemGeoSpoken('정답이에요!'), '정답이에요!');
      expect(elemSpokenMath(vv('OP')).contains('벡터 OP'), isTrue);
    });

    test('도구: 벡터 글 · 조사 · 보기 값', () {
      expect(vv('a'), 'a\u20D7');
      expect(vlin([(2, 'a'), (-3, 'b')]), '2${vv('a')} − 3${vv('b')}');
      expect(comp([2, -1]), '(2, −1)');
      expect(jyo('3'), '3이에요.');
      expect(jyo('2'), '2예요.');
      expect(jyo('√{5}'), '√{5}예요.');
      expect(jyo('(1, 3)'), '(1, 3)이에요.');
      expect(jeul(vv('a')), '${vv('a')}를');
      expect(jeul(vv('AB')), '${vv('AB')}를');
      expect(choiceValue('{3√{2}/2}'), closeTo(3 * sqrt(2) / 2, 1e-9));
      expect(choiceValue('−{1/3}'), closeTo(-1 / 3, 1e-9));
      expect(choiceValue('{π/3}'), closeTo(pi / 3, 1e-9));
    });
  });
}
