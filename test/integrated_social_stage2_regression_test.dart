import 'package:flutter/services.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/social_integrated_exam.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('구 모의시험의 별도 지문과 표를 실제 문항 2337개에서 보존한다', () {
    var preserved = 0;
    for (final unit in [...socialIntegrated1Units, ...socialIntegrated2Units]) {
      final originals = {for (final q in unit.practiceQuestions) q.id: q};
      final items = SocialIntegratedExam.practicePool(
        units: [unit],
        unitIds: [unit.id],
      );
      for (final item in items) {
        final q = originals[item.id]!;
        final source = (q.source ?? '').trim();
        if (source.isNotEmpty || q.sourceTable.isNotEmpty) preserved++;
        expect(item.question, contains(q.prompt.trim()), reason: q.id);
        if (source.isNotEmpty)
          expect(item.question, contains(source), reason: q.id);
        expect(item.choices, q.choices, reason: q.id);
        expect(item.correctIndex, q.answerIndex, reason: q.id);
        expect(item.why, q.explanation, reason: q.id);
        expect(item.tables.length, q.sourceTable.isEmpty ? 0 : 1, reason: q.id);
        if (q.sourceTable.isNotEmpty) {
          expect(item.tables.single.headers, q.sourceTable.first, reason: q.id);
          expect(
            item.tables.single.rows,
            q.sourceTable.skip(1).toList(),
            reason: q.id,
          );
        }
      }
    }
    expect(preserved, 2337);
  });
  test('같은 지문이 본문에 이미 있으면 한 번만 보인다', () {
    const q = SocialQuestion(
      id: 'same',
      group: '검수',
      prompt: '동일 자료\n\n무엇을 알 수 있나요?',
      source: ' 동일 자료 ',
      choices: ['O', 'X'],
      answerIndex: 1,
      explanation: '풀이',
    );
    final item = SocialIntegratedExam.toPredictItem(q);
    expect('동일 자료'.allMatches(item.question), hasLength(1));
  });
  test('검수에서 지적한 다섯 발문과 위헌심사형 선행 개념을 반영한다', () async {
    final checks = [
      ('INT1-03', 'R2-04', '검토 결과가 공개된 비율'),
      ('INT1-11', 'R2-09', '21:00 이상'),
      ('INT2-04', 'R1-07', '공무원의 직무상 불법행위'),
      ('INT2-05', 'R2-07', '공동 의사 표현 기회에 어떤 영향을'),
      ('INT2-08', 'R2-02', '기회비용의 수치와 산정 근거'),
    ];
    for (final (unit, key, text) in checks) {
      final kind = key.startsWith('R1')
          ? NewSocialAssessmentKind.schoolExam
          : NewSocialAssessmentKind.csatStyle;
      final items = await SocialReviewedExamBank.load(unit, kind);
      expect(
        items.singleWhere((q) => q.id == '$unit-$key').question,
        contains(text),
        reason: '$unit-$key',
      );
    }
    final beats = socialConceptPlan(
      'INT2-06',
    )!.steps.expand((step) => step.beats);
    expect(
      beats.any(
        (beat) =>
            beat.speech.contains('제68조 제2항') &&
            beat.speech.contains('위헌심사형 헌법소원'),
      ),
      isTrue,
    );
  });
  test('29단원 모두 OX·자료해석과 실전 오답 근거를 연결한다', () async {
    final units = SocialReviewedExamBank.assetByUnit.keys.toSet();
    expect(units, hasLength(29));
    expect(SocialReviewedExamBank.dataPracticeUnits, units);
    expect(socialOxAssetsByUnit.keys.toSet(), units);
    var o = 0, d = 0, f = 0;
    for (final id in units) {
      final ox = SocialOxBank.parse(
        await rootBundle.loadString(socialOxAssetsByUnit[id]!),
      );
      expect(ox.unit, id);
      final sample = ox.sample(10);
      expect(sample.where((q) => q.isTrue), hasLength(5));
      expect(sample.where((q) => !q.isTrue), hasLength(5));
      o += ox.questions.length;
      final ds = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.csatStyle,
        dataPractice: true,
      );
      expect(ds.map((q) => q.id).toSet(), {
        for (var n = 1; n <= ds.length; n++) '$id-D-0$n',
      });
      expect(ds.length, anyOf(3, 6), reason: id);
      d += ds.length;
      for (final stage in NewSocialAssessmentKind.values) {
        final exams = await SocialReviewedExamBank.load(id, stage);
        // 2026-12-16 실전 재구성: 재구성한 단원은 20문항, 나머지는 10문항.
        expect(exams.length, anyOf(10, 20), reason: '$id $stage');
        for (final q in exams) {
          expect(
            q.wrongReasons!.where((v) => v?.trim().isNotEmpty ?? false).toSet(),
            hasLength(4),
            reason: q.id,
          );
          expect(q.wrongReasons![q.correctIndex]?.trim() ?? '', isEmpty);
          f += 4;
        }
      }
    }
    expect(o, 650);
    expect(d, 90);
    expect(f, 2400);
  });
}
