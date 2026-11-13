import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/theme/app_typography.dart'; // for ButtonScale
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_word_learning_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';

/// 3단계: 결과 보고 + 틀린 문제 오답노트 연결
class EnglishReorderResultScreen extends ConsumerWidget {
  const EnglishReorderResultScreen({
    super.key,
    required this.result,
    required this.originalPassage,
  });

  final EnglishReorderSessionResult result;
  final EnglishPassage originalPassage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acc = (result.accuracy * 100).round();
    final grade = result.gradeLabel;
    final totalSec = (result.totalElapsedMs / 1000).toStringAsFixed(1);
    final wrongs = result.attempts.where((a) => !a.isCorrect).toList();

    Color gradeColor(String g) => switch (g) {
          'S' => const Color(0xFFFFD54F),
          'A' => const Color(0xFF81C784),
          'B' => const Color(0xFF64B5F6),
          _ => const Color(0xFFE57373),
        };

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('결과 보고서'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: ChalkboardFrame(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 왼쪽: 성적 요약 (수학 결과 스타일 재사용)
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('등급', style: TextStyle(color: Colors.white70, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(
                                    grade,
                                    style: TextStyle(
                                      color: gradeColor(grade),
                                      fontSize: 72,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$acc점',
                                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 16),
                                  Text('지문: ${result.passageTitle}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Container(width: 1.2, color: Colors.white24, margin: const EdgeInsets.symmetric(vertical: 8)),

                        // 오른쪽: 상세 스탯 + 오답 미리보기
                        Expanded(
                          flex: 6,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(result.passageTitle, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                _StatRow(label: '전체 문제', value: '${result.totalCount}'),
                                _StatRow(label: '맞힌 문제', value: '${result.correctCount}'),
                                _StatRow(label: '틀린 문제', value: '${result.wrongCount}'),
                                _StatRow(label: '정확도', value: '$acc%'),
                                _StatRow(label: '소요 시간', value: '${totalSec}s', showDivider: false),
                                if (wrongs.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  const Text('틀린 문제 (오답 노트에 저장 가능)', style: TextStyle(color: Color(0xFFE57373), fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  ...wrongs.take(3).map((w) => _WrongPreview(attempt: w)).toList(),
                                  if (wrongs.length > 3)
                                    Text('외 ${wrongs.length - 3}개...', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 액션 버튼들 (3단계: 결과보고 + 오답노트 연결 + 단어시험 검토)
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (wrongs.isNotEmpty)
                        StarBurstButton(
                          scale: ButtonScale.medium,
                          onPressed: () async {
                            // 오답노트에 저장
                            final repo = ref.read(englishWrongRepositoryProvider);
                            final records = wrongs.map((w) => EnglishReorderWrongRecord(
                                  id: 'wr_${DateTime.now().microsecondsSinceEpoch}_${w.hashCode}',
                                  passageTitle: result.passageTitle,
                                  sentences: w.item.sentencesInCorrectOrder,
                                  userOrder: w.selectedOption != null
                                      ? [w.selectedOption!]
                                      : w.userOrder,
                                  timestamp: DateTime.now(),
                                )).toList();
                            await repo.addWrongs(records);
                            ref.read(englishWrongRefreshProvider.notifier).refresh();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('오답노트에 저장했습니다. 나중에 다시 풀 수 있어요.')),
                              );
                            }
                          },
                          child: const Text('오답노트에 저장'),
                        ),

                      // 새 단어 학습모드 (지문을 선택했을 때와 동일한 경험)
                      StarBurstButton(
                        scale: ButtonScale.medium,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EnglishPassageWordLearningScreen(
                                passage: originalPassage,
                              ),
                            ),
                          );
                        },
                        child: const Text('이 지문으로 단어시험 만들기'),
                      ),

                      StarBurstButton(
                        scale: ButtonScale.medium,
                        onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                        child: const Text('제작소로 돌아가기'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value, this.showDivider = true});
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70)),
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          ),
          if (showDivider) const Divider(color: Colors.white24, height: 6),
        ],
      ),
    );
  }
}

class _WrongPreview extends StatelessWidget {
  const _WrongPreview({required this.attempt});
  final ReorderAttempt attempt;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('정답:', style: TextStyle(color: Color(0xFF81C784), fontSize: 11, fontWeight: FontWeight.bold)),
          Text(
            attempt.item.correctSequence ??
                attempt.item.options?.elementAt(attempt.item.correctIndex ?? 0) ??
                attempt.item.sentencesInCorrectOrder.join(' / '),
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 3),
          const Text('내 선택:', style: TextStyle(color: Color(0xFFE57373), fontSize: 11, fontWeight: FontWeight.bold)),
          Text(
            attempt.selectedOption ?? attempt.userOrder.join(' / '),
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
