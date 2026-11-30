import 'package:flutter/material.dart';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_setup_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 1단계 임시 화면. 과목별 시험 화면은 2단계부터 연결한다.
/// 수학(중·고)만 기존 수학 진단평가로 가는 버튼을 둔다(입학 결과에는 아직 기록하지 않음).
class EntranceExamPlaceholderScreen extends StatelessWidget {
  const EntranceExamPlaceholderScreen({
    super.key,
    required this.subject,
    required this.spec,
    required this.grade,
  });

  final EntranceSubject subject;
  final EntranceSubjectSpec spec;
  final LearnerGradeChoice grade;

  bool get _canOpenMathDiagnostic =>
      subject == EntranceSubject.math && grade.supportsMathDiagnostic;

  @override
  Widget build(BuildContext context) {
    final areas = [
      for (final e in spec.areaCounts.entries)
        if (!e.key.isFutureSlot) '${e.key.labelKo} ${e.value}',
    ].join(' · ');
    return MathDiagnosticPaperScaffold(
      title: '${subject.labelKo} 입학 진단',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('돌아가기'),
            ),
          ),
          if (_canOpenMathDiagnostic) ...[
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MathDiagnosticSetupScreen(),
                  ),
                ),
                child: const Text('수학 진단평가 열기'),
              ),
            ),
          ],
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
                  '${grade.labelKo} · ${spec.summaryKo}',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  areas,
                  style: const TextStyle(color: SocialStudyChrome.inkSoft),
                ),
                const SizedBox(height: 12),
                const Text(
                  '시험 화면을 준비하고 있어요. 곧 이 자리에서 바로 풀 수 있어요.',
                  style: TextStyle(color: SocialStudyChrome.ink, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
