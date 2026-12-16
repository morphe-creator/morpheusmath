// 고3 「인공지능 수학」(인공지능과 수학 · 자료의 표현 · 분류와 예측 · 최적화와 의사결정) 학습소 검증.
//
// - 단원 4개 × 소단원(개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 grade 12 · 심화 사다리 Lv 2~4 · 선수 단원)
// - 개념 원고: 트리마다 인트로 + 5 Step, Step마다 조심할 점, 호롱이 묻고 학생이 버튼으로 고르는 물음이 넉넉한지,
//   O/X 물음마다 「잘 모르겠다」 반응, 단원 중간 AI 실험(픽셀 · 스팸 필터 · 경사하강법) 페이지
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지(O 비율 40~60%), 한 세트 안에 같은 문제가 없는지
// - 심화 Lv 2~4에 합답형 · 풀이 비교 · 발상 트리거 · (왜 이렇게 풀까요? · 다른 풀이와 비교 · 앞 개념 연결)
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - 보기: 실수 보기는 오름차순, 분수 정답은 「(기약분수로)」, 정답 번호가 한쪽에 몰리지 않음
//   (모든 문항의 수학 검산은 H3_AI_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_data_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_intro_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_opt_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_pred_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_data.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_intro.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_opt.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_pred.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_ai_lab.dart';

/// (단원, 사다리, 원고 이름, 소단원 ID, 소단원 제목, 성취기준 코드 머리)
final List<(ElemUnit, ElemAdvancedLadder, String, List<String>, List<String>)> _units = [
  (unitH3AiIntro, h3AiIntroLadder, 'h3-ai-intro', ['고3-AI기초-01', '고3-AI기초-02'], ['데이터를 수로 나타내기', '가중합으로 판단하기']),
  (unitH3AiData, h3AiDataLadder, 'h3-ai-data', ['고3-AI자료-01', '고3-AI자료-02', '고3-AI자료-03'], ['텍스트 빈도 벡터', '이미지 픽셀 행렬', '내적과 코사인 유사도']),
  (unitH3AiPred, h3AiPredLadder, 'h3-ai-pred', ['고3-AI예측-01', '고3-AI예측-02', '고3-AI예측-03'], ['최소제곱 추세선', '조건부확률과 베이즈 분류', '의사결정트리와 정보 이득']),
  (unitH3AiOpt, h3AiOptLadder, 'h3-ai-opt', ['고3-AI최적-01', '고3-AI최적-02', '고3-AI최적-03'], ['손실함수와 평균제곱오차', '경사하강법과 학습률', '지역 최솟값 주의']),
];

/// 단원 중간 AI 실험 페이지가 들어간 소단원.
const Map<String, (String, String)> _labs = {
  'h3-ai-data': ('고3-AI자료-02', H3AiLabKinds.pixel),
  'h3-ai-pred': ('고3-AI예측-02', H3AiLabKinds.spam),
  'h3-ai-opt': ('고3-AI최적-02', H3AiLabKinds.descent),
};

ElemLessonPlan _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;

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

final _innerCode = RegExp(r'H3-|h3-|고3-AI|[A-Z]{2,}-\d');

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
  expect(RegExp(r'은덕|흑설|은설|고양이 귀').hasMatch(t), isFalse, reason: '$where: 옛 캐릭터 이름: $t');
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
double? _val(String s) {
  var t = s.trim();
  var sign = 1.0;
  if (t.startsWith('−')) {
    sign = -1;
    t = t.substring(1);
  }
  if (RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) return sign * double.parse(t);
  final m = RegExp(r'^\{(\d+)/(\d+)\}$').firstMatch(t);
  if (m != null) return sign * int.parse(m[1]!) / int.parse(m[2]!);
  return null;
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
      'kind': H3AiAudit.log[p.prompt]?.$1,
      'data': H3AiAudit.log[p.prompt] == null ? null : _plain(H3AiAudit.log[p.prompt]!.$2),
    };

Object? _plain(Object? x) => switch (x) {
      Fr f => {'fr': [f.n, f.d]},
      List l => [for (final e in l) _plain(e)],
      int() || double() || bool() || String() || null => x,
      _ => '$x',
    };

List<(String, ElemStage)> _allStages(ElemUnit u, ElemAdvancedLadder l) => [
      for (final t in u.allTrees)
        for (final s in t.stages) (s.id, s),
      for (final step in l.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(u.trees.first, step).stages.single),
    ];

void main() {
  group('등록', () {
    test('단원 4개 · 고3 코스(grade 12) · 사다리 Lv 2~4 · 선수 단원 · 진행 키', () {
      expect(ElemCourses.forGrade(12), same(high3Course));
      final ids = high3Course.units.map((u) => u.id).toList();
      expect(ids, containsAllInOrder(['h3-ai-intro', 'h3-ai-data', 'h3-ai-pred', 'h3-ai-opt']));
      expect(ids.toSet().length, ids.length, reason: '단원 id 중복 없음');
      for (final (u, l, id, trees, titles) in _units) {
        expect(u.id, id);
        expect(u.grade, 12);
        expect(u.term, 2);
        expect(u.trees.map((t) => t.id), trees);
        expect(u.trees.map((t) => t.title), titles);
        expect(u.applied.stages.length, 5, reason: '$id 응용 5유형');
        expect(u.achievementCodes, isNotEmpty);
        for (final c in u.achievementCodes) {
          expect(RegExp(r'^12인수(?:01-0[1-3]|02-0[1-3]|03-0[1-3]|04-0[1-4]|05-0[1-2])$').hasMatch(c), isTrue, reason: c);
        }
        for (final t in u.trees) {
          expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
          expect(t.stages.first.kind, ElemStageKind.conceptCheck);
        }
        expect(ElemAdvancedRegistry.forUnit(id), same(l));
        expect(ElemAdvancedRegistry.forTree(trees.first), same(l));
        expect(l.steps.map((s) => s.level), [ElemAdvancedLevel.applied, ElemAdvancedLevel.deep, ElemAdvancedLevel.top]);
        expect(l.steps.map((s) => s.level.number), [2, 3, 4], reason: 'Lv5 자리는 비워 둠');
        expect(l.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2']);
        expect(l.steps.map((s) => s.seconds), [80, 100, 120]);
        expect(ElemAdvancedRegistry.high, contains(l));
        final pre = ElemPrereqMap.lowerUnits[id]!;
        expect(ElemPrereqMap.lowerOf(id).length, pre.length, reason: '$id 선수 단원 id가 모두 실제 단원');
      }
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      final all = [for (final c in [10, 11, 12]) ...?ElemCourses.forGrade(c)?.units.expand((u) => u.allTrees).map((t) => t.id)];
      expect(all.toSet().length, all.length, reason: '트리 ID(진행 키) 중복');
      final types = [for (final c in [10, 11, 12]) ...?ElemCourses.forGrade(c)?.units.expand((u) => u.allTrees).expand((t) => t.stages).map((s) => s.typeId)];
      expect(types.toSet().length, types.length, reason: '유형 ID 중복');
    });

    test('2022 성취기준 연결과 새 개념·탐구가 등록된 원고에 존재', () {
      final unitList = [unitH3AiIntro, unitH3AiData, unitH3AiPred, unitH3AiOpt];
      final standardIds = unitList.expand((u) => u.achievementCodes).toSet();
      const counts = [3, 3, 3, 4, 2];
      expect(standardIds, {
        for (var unit = 1; unit <= counts.length; unit++)
          for (var k = 1; k <= counts[unit - 1]; k++) '12인수0$unit-0$k',
      });
      final data = unitH3AiData.trees.map(_plan).expand((plan) => plan.steps);
      expect(data.any((s) => s.title.contains('공통 단어로 유사도')), isTrue);
      expect(data.any((s) => s.beats.any((b) => b.speech.contains('해밍 거리'))), isTrue);
      final optional = [
        for (final unit in unitList)
          for (final tree in unit.trees)
            ..._plan(tree).supplements.map((s) => s.title),
      ];
      expect(optional, containsAll(['학습 방식과 데이터의 빈틈', '생활 속 예측 미니 탐구']));
    });

    test('페이지 형식 「AI 실험」 등록', () {
      final spec = ElemPageTypes.specOf(ElemPageTypes.aiLab);
      expect(spec.key, ElemPageTypes.aiLab);
      expect(ElemPageTypes.resolve('AI 실험'), ElemPageTypes.aiLab);
      expect(spec.label, 'AI 실험');
      expect(spec.fieldTags, {'AI실험': 'lab'});
      expect(spec.requiredFields, ['lab']);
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

      test('개념 원고: 트리마다 인트로 · 5 Step · 조심할 점 · docs와 assets가 같음', () {
        final file = File('docs/elementary_concepts/$mdName.md');
        final asset = File('assets/elementary_concepts/$mdName.md');
        expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
        final md = file.readAsLinesSync();
        var unsure = 0, careful = 0, oxAsk = 0;
        for (final line in md) {
          if (line.startsWith('반응 잘 모르겠다:')) unsure++;
          if (line.startsWith('호롱: 조심!')) careful++;
          if (line.startsWith('보기:') && line.contains('O | X | 잘 모르겠다')) oxAsk++;
          if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#')) continue;
          _checkText(line, '$mdName 원고');
          expect(line.startsWith('주의:'), isFalse, reason: line);
        }
        final n = u.trees.length;
        expect(md.where((l) => l.startsWith('@tree ')).map((l) => l.substring(6).trim()), u.trees.map((t) => t.id), reason: '@tree 순서');
        expect(unsure, oxAsk, reason: 'O/X 물음마다 「잘 모르겠다」 반응');
        expect(unsure, greaterThanOrEqualTo(n));
        expect(careful, 5 * n, reason: 'Step마다 조심할 점');
        expect(md.where((l) => l.startsWith('## 인트로')).length, n, reason: '트리마다 인트로');
        expect(md.where((l) => l.startsWith('## Step ')).length, 5 * n, reason: '트리마다 5 Step');
      });

      test('개념 정리는 대화형: 호롱이 묻고 학생이 버튼으로 고른다', () {
        for (final t in u.trees) {
          final plan = _plan(t);
          final main = plan.steps.where((s) => !s.isIntro && !s.isSupplement).toList();
          expect(main.length, 5, reason: t.id);
          final prompts = [for (final s in plan.steps) for (final b in s.beats) if (b.prompt != null) b.prompt!];
          expect(prompts.length, greaterThanOrEqualTo(8), reason: '${t.id} 호롱 물음 수');
          expect(prompts.where((p) => p.isChoice).length / prompts.length, greaterThanOrEqualTo(0.7), reason: '${t.id} 버튼으로 고르는 물음 비율');
          for (final s in main) {
            expect(s.beats.any((b) => b.prompt != null), isTrue, reason: '${t.id} ${s.title}: Step마다 물음 하나 이상');
          }
          for (final p in prompts) {
            if (p.isChoice) {
              expect(p.choices, contains(p.answer), reason: '${t.id}: ${p.question}');
              expect(p.choices.toSet().length, p.choices.length, reason: '${t.id}: ${p.question}');
              // 개념 화면 보기 버튼은 폭 80이라 글 보기는 짧게(공백 빼고 6자 이하).
              for (final c in p.choices) {
                if (RegExp('[가-힣]').hasMatch(c)) {
                  expect(c.replaceAll(' ', '').length, lessThanOrEqualTo(6), reason: '${t.id}: 보기 「$c」가 길어 버튼에서 너무 작아져요');
                }
              }
            }
          }
          final lab = _labs[u.id];
          final labSteps = main.where((s) => s.type == ElemPageTypes.aiLab).toList();
          if (lab != null && lab.$1 == t.id) {
            expect(labSteps.length, 1, reason: '${t.id} AI 실험 페이지');
            expect(labSteps.single.fields['lab'], lab.$2);
            expect(main.indexOf(labSteps.single), inInclusiveRange(1, 3), reason: '실험은 단원 중간에');
          } else {
            expect(labSteps, isEmpty, reason: t.id);
          }
        }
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

      test('심화: 합답형 · 풀이 비교 · 발상 트리거 · 해설 세 칸, 틀린 풀이 값은 정답과 다르다', () {
        for (final step in l.steps) {
          final stage = ElemAdvanced.treeFor(u.trees.first, step).stages.single;
          final set = stage.buildSet(Random(3), count: 30);
          final lv = 'Lv ${step.level.number}';
          expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue, reason: '$lv 합답형');
          expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '$lv 풀이 비교');
          expect(set.every((p) => p.explanation.contains('발상 트리거')), isTrue, reason: '$lv 발상 트리거');
          expect(set.any((p) => p.explanation.contains('왜 이렇게 풀까요?') && p.explanation.contains('다른 풀이와 비교:') && p.explanation.contains('앞 개념 연결:')), isTrue,
              reason: '$lv 해설 세 칸');
          for (var seed = 0; seed < 10; seed++) {
            for (final p in stage.buildSet(Random(seed), count: 30)) {
              if (p.prompt.contains('ㄱ.')) {
                expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
              }
              if (!p.prompt.contains('풀이 1')) continue;
              expect(p.explanation.contains('두 풀이 비교:'), isTrue, reason: p.explanation);
              final ans = RegExp(r'답은 (.+?)(이에요|예요)\.').firstMatch(p.explanation)!.group(1)!;
              final lines = p.prompt.split('\n').where((x) => x.startsWith('풀이 ')).toList();
              expect(lines.length, 2, reason: p.prompt);
              for (final x in lines) {
                final last = RegExp(r'값은 ([^=]+?)이다\.$').firstMatch(x)!.group(1)!;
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

      test('읽어 주기에서 기호(^ · {)가 남지 않는다', () {
        for (final (_, s) in _allStages(u, l)) {
          for (final p in s.buildSet(Random(1), count: 30)) {
            for (final t in [p.prompt, p.explanation]) {
              final spoken = elemSpeechText(t);
              expect(spoken.contains('^'), isFalse, reason: '$t → $spoken');
              expect(spoken.contains('{'), isFalse, reason: '$t → $spoken');
            }
          }
        }
      });

      test('검산용 문항 내보내기(H3_AI_DUMP가 있을 때만)', () {
        final dir = Platform.environment['H3_AI_DUMP'];
        if (dir == null || dir.isEmpty) return;
        H3AiAudit.enabled = true;
        final seeds = int.tryParse(Platform.environment['H3_AI_SEEDS'] ?? '') ?? 40;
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
        H3AiAudit.enabled = false;
        File('$dir/${u.id}.json').writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
      });
    });
  }

  group('도구', () {
    test('보기 값 · 분수 글', () {
      expect(_val('{3/4}'), closeTo(0.75, 1e-12));
      expect(_val('−2.5'), -2.5);
      expect(frD(Fr(1, 4), decimal: true), '0.25');
      expect(frD(Fr(1, 3), decimal: true), '{1/3}');
      expect(elemMathText('{1/2}').runtimeType, isNot(Null));
    });
  });
}
