// 중3 단원 공통 검사(단원 테스트 파일에서 부른다).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid2_geo_test_kit.dart';
import 'mid3_qfn_verify.dart';
import 'mid3_test_kit.dart';

ElemLessonPlan _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;

/// 수 뒤 조사 검사용: 근호 · 분수 괄호를 벗겨 읽는 끝소리만 남긴다(√{12}는 → 12는, {3/4}은 → 3은).
String _plainForJosa(String t) => t
    .replaceAll(RegExp(r'\^\{\d+\}'), '의 제곱')
    .replaceAllMapped(RegExp(r'√\{([^{}]+)\}'), (m) => m[1]!)
    .replaceAllMapped(RegExp(r'\{([^{}/]+)/([^{}/]+)\}'), (m) => m[1]!)
    .replaceAllMapped(RegExp(r'\{([^{}]+)\}'), (m) => m[1]!);

void mid3UnitChecks({
  required String unitId,
  required String title,
  required List<String> treeIds,
  required String appliedId,
  required List<String> codes,
  required Set<String> legacy,
  required List<String> prereqLabels,
  required String internalCode,
  String? Function(ElemProblem) verify = verify3,
  bool requireTypedRadical = true,
  int term = 1,
  String? Function(ElemProblem)? figureCheck,
}) {
  final u = ElemCourses.forGrade(9)!.units.firstWhere((u) => u.id == unitId);

  test('$title: 단원 · 트리 · 성취기준 · 기존 레벨 연결 · 선수 단원', () {
    expect(u.title, title);
    expect(u.grade, 9);
    expect(u.term, term);
    expect(u.trees.map((t) => t.id), treeIds);
    expect(u.applied.id, appliedId);
    expect(u.achievementCodes, codes);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), legacy);
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8, 9])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != unitId) for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty, reason: '다른 단원과 겹치는 레벨');
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf(unitId).map((e) => e.label), prereqLabels);
  });

  test('$title: 정답 전수 대조(화면 글의 수식을 직접 계산), 고르기는 맞는 보기가 하나뿐', () {
    final bad = <String>[];
    var count = 0, typedRad = 0;
    for (final (s, p) in unit9(unitId, 4)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer));
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
        expect(p.choices!.length, greaterThanOrEqualTo(2));
      } else {
        expect(RegExp(r'^(−?\d*√\{\d+\}|-?\d{1,5}|-?\d+/\d+)$').hasMatch(p.answer), isTrue, reason: '${s.id} 칠 수 있는 답 ${p.answer}');
        if (p.answer.contains('√')) {
          typedRad++;
          expect(p.extraKeys, contains('√'), reason: '√ 키');
        }
      }
      String? why;
      try {
        why = verify(p);
      } catch (e) {
        why = '검산 오류 $e';
      }
      if (why != null) bad.add('${s.id}: ${p.prompt} => ${p.answer} ${p.choices ?? ''} :: $why');
    }
    expect(count, greaterThan(1000));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
    if (requireTypedRadical) expect(typedRad, greaterThan(0), reason: '√ 키로 치는 답이 있어야');
  });

  test('$title: 검산기가 틀린 답을 잡아낸다(정답을 바꾸면 실패)', () {
    var caught = 0, tried = 0;
    for (final (_, p) in unit9(unitId, 1)) {
      if (p.isChoice) {
        final wrong = p.choices!.firstWhere((c) => c != p.answer);
        final w = ElemProblem(prompt: p.prompt, answer: wrong, explanation: '', choices: p.choices, figure: p.figure, choiceFigures: p.choiceFigures);
        tried++;
        if (verify(w) != null) caught++;
      } else if (RegExp(r'^-?\d+$').hasMatch(p.answer)) {
        final w = ElemProblem(prompt: p.prompt, answer: '${int.parse(p.answer) + 1}', explanation: '', figure: p.figure);
        tried++;
        if (verify(w) != null) caught++;
      } else if (RegExp(r'^-?\d+/\d+$').hasMatch(p.answer)) {
        final w = ElemProblem(prompt: p.prompt, answer: p.answer.replaceFirstMapped(RegExp(r'(\d+)/'), (m) => '${int.parse(m[1]!) + 1}/'), explanation: '', figure: p.figure);
        tried++;
        if (verify(w) != null) caught++;
      } else if (p.answer.contains('√')) {
        final w = ElemProblem(prompt: p.prompt, answer: p.answer.replaceFirstMapped(RegExp(r'\{(\d+)\}'), (m) => '{${int.parse(m[1]!) + 1}}'), explanation: '');
        tried++;
        if (verify(w) != null) caught++;
      }
    }
    expect(tried, greaterThan(100));
    expect(caught, tried);
  });

  test('$title: 세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 31 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            expect(set.map((p) => '${p.prompt}|${p.choices}').toSet().length, n, reason: '${s.id} $n문제 글 중복');
          }
        }
      }
    }
  });

  test('$title: 무리수 표기 — √는 언제나 √{…}(가로 막대), 칠 수 있는 근호 답은 가장 간단한 꼴, 분모에 근호 없음', () {
    for (final (s, p) in unit9(unitId, 3)) {
      final shown = [p.prompt, p.explanation, p.answer, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|−-|\+ −|√(?!\{)|\{\}|(?<!\d)1√').hasMatch(all.replaceAll(RegExp(r'\n'), ' ')), isFalse, reason: '${s.id}: $all');
      expect(all.contains('  ') && !p.prompt.contains(',  '), isFalse, reason: '${s.id} 빈칸 두 개: $all');
      // 괄호 짝
      for (final t in shown) {
        var d = 0;
        for (final c in t.split('')) {
          if (c == '{') d++;
          if (c == '}') d--;
          expect(d, greaterThanOrEqualTo(0), reason: t);
        }
        expect(d, 0, reason: '${s.id} 괄호 짝: $t');
      }
      if (!p.isChoice) expect(simplestForm(p.answer), isNull, reason: '${s.id} ${p.answer}');
      // 고르기의 정답도 근호 안이 가장 작은 자연수이고 분모에 근호가 없다(유리화 · 간단히 문제).
      if (p.isChoice && RegExp(r'유리화하면|간단히 하면|계산하면').hasMatch(p.prompt)) {
        expect(simplestForm(p.answer), isNull, reason: '${s.id} ${p.answer}');
      }
      for (final t in shown) {
        expect(numJosa(_plainForJosa(t)), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp('M-[A-Z]+-\\d|M3-|$internalCode|중3-').hasMatch(all), isFalse, reason: '내부 코드: $all');
      // 화면 글의 빼기 · 음수는 언제나 − (치는 답만 숫자판의 -).
      expect([p.prompt, p.explanation, ...?p.choices].any((t) => t.contains('-')), isFalse, reason: '${s.id} 하이픈: $all');
    }
  });

  test('$title: 그림이 실제 모양과 맞는다', () {
    for (final (s, p) in unit9(unitId, 3)) {
      // 통계처럼 도형 · 좌표평면이 아닌 그림을 쓰는 단원은 단원 전용 그림 검사로 본다.
      if (figureCheck != null) {
        expect(figureCheck(p), isNull, reason: '${s.id} ${p.prompt}');
        continue;
      }
      expect(choiceFiguresProblem(p), isNull, reason: '${s.id} 보기 그림 ${p.prompt}');
      final f = p.figure;
      if (f == null) continue;
      if (f is ElemPlaneFigure) {
        expect(planeFigureProblem(f, answer: p.answer), isNull, reason: '${s.id} ${p.prompt}');
        continue;
      }
      expect(f, isA<ElemGeoFigure>());
      expect(geoFigureProblem(f as ElemGeoFigure), isNull, reason: '${s.id} ${p.prompt}');
      expect(f.sideLabels.any((l) => l.$3 == p.answer || l.$3 == '${p.answer} cm'), isFalse, reason: '답이 그림에 ${p.prompt}');
    }
  });

  test('$title: 개념 원고 — 트리마다 인트로 + Step 6, 왜 그런지 · 오개념 · Step마다 확인 물음 하나, 그림', () {
    for (final t in u.trees) {
      final plan = _plan(t);
      expect(plan.steps.where((st) => st.isIntro).length, 1, reason: t.id);
      final steps = plan.steps.where((st) => !st.isIntro).toList();
      expect(steps.length, 6, reason: t.id);
      expect(steps.where((st) => st.title.contains('오개념')).length, greaterThanOrEqualTo(1), reason: t.id);
      expect(steps.where((st) => st.title.contains('왜 그런지')).length, greaterThanOrEqualTo(1), reason: t.id);
      final beats = [for (final st in steps) ...st.beats];
      expect(beats.any((b) => b.student), isTrue, reason: '${t.id} 대화');
      var withFig = 0;
      for (final st in steps) {
        final prompts = [for (final b in st.beats) if (b.prompt != null) b.prompt!];
        expect(prompts.length, 1, reason: '${t.id} ${st.title} 확인 물음');
        final pr = prompts.single;
        if (pr.isChoice) {
          expect(pr.choices, contains(pr.answer), reason: '${t.id} ${st.title}');
        } else {
          // 개념 화면 숫자판에는 √ 키가 없으니 근호 답은 보기로만 낸다.
          expect(pr.answer.contains('√'), isFalse, reason: '${t.id} ${st.title}');
          expect(RegExp(r'^-?\d+(\.\d+)?$|^\d+/\d+$').hasMatch(pr.answer), isTrue, reason: '${t.id} ${st.title} ${pr.answer}');
        }
        final figs = [for (final b in st.beats) if (b.figure != null) b.figure!];
        if (figs.isNotEmpty) withFig++;
        for (final f in figs.whereType<ElemGeoFigure>()) {
          expect(geoFigureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        for (final f in figs.whereType<ElemPlaneFigure>()) {
          expect(planeFigureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        // 표는 모든 줄의 칸 수가 머리줄과 같아야 화면에 구멍 없이 그려진다.
        for (final f in figs.whereType<ElemTableFigure>()) {
          for (final row in f.rows) {
            expect(row.length, f.header.length, reason: '${t.id} ${st.title} 표 칸 수: $row');
          }
        }
      }
      expect(withFig, 6, reason: '${t.id} Step마다 그림');
      // 원고 글의 근호도 모두 √{…}.
      final text = [
        for (final st in plan.steps)
          for (final b in st.beats) ...[b.speech, b.boardExpr, b.boardWork, b.boardRule, b.prompt?.question ?? '', ...?b.prompt?.choices],
      ].join(' ');
      // 기호 자체를 가리키는 말(「기호 √를」 「근호 √는」)만 막대 없이 쓴다.
      expect(RegExp(r'√(?!\{|[는를가이])').hasMatch(text), isFalse, reason: t.id);
    }
  });

  test('$title: 읽어주기 — 근호 · 분수 · 기호를 우리말로, 어색한 기호 없이', () {
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□√±]|  |,\s*,');
    final bad = <String>[];
    for (final (_, p) in unit9(unitId, 2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}
