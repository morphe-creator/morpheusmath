import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

void main() {
  test('Word 내보내기: 문제 본문과 보기가 별도 문단(줄바꿈)', () {
    final level = SkillLevelDefinition(
      tab: MathSkillTab.geometry,
      id: 'M-GEO-52',
      category: OperationCategory.solidGeometry,
      levelNumber: 1,
      titleKo: '테스트',
      titleEn: 'Test',
      gradeBand: GradeBand.middle,
      sGradeSeconds: 10,
      implemented: true,
    );
    final problem = MathProblem(
      question:
          '【사각기둥 겉넓이】\n'
          '가로 3, 세로 4, 높이 5인 직육면체의 겉넓이는?\n'
          '1. 94\n'
          '2. 60\n'
          '3. 47\n'
          '4. 120',
      answer: '1',
      explanation: '2(ab+bc+ca)=94',
    );

    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: level,
      problems: [problem],
      includeAnswerKey: false,
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final docFile = archive.findFile('word/document.xml');
    expect(docFile, isNotNull);
    final xml = utf8.decode(docFile!.content as List<int>);

    // 각 보기가 독립 w:t 로 존재
    for (final opt in ['1. 94', '2. 60', '3. 47', '4. 120']) {
      expect(xml.contains(opt), isTrue, reason: opt);
    }

    // 예전처럼 한 줄로 이어 붙이면 안 됨
    expect(xml.contains('겉넓이는? 1. 94'), isFalse);
    expect(xml.contains('겉넓이는?1. 94'), isFalse);
    expect(xml.contains('1. 94 2. 60 3. 47'), isFalse);

    // 본문 소제목 유지
    expect(xml.contains('사각기둥 겉넓이'), isTrue);

    // 보기 들여쓰기(pPr ind)가 들어가 있는지
    expect(xml.contains('w:ind'), isTrue);
  });

  test('Word: 분수 3/2 는 OMML 가로선 분수로 들어간다', () {
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: SkillLevelDefinition(
        tab: MathSkillTab.geometry,
        id: 'M-GEO-FRAC',
        category: OperationCategory.solidGeometry,
        levelNumber: 1,
        titleKo: '분수',
        titleEn: 'Frac',
        gradeBand: GradeBand.middle,
        sGradeSeconds: 10,
        implemented: true,
      ),
      problems: [
        MathProblem(
          question: '삼각형 넓이는 3/2 입니다.\n1. 1\n2. 3/2\n3. 2\n4. 3',
          answer: '2',
          explanation: '½·3·1=3/2',
        ),
      ],
      includeAnswerKey: true,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect(
      xml.contains(
        'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"',
      ),
      isTrue,
    );
    expect(xml.contains('<m:oMath>'), isTrue);
    expect(xml.contains('<m:f>'), isTrue);
    expect(xml.contains('<m:t xml:space="preserve">3</m:t>'), isTrue);
    expect(xml.contains('<m:t xml:space="preserve">2</m:t>'), isTrue);
  });

  SkillLevelDefinition level() => SkillLevelDefinition(
    tab: MathSkillTab.geometry,
    id: 'T-01',
    category: OperationCategory.solidGeometry,
    levelNumber: 1,
    titleKo: '페이지순서',
    titleEn: 'Page order',
    gradeBand: GradeBand.middle,
    sGradeSeconds: 10,
    implemented: true,
  );

  List<MathProblem> nProblems(int n) => [
    for (var i = 1; i <= n; i++)
      MathProblem(
        question: '문항 본문 $i 번입니다.\n1. A\n2. B\n3. C\n4. D',
        answer: '1',
        explanation: 'e$i',
      ),
  ];

  test('Word: 문제와 풀이 본문은 실제 2단 섹션을 사용', () {
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: level(),
      problems: nProblems(6),
      includeAnswerKey: false,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect(xml.contains('<w:cols w:num="2" w:space="360" w:sep="1"/>'), isTrue);
    expect(xml.contains('<w:cols w:num="1"/>'), isTrue);
    // 문항 수로 강제 페이지 나누기를 만들지 않는다.
    expect(xml.contains('w:type="page"'), isFalse);
    for (var i = 1; i <= 6; i++) {
      expect(xml.contains('$i. 문항 본문 $i'), isTrue);
    }
  });

  test('Word: 긴 문항 수도 Word 자동 다단 흐름에 맡기고 강제 분할하지 않음', () {
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: level(),
      problems: nProblems(9),
      includeAnswerKey: false,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    // 문항마다 한 블록이며 각 블록은 분할 금지다.
    expect('<w:cantSplit/>'.allMatches(xml).length, 9);
    expect(xml.contains('w:type="page"'), isFalse);

    // XML 순서는 곧 Word의 왼쪽 → 오른쪽 → 다음 페이지 흐름 순서다.
    final i1 = xml.indexOf('1. 문항 본문 1');
    final i4 = xml.indexOf('4. 문항 본문 4');
    final i7 = xml.indexOf('7. 문항 본문 7');
    expect(i1, greaterThan(-1));
    expect(i4, greaterThan(-1));
    expect(i7, greaterThan(-1));
    expect(i1, lessThan(i4));
    expect(i4, lessThan(i7));
  });

  test('Word: 각 문항은 독립된 분할 금지 블록으로 순서대로 배치', () {
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: level(),
      problems: nProblems(6),
      includeAnswerKey: false,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect('<w:cantSplit/>'.allMatches(xml).length, 6);
    var previous = -1;
    for (var i = 1; i <= 6; i++) {
      final current = xml.indexOf('$i. 문항 본문 $i');
      expect(current, greaterThan(previous));
      previous = current;
    }
  });

  List<MathProblem> additionProblems(int n) => [
    for (var i = 1; i <= n; i++)
      MathProblem(
        question: '${i + 2} + ${i + 1} = ',
        answer: '${2 * i + 3}',
        explanation: 'e$i',
        horizontalLayout: true,
      ),
  ];

  test('Word: 단순 덧셈은 고밀도(페이지당 20문항 가능)', () {
    final problems = additionProblems(20);
    expect(MathWorksheetExporter.problemsPerPageFor(problems), 20);

    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: SkillLevelDefinition(
        tab: MathSkillTab.geometry,
        id: 'ADD-01',
        category: OperationCategory.addition,
        levelNumber: 1,
        titleKo: '덧셈',
        titleEn: 'Add',
        gradeBand: GradeBand.elementary,
        sGradeSeconds: 5,
        implemented: true,
      ),
      problems: problems,
      includeAnswerKey: false,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    // 20문항도 높이 기반 자동 흐름이며 문항마다 분할 금지 블록이다.
    expect('<w:cantSplit/>'.allMatches(xml).length, 20);
    expect(xml.contains('w:type="page"'), isFalse);
    expect(xml.contains('3 + 2'), isTrue);
    expect(xml.contains('1. '), isTrue);
    expect(xml.contains('20. '), isTrue);
  });

  test('Word: 단순 덧셈 21문항도 강제 페이지 블록 없이 자동 흐름', () {
    final problems = additionProblems(21);
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: SkillLevelDefinition(
        tab: MathSkillTab.geometry,
        id: 'ADD-01',
        category: OperationCategory.addition,
        levelNumber: 1,
        titleKo: '덧셈',
        titleEn: 'Add',
        gradeBand: GradeBand.elementary,
        sGradeSeconds: 5,
        implemented: true,
      ),
      problems: problems,
      includeAnswerKey: false,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect('<w:cantSplit/>'.allMatches(xml).length, 21);
    expect(xml.contains('w:type="page"'), isFalse);
  });

  test('Word: 정답 및 해설도 2단에서 이어지고 새 페이지에서 시작', () {
    final bytes = MathWorksheetExporter.buildDocxBytes(
      level: level(),
      problems: nProblems(4),
      includeAnswerKey: true,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content
          as List<int>,
    );
    final answerHeading = xml.indexOf('【정답 및 해설】');
    final pageBreak = xml.indexOf('w:type="page"');
    expect(pageBreak, greaterThan(-1));
    expect(pageBreak, lessThan(answerHeading));
    expect('<w:keepNext/>'.allMatches(xml).length, 4);
    expect(xml.lastIndexOf('<w:cols w:num="2"'), greaterThan(answerHeading));
  });
  test('Word: includeConcept=true면 개념이 문제·정답보다 앞(H-PROP-01)', () {
    final level = SkillLevelDefinition(
      tab: MathSkillTab.sets,
      id: 'H-PROP-01',
      category: OperationCategory.solidGeometry,
      levelNumber: 1,
      titleKo: '명제1',
      titleEn: 'Prop1',
      gradeBand: GradeBand.high,
      sGradeSeconds: 10,
      implemented: true,
    );
    final problem = MathProblem(
      question: '다음 중 명제인 것은?\n1. A\n2. B\n3. C\n4. D',
      answer: '1',
      explanation: '참거짓이 정해지면 명제',
    );

    final off = utf8.decode(
      ZipDecoder()
              .decodeBytes(
                MathWorksheetExporter.buildDocxBytes(
                  level: level,
                  problems: [problem],
                  includeAnswerKey: true,
                  includeConcept: false,
                ),
              )
              .findFile('word/document.xml')!
              .content
          as List<int>,
    );
    expect(off.contains('명제1 개념정리'), isFalse);
    expect(off.contains('__DIAGRAM:'), isFalse);

    final xml = utf8.decode(
      ZipDecoder()
              .decodeBytes(
                MathWorksheetExporter.buildDocxBytes(
                  level: level,
                  problems: [problem],
                  includeAnswerKey: true,
                  includeConcept: true,
                ),
              )
              .findFile('word/document.xml')!
              .content
          as List<int>,
    );

    expect(xml.contains('명제1 개념정리'), isTrue);
    expect(xml.contains('요점'), isTrue);
    expect(xml.contains('설명'), isTrue);
    expect(xml.contains('명제 = 참·거짓이 하나로 정해진 문장'), isTrue);
    expect(xml.contains('__DIAGRAM:'), isFalse);
    expect(xml.contains('<<<LEFT>>>'), isFalse);
    expect(xml.contains('<<<RIGHT>>>'), isFalse);

    final concept = xml.indexOf('명제1 개념정리');
    final problems = xml.indexOf('수학 연산 시험지');
    final answers = xml.indexOf('【정답 및 해설】');
    final pageBreak = xml.indexOf('w:type="page"');
    expect(concept, greaterThan(-1));
    expect(problems, greaterThan(concept));
    expect(pageBreak, greaterThan(concept));
    expect(pageBreak, lessThan(problems));
    expect(answers, greaterThan(problems));
  });

  test('Word: 마지막 sectPr이 continuous라 제목과 문항이 같은 쪽에서 시작', () {
    final xml = utf8.decode(
      ZipDecoder()
              .decodeBytes(
                MathWorksheetExporter.buildDocxBytes(
                  level: SkillLevelDefinition(
                    tab: MathSkillTab.numbersAndExpressions,
                    id: 'add_10',
                    category: OperationCategory.addition,
                    levelNumber: 8,
                    titleKo: '두자리 덧셈 (올림)',
                    titleEn: '2-digit addition (carry)',
                    gradeBand: GradeBand.elementary,
                    sGradeSeconds: 3,
                    implemented: true,
                  ),
                  problems: additionProblems(6),
                  includeAnswerKey: false,
                ),
              )
              .findFile('word/document.xml')!
              .content
          as List<int>,
    );
    final start = xml.lastIndexOf('<w:sectPr>');
    final end = xml.indexOf('</w:sectPr>', start);
    expect(start, greaterThan(-1));
    expect(end, greaterThan(start));
    final last = xml.substring(start, end);
    expect(last.contains('<w:type w:val="continuous"/>'), isTrue);
    expect(last.contains('<w:cols w:num="2"'), isTrue);
    expect(xml.contains('두자리 덧셈 (올림)  (add_10)'), isTrue);
  });

  test('Word: 레벨ID E-FM-04 제목 줄에 선분 윗줄(m:bar)이 없다', () {
    final xml = utf8.decode(
      ZipDecoder()
              .decodeBytes(
                MathWorksheetExporter.buildDocxBytes(
                  level: SkillLevelDefinition(
                    tab: MathSkillTab.numbersAndExpressions,
                    id: 'E-FM-04',
                    category: OperationCategory.multiplication,
                    levelNumber: 24,
                    titleKo: '진분수 × 진분수 (공약수 약분)',
                    titleEn: 'Proper × proper (GCD)',
                    gradeBand: GradeBand.elementary,
                    sGradeSeconds: 7.5,
                    implemented: true,
                  ),
                  problems: [
                    MathProblem(
                      question: '선분 AB의 길이는 3/4 입니다.',
                      answer: '3/4',
                      explanation: '3/4',
                    ),
                  ],
                  includeAnswerKey: true,
                ),
              )
              .findFile('word/document.xml')!
              .content
          as List<int>,
    );
    expect(xml.contains('E-FM-04'), isTrue);
    expect(xml.contains('(E-FM-04)'), isTrue);
    final idAt = xml.indexOf('E-FM-04');
    final nearby = xml.substring(
      idAt > 80 ? idAt - 80 : 0,
      idAt + 40 > xml.length ? xml.length : idAt + 40,
    );
    expect(nearby.contains('<m:bar>'), isFalse, reason: nearby);
    // 문항 본문의 선분 AB 는 그대로 윗줄 기호
    expect(xml.contains('<m:bar>'), isTrue);
    expect(xml.contains('SEG{AB}') || xml.contains('AB'), isTrue);
  });
}
