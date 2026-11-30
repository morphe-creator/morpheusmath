import 'package:flutter/material.dart';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_math_result_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_exam_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_result_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 90점 이상일 때 승급 테스트를 제안한다. 필수가 아니다.
class EntrancePromotionOfferScreen extends StatelessWidget {
  const EntrancePromotionOfferScreen({
    super.key,
    required this.result,
    required this.grade,
    required this.spec,
    this.subject = EntranceSubject.math,
  });

  final EntranceSubjectResult result;
  final LearnerGradeChoice grade;
  final EntranceSubjectSpec spec;
  final EntranceSubject subject;

  @override
  Widget build(BuildContext context) {
    final promoGrade = subject == EntranceSubject.math
        ? null
        : entrancePromotionGradeFor(subject, grade);
    final next = result.startStep.nextForPromotion();
    final canPromote = subject == EntranceSubject.math
        ? next != null
        : promoGrade != null;
    final nextLabel = subject == EntranceSubject.math
        ? (next?.labelKo ?? '더 높은 응용')
        : (promoGrade?.labelKo ?? '더 높은 과정');
    return MathDiagnosticPaperScaffold(
      title: '승급 테스트',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => subject == EntranceSubject.math
                        ? EntranceMathResultScreen(
                            result: result,
                            grade: grade,
                          )
                        : EntranceSubjectResultScreen(
                            subject: subject,
                            result: result,
                            grade: grade,
                          ),
                  ),
                );
              },
              child: const Text('괜찮아'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: !canPromote
                  ? null
                  : () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => subject == EntranceSubject.math
                              ? EntranceMathExamScreen(
                                  grade: grade,
                                  spec: spec,
                                  isPromotion: true,
                                  promotionStep: next ??
                                      EntranceStartStep(grade: promoGrade ?? grade),
                                )
                              : EntranceSubjectExamScreen(
                                  subject: subject,
                                  grade: grade,
                                  spec: spec,
                                  isPromotion: true,
                                  promotionStep: EntranceStartStep(
                                    grade: promoGrade ??
                                        next?.grade ??
                                        grade,
                                  ),
                                ),
                        ),
                      );
                    },
              child: const Text('도전하기'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${subject.labelKo} ${result.score}점',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '잘했어! 다음 단계($nextLabel) 문제도 풀어 볼래?\n${EntrancePromotion.questionCount}문항 · ${EntrancePromotion.minutes}분이야. 지금은 넘어가도 돼.',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
