import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/addition_levels.dart';
import 'package:morpheusmath/features/math_training/data/division_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_answer_key.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

/// document.xml 의 글자(w:t, m:t)만 이어 붙인 문자열 (XML 이스케이프 해제).
String _docText(List<int> bytes) {
  final xml = utf8.decode(
    ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
        as List<int>,
  );
  final buf = StringBuffer();
  for (final m in RegExp(
    r'<(?:w|m):t[^>]*>([^<]*)</(?:w|m):t>',
  ).allMatches(xml)) {
    buf.writeln(m.group(1));
  }
  return buf
      .toString()
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}

/// 앱과 같은 경로로 표준 해설 틀을 씌운 문항.
List<MathProblem> _templated(List<MathProblem> raw) =>
    HighGeometryExplanation.applyWhereAppropriate(raw);

void main() {
  SkillLevelDefinition levelById(List<SkillLevelDefinition> list, String id) =>
      list.firstWhere((l) => l.id == id);

  group('Word 정답지: 3학년 이하 초등 (add_10)', () {
    final level = levelById(additionSkillLevels, 'add_10');
    final problems = _templated([
      const MathProblem(
        question: '27 + 83 = ',
        answer: '110',
        explanation: '27 + 83 = 110',
      ),
      const MathProblem(
        question: '63 + 57 = ',
        answer: '120',
        explanation: '63 + 57 = 120',
      ),
      const MathProblem(
        question: '48 + 66 = ',
        answer: '114',
        explanation: '48 + 66 = 114',
      ),
    ]);

    test('전제: 앱 데이터는 여전히 표준 틀(표식 포함)', () {
      expect(problems.first.explanation.contains('<<<LEFT>>>'), isTrue);
      expect(problems.first.explanation.contains('쉽게 따라하기'), isFalse);
    });

    test('표식·쉽게 따라하기·공통 틀 없이 받아올림 한 줄 힌트', () {
      final text = _docText(
        MathWorksheetExporter.buildDocxBytes(level: level, problems: problems),
      );
      expect(text.contains('<<<'), isFalse);
      expect(text.contains('>>>'), isFalse);
      expect(text.contains('쉽게 따라하기'), isFalse);
      expect(text.contains('적용공식'), isFalse);
      expect(text.contains('풀이 순서'), isFalse);
      expect(text.contains('상세 해설'), isFalse);
      expect(
        text.contains('110 — 일의 자리 7+3=10 → 0 쓰고 1 올림, 십의 자리 2+8+1=11'),
        isTrue,
      );
      // 정답 값은 그대로
      for (final a in ['1. 110', '2. 120', '3. 114']) {
        expect(text.contains(a), isTrue, reason: a);
      }
    });

    test('정답 일람은 5열 표', () {
      final xml = utf8.decode(
        ZipDecoder()
                .decodeBytes(
                  MathWorksheetExporter.buildDocxBytes(
                    level: level,
                    problems: problems,
                  ),
                )
                .findFile('word/document.xml')!
                .content
            as List<int>,
      );
      final answer = xml.substring(xml.indexOf('정답 일람'));
      expect(
        answer.contains(
          '<w:tblGrid><w:gridCol w:w="960"/><w:gridCol w:w="960"/>'
          '<w:gridCol w:w="960"/><w:gridCol w:w="960"/><w:gridCol w:w="960"/></w:tblGrid>',
        ),
        isTrue,
      );
    });
  });

  group('WorksheetAnswerKey 규칙', () {
    MathProblem p(String q, String a) =>
        MathProblem(question: q, answer: a, explanation: '$q$a');

    test('받아올림 없는 계산·구구단은 정답만', () {
      for (final c in [
        ('add_01', p('5 + 2 = ', '7')),
        ('add_09', p('26 + 30 = ', '56')),
        ('sub_09', p('86 − 40 = ', '46')),
        ('mul_07', p('7 × 8 = ', '56')),
        ('div_07', p('35 ÷ 7 = ', '5')),
      ]) {
        expect(
          WorksheetAnswerKey.classify(c.$1, c.$2).kind,
          WorksheetAnswerKind.answerOnly,
          reason: c.$2.question,
        );
      }
    });

    test('받아내림·나머지 나눗셈 한 줄 힌트', () {
      expect(
        WorksheetAnswerKey.classify(
          'sub_10',
          p('26 − 19 = ', '7'),
        ).lines.single,
        '7 — 일의 자리 10 빌려 16−9=7, 십의 자리 2→1, 1−1=0',
      );
      expect(
        WorksheetAnswerKey.classify(
          'div_adv_02',
          p('23 ÷ 4 = ', '5R3'),
        ).lines.single,
        '23 ÷ 4 = 5 … 3 (4×5=20, 23−20=3)',
      );
      expect(WorksheetAnswerKey.displayAnswer('div_adv_02', '5R3'), '5 … 3');
    });

    test('식이 답과 안 맞으면 계산하지 않고 원래 한 줄 풀이', () {
      final e = WorksheetAnswerKey.classify(
        'add_10',
        _templated([
          const MathProblem(
            question: '27 + 83 = ',
            answer: '111',
            explanation: '27 + 83 = 111',
          ),
        ]).single,
      );
      expect(e.kind, WorksheetAnswerKind.original);
      expect(e.lines, ['27 + 83 = 111']);
    });

    test('학년 판정: 3학년 이하 / 4~6학년 / 표식만 제거', () {
      expect(WorksheetAnswerKey.isLowerElementaryLevel('add_10'), isTrue);
      expect(WorksheetAnswerKey.isLowerElementaryLevel('div_adv_04'), isTrue);
      expect(WorksheetAnswerKey.isLowerElementaryLevel('add_14'), isFalse);
      expect(WorksheetAnswerKey.isLowerElementaryLevel('add_19'), isFalse);
      expect(WorksheetAnswerKey.isLowerElementaryLevel('div_12'), isFalse);
      // E- 보강 레벨 표
      expect(WorksheetAnswerKey.isLowerElementaryLevel('E-ADD-25'), isTrue);
      expect(WorksheetAnswerKey.isLowerElementaryLevel('E-SUB-23'), isTrue);
      expect(WorksheetAnswerKey.isUpperElementaryLevel('add_14'), isTrue);
      expect(WorksheetAnswerKey.isUpperElementaryLevel('sub_19'), isTrue);
      expect(WorksheetAnswerKey.isUpperElementaryLevel('div_12'), isTrue);
      expect(WorksheetAnswerKey.isUpperElementaryLevel('E-DD-01'), isTrue);
      expect(WorksheetAnswerKey.isUpperElementaryLevel('E-FM-03'), isTrue);
      for (final id in ['E-INEQ-01', 'E-EQ-01', 'E-PCT-01', 'E-CIR-01', 'E-ADD-21']) {
        expect(
          WorksheetAnswerKey.ruleFor(id),
          ElementaryAnswerKeyRule.markersOnly,
          reason: id,
        );
        expect(WorksheetAnswerKey.usesCompactAnswerKey(id), isFalse, reason: id);
      }
      expect(WorksheetAnswerKey.ruleFor('M-DIVM-01'), isNull);
    });

    test('4~6학년 소수 덧셈·뺄셈: 소수점 맞추기·받아올림·받아내림이 있을 때만 한 줄', () {
      expect(
        WorksheetAnswerKey.classify('add_14', p('3.4 + 1.1 = ', '4.5')).kind,
        WorksheetAnswerKind.answerOnly,
      );
      expect(
        WorksheetAnswerKey.classify('add_14', p('2.7 + 4.5 = ', '7.2')).lines.single,
        '7.2 — 소수 첫째 자리 7+5=12 → 2 쓰고 1 올림, 일의 자리 2+4+1=7',
      );
      expect(
        WorksheetAnswerKey.classify('sub_14', p('7.4 − 4.7 = ', '2.7')).lines.single,
        '2.7 — 소수 첫째 자리 10 빌려 14−7=7, 일의 자리 7→6, 6−4=2',
      );
      expect(
        WorksheetAnswerKey.classify('add_15', p('0.64 + 0.8 = ?', '1.44')).lines.single,
        '1.44 — 소수점 맞추기 0.8 → 0.80, 소수 첫째 자리 6+8=14 → 4 쓰고 1 올림, 일의 자리 0+0+1=1',
      );
      expect(
        WorksheetAnswerKey.classify('add_15', p('0.44 + □ = 0.94 일 때 □는?', '0.5')).kind,
        WorksheetAnswerKind.answerOnly,
      );
    });

    test('4~6학년 분수 덧셈·뺄셈: 통분·약분 한 줄 (문항 수에서 계산)', () {
      expect(
        WorksheetAnswerKey.classify('add_19', p('2/3 + 2/4 = ', '7/6')).lines.single,
        '2/3 = 8/12, 2/4 = 6/12 → 8/12 + 6/12 = 14/12 = 7/6',
      );
      expect(
        WorksheetAnswerKey.classify('sub_16', p('9/11 − 6/11 = ', '3/11')).lines.single,
        '9/11 − 6/11 = 3/11',
      );
      expect(
        WorksheetAnswerKey.classify('add_19', p('□ + 1/3 = 13/21 일 때 □는?', '2/7')).lines.single,
        '□ = 13/21 − 1/3, 1/3 = 7/21 → 13/21 − 7/21 = 6/21 = 2/7',
      );
      // 식과 답이 안 맞으면 계산하지 않음 → 원래 풀이
      expect(
        WorksheetAnswerKey.classify('add_19', p('2/3 + 2/4 = ', '5/6')).kind,
        WorksheetAnswerKind.original,
      );
    });

    test('4~6학년 소수 나눗셈(E-DD) 한 줄, 두 자리 수로 나누기는 정답만', () {
      expect(
        WorksheetAnswerKey.classify('E-DD-01', p('2.1 ÷ 7 = ?', '0.3')).lines.single,
        '0.3 — 21÷7=3, 소수 한 자리 → 0.3',
      );
      expect(
        WorksheetAnswerKey.classify('E-DD-03', p('12.5 ÷ 2.5 = ?', '5')).lines.single,
        '5 — 12.5÷2.5 = 125÷25 = 5 (두 수에 10을 곱함)',
      );
      expect(
        WorksheetAnswerKey.classify('div_12', p('75 ÷ 12 = ', '6R3')).kind,
        WorksheetAnswerKind.answerOnly,
      );
      expect(WorksheetAnswerKey.displayAnswer('div_12', '6R3'), '6 … 3');
    });

    test('4~6학년 소수·분수 곱셈, 분수 나눗셈은 틀 없이 원래 풀이', () {
      final e = WorksheetAnswerKey.classify(
        'E-FM-03',
        _templated([
          const MathProblem(
            question: '2/3 × 4/5 = ?',
            answer: '8/15',
            explanation: '2 × 4 = 8, 3 × 5 = 15 → 8/15',
          ),
        ]).single,
      );
      expect(e.kind, WorksheetAnswerKind.original);
      expect(e.lines.join('\n').contains('2 × 4 = 8, 3 × 5 = 15 → 8/15'), isTrue);
      expect(e.lines.join('\n').contains('쉽게 따라하기'), isFalse);
      expect(e.lines.join('\n').contains('<<<'), isFalse);
    });
  });

  test('Word 정답지: 분수 덧셈(add_19)은 통분·약분 한 줄, 틀 없음', () {
    final level = levelById(additionSkillLevels, 'add_19');
    final problems = _templated([
      const MathProblem(
        question: '1/4 + 1/6 = ',
        answer: '5/12',
        explanation:
            '통분(최소공배수 12): 1/4 = 3/12, 1/6 = 2/12\n3/12 + 2/12 = 5/12\n왜? 분모를 같게 맞춘 뒤 분자끼리 더합니다.',
      ),
    ]);
    final text = _docText(
      MathWorksheetExporter.buildDocxBytes(level: level, problems: problems),
    );
    expect(text.contains('<<<'), isFalse);
    expect(text.contains('쉽게 따라하기'), isFalse);
    expect(text.contains('적용공식'), isFalse);
    expect(text.contains('문항별 풀이'), isTrue);
    // 분수는 Word 수식(OMML)으로 들어가 글자만 모으면 분자·분모가 붙어 나온다 (1/4 → 14)
    expect(
      text.replaceAll('\n', '').contains('14 = 312, 16 = 212 → 312 + 212 = 512'),
      isTrue,
    );
  });

  test('Word 정답지: 두 자리 수로 나누기(div_12)는 정답만', () {
    final level = levelById(divisionSkillLevels, 'div_12');
    final text = _docText(
      MathWorksheetExporter.buildDocxBytes(
        level: level,
        problems: _templated([
          const MathProblem(
            question: '72 ÷ 12 = ',
            answer: '6',
            explanation: '12 × 6 = 72',
          ),
        ]),
      ),
    );
    expect(text.contains('<<<'), isFalse);
    expect(text.contains('쉽게 따라하기'), isFalse);
    expect(text.contains('문항별 해설'), isFalse);
    expect(text.contains('정답만 싣습니다'), isTrue);
    expect(text.contains('1. 6'), isTrue);
  });

  test('Word 정답지: 중·고등은 표식만 풀고 내용 유지', () {
    final level = SkillLevelDefinition(
      tab: MathSkillTab.geometry,
      id: 'T-DUAL',
      category: OperationCategory.solidGeometry,
      levelNumber: 1,
      titleKo: '표식',
      titleEn: 'Markers',
      gradeBand: GradeBand.high,
      sGradeSeconds: 10,
      implemented: true,
    );
    final problems = _templated([
      const MathProblem(
        question: '문항',
        answer: '3',
        explanation: 'x + 2 = 5 → x = 3',
      ),
    ]);
    final text = _docText(
      MathWorksheetExporter.buildDocxBytes(level: level, problems: problems),
    );
    expect(text.contains('<<<'), isFalse);
    expect(text.contains(WorksheetAnswerKey.keyPointsLabel), isTrue);
    expect(text.contains(WorksheetAnswerKey.detailLabel), isTrue);
    expect(text.contains('쉽게 따라하기'), isFalse);
  });
}
