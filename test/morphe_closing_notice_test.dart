import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

String _docXml(List<int> bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final file = archive.findFile('word/document.xml');
  expect(file, isNotNull);
  return utf8.decode(file!.content as List<int>);
}

void main() {
  test('promo 문구와 코스 경로', () {
    expect(
      MorpheClosingNotice.promoLine,
      contains('모페스쿨 앱에서 만든 학습지예요'),
    );
    expect(MorpheClosingNotice.promoLine, contains('Google Play'));
    expect(MorpheClosingNotice.promoLine, contains('약점 진단'));

    final sci = MorpheClosingNotice.forCourseId(
      'mid_sci_v2/g1',
      unitTitle: '중1-01 테스트',
    );
    expect(sci.path, MorpheClosingNotice.sciencePath);
    expect(sci.blockText, contains(MorpheClosingNotice.brandLine));
    expect(sci.blockText, contains(MorpheClosingNotice.promoLine));
    expect(sci.blockText, contains('이 자료 다시 보기:'));
    expect(sci.blockText, contains('중1-01 테스트'));
    expect(sci.endMatterXml(), contains(MorpheClosingNotice.brandMark));
    expect(sci.endMatterXml(), contains('모페스쿨 앱에서 만든 학습지예요'));
    expect(sci.endMatterXml(), contains('w:pBdr'));

    expect(
      MorpheClosingNotice.forCourseId('high_social_world_hist/wh').path,
      MorpheClosingNotice.historyPath,
    );
    expect(
      MorpheClosingNotice.forCourseId('elem_social/g3').path,
      MorpheClosingNotice.socialPath,
    );
  });

  test('수학 Word 시험지와 정답해설 모두 하단 안내가 들어간다', () {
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
      question: '1+1은?\n1. 1\n2. 2\n3. 3\n4. 4',
      answer: '2',
      explanation: '1+1=2',
    );

    for (final withKey in [false, true]) {
      final xml = _docXml(
        MathWorksheetExporter.buildDocxBytes(
          level: level,
          problems: [problem],
          includeAnswerKey: withKey,
        ),
      );
      expect(xml, contains(MorpheClosingNotice.brandMark), reason: 'key=$withKey');
      expect(xml, contains('모페스쿨 앱에서 만든 학습지예요'), reason: 'key=$withKey');
      expect(xml, contains('이 자료 다시 보기:'), reason: 'key=$withKey');
      expect(xml, contains('중등 수학학습소'), reason: 'key=$withKey');
    }
  });
}
