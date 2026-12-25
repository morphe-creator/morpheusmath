import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_letter_screen.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_open.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 수학 입학 진단 통지표. 약한 영역을 누르면 그 단원으로 간다.
class EntranceMathResultScreen extends ConsumerWidget {
  const EntranceMathResultScreen({
    super.key,
    required this.result,
    required this.grade,
    this.promotionScore,
  });

  final EntranceSubjectResult result;
  final LearnerGradeChoice grade;
  final int? promotionScore;

  String _letterText() {
    final weak = result.weakItemScores;
    final name = weak.isEmpty
        ? null
        : (weak.first.titleKo.isNotEmpty
              ? weak.first.titleKo
              : weak.first.laneTitle);
    return switch (result.verdict) {
      EntranceVerdict.ahead =>
        name == null
            ? '잘했어! 네 학년 문제를 거의 다 맞혔어. 다음 단계도 도전해 볼 수 있어.'
            : '잘했어! 조금만 더 보면 좋을 곳은 $name 쪽이야.',
      EntranceVerdict.onLevel =>
        name == null
            ? '네 학년 수준이야. 매일 학습에서 차근차근 이어서 보자.'
            : '네 학년 수준이야. 오늘은 $name부터 함께 보완하자.',
      EntranceVerdict.below =>
        name == null
            ? '한 학년 아래 개념부터 같이 채워 보자. 천천히 가면 돼.'
            : '한 학년 아래 개념부터 같이 보자. 오늘은 $name부터 시작하자.',
    };
  }

  /// 학생에게 보이는 단원 이름. 내부 ID(`elab:…` 등)는 보여 주지 않는다.
  String _unitTitle(String levelId) {
    final old = findSkillLevel(levelId)?.titleKo;
    if (old != null && old.isNotEmpty) return old;
    for (final i in result.itemScores) {
      if (i.levelId == levelId && i.titleKo.isNotEmpty) return i.titleKo;
    }
    return entranceNewLabTitleOf(levelId) ??
        (isEntranceNewLabLevelId(levelId) ? '새 학습소 단원' : levelId);
  }

  Future<void> _openUnit(
    BuildContext context,
    WidgetRef ref,
    String levelId,
  ) async {
    if (isEntranceNewLabLevelId(levelId)) {
      if (parseEntranceNewLabLevelId(levelId) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('이 단원은 지금은 없어요. 기록은 그대로 두었어요.')),
        );
        return;
      }
      await ref
          .read(entranceExamControllerProvider.notifier)
          .setFirstMissionHint(EntranceSubject.math, levelId);
      if (!context.mounted) return;
      tryOpenEntranceUnit(context, levelId);
      return;
    }
    final level = findSkillLevel(levelId);
    if (level == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이 단원은 지금은 없어요. 기록은 그대로 두었어요.')),
      );
      return;
    }
    await ref
        .read(entranceExamControllerProvider.notifier)
        .setFirstMissionHint(EntranceSubject.math, levelId);
    if (!context.mounted) return;
    context.push('${AppRoutes.mathQuiz}?levelId=$levelId&count=10');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weak = result.weakItemScores;
    final promo = promotionScore;
    final scopes = result.itemScores
        .map((item) => entranceHighMathScopeLabelOfLevel(item.levelId))
        .toSet();
    final scope = scopes.length == 1 ? scopes.single : null;
    return MathDiagnosticPaperScaffold(
      title: '수학 성적통지표',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('다음 과목 진단'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: () {
                if (context.canPop()) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                } else {
                  context.go(AppRoutes.main);
                }
              },
              child: const Text('로비로'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          EntranceLetterAutoOpener(
            subject: EntranceSubject.math,
            result: result,
            grade: grade,
            studentName: entranceStudentDisplayName(ref),
          ),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${grade.labelKo} · ${scope ?? '수학'}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${result.score}',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 44,
                        height: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6, left: 4),
                      child: Text(
                        '점',
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      result.verdict.labelKo,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                if (promo != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    promo >= EntrancePromotion.threshold
                        ? '승급 테스트 $promo점 · 시작 단계가 ${result.startStep.labelKo}(으)로 올랐어요.'
                        : '승급 테스트 $promo점 · 지금은 ${result.startStep.labelKo}에서 시작해요.',
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      height: 1.4,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    '매일 학습 시작 단계  ${result.startStep.labelKo}',
                    style: const TextStyle(color: SocialStudyChrome.inkSoft),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '영역별 결과',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                for (final a in result.areas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${a.area.labelKo}  ${a.correct}/${a.total}  ·  ${a.verdict.labelKo}',
                      style: const TextStyle(color: SocialStudyChrome.ink),
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  '약한 영역 · 누르면 그 단원으로',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                if (weak.isEmpty)
                  const Text(
                    '틀린 단원이 거의 없어요.',
                    style: TextStyle(color: SocialStudyChrome.inkSoft),
                  )
                else
                  for (final w in weak)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: const Color(0x14B23A2E),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openUnit(context, ref, w.levelId),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _unitTitle(w.levelId),
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  w.laneTitle,
                                  style: const TextStyle(
                                    color: SocialStudyChrome.inkSoft,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.chevron_right,
                                  color: SocialStudyChrome.inkSoft,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '수학 매일 학습이 열렸어요',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.firstMissionLevelId == null
                      ? '로비 미션함에 수학이 담겨요.'
                      : '오늘의 첫 미션은 ${_unitTitle(result.firstMissionLevelId!)}부터예요.',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          MathDiagnosticPaperCard(
            onTap: () => showEntranceLetter(
              context: context,
              ref: ref,
              subject: EntranceSubject.math,
              result: result,
              grade: grade,
              studentName: entranceStudentDisplayName(ref),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '호롱의 편지 도착',
                  style: TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _letterText(),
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
