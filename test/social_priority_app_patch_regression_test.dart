import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('인권 조합형 원문 네 진술이 학생에게 보이고 정답을 보존한다', () async {
    final items = await SocialReviewedExamBank.load(
      'INT2-01',
      NewSocialAssessmentKind.schoolExam,
    );
    final item = items.singleWhere((q) => q.id == 'INT2-01-R1-09');
    for (final text in ['ㄱ. 인간의 존엄성', 'ㄴ. 천부성', 'ㄷ. 권리를 행사', 'ㄹ. 인권을 보장']) {
      expect(item.question, contains(text));
    }
    expect(item.choices[item.correctIndex], 'ㄱ, ㄷ');
  });

  test('조합형 진술을 빠뜨린 자료는 등록을 거절한다', () async {
    final raw = await rootBundle.loadString(
      SocialReviewedExamBank.assetByUnit['INT2-01']!,
    );
    final broken = raw.replaceFirst('ㄱ. 인간의 존엄성', '누락된 진술');
    expect(broken, isNot(raw));
    expect(
      () => SocialReviewedExamBank.parse(
        broken,
        'INT2-01',
        NewSocialAssessmentKind.schoolExam,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('생활권과 설문 문제는 관찰값과 결론을 구별한다', () async {
    final school = await SocialReviewedExamBank.load(
      'INT1-11',
      NewSocialAssessmentKind.schoolExam,
    );
    final life = school.singleWhere((q) => q.id == 'INT1-11-R1-08');
    expect(life.choices[life.correctIndex], contains('요일이 늘었다'));
    expect(life.why, contains('공간 범위'));
    final csat = await SocialReviewedExamBank.load(
      'INT1-09',
      NewSocialAssessmentKind.csatStyle,
    );
    final survey = csat.singleWhere((q) => q.id == 'INT1-09-R2-06');
    expect(survey.question, contains('응답자 중 안내 개선'));
    expect(survey.why, contains('설문을 요청받은 사람 수'));
  });

  test('같은 배제 사건의 단계만 기본권 수업에서 비교한다', () {
    final plan = socialConceptPlan('INT2-04')!;
    final lines = plan.steps
        .expand((s) => s.beats)
        .map((b) => b.prompt?.question ?? '');
    expect(lines.any((s) => s.contains('(나)와 (다)의 행동 순서')), isTrue);
    expect(lines.any((s) => s.contains('(가)와 (다)의 행동 순서')), isFalse);
  });
}
