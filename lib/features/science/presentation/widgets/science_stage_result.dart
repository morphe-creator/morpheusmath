import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';

/// 과학 연습 결과 화면(밀도 시범): 별 0~3개, 개념·연습 틀린 개수, 환급 여부, 오답 다시 풀기.
///
/// 수학 결과 화면의 안내 칩(초록=별 지킴 / 주황=별 소모)과 「오답 다시 풀기」 흐름을 따른다.
class ScienceStageResult extends StatelessWidget {
  const ScienceStageResult({
    super.key,
    required this.title,
    required this.outcome,
    this.onRetryWrong,
    this.retryCorrect,
    this.retryTotal,
    this.onNextUnit,
    this.hasNextUnit = false,
    this.nextUnitLabel = '다음 단원',
    this.onBackToList,
  });

  final String title;
  final ScienceStarOutcome outcome;

  /// 틀린 문제가 있을 때 「오답 다시 풀기」. null이면 버튼을 숨긴다.
  final VoidCallback? onRetryWrong;

  /// 오답 다시 풀기를 마치고 돌아왔을 때 그 결과(기록·별은 바뀌지 않는다).
  final int? retryCorrect;
  final int? retryTotal;

  final VoidCallback? onNextUnit;
  final bool hasNextUnit;
  final String nextUnitLabel;
  final VoidCallback? onBackToList;

  @override
  Widget build(BuildContext context) {
    final high = outcome.stars >= 3;
    final accent = high ? Colors.greenAccent : Colors.orangeAccent;
    final retryDone = retryCorrect != null && retryTotal != null;
    return ChalkboardFrame(
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$title · 결과',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chalkTitle(context),
                ),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i < outcome.stars ? Icons.star : Icons.star_border,
                            key: ValueKey('science-result-star-$i'),
                            size: scaled(context, 40),
                            color: i < outcome.stars
                                ? const Color(0xFFFFD54F)
                                : Colors.white38,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: scaledSpacing(context, 4)),
                  Text(
                    '별 ${outcome.stars}개',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: scaledFont(context, 20),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: scaledSpacing(context, 2)),
                  Text(
                    '정답 ${outcome.correct}/${outcome.total} · ${outcome.percent}%',
                    textAlign: TextAlign.center,
                    style: AppTypography.chalkLabel(context),
                  ),
                  SizedBox(height: scaledSpacing(context, 8)),
                  if (outcome.conceptTotal > 0)
                    _line(
                      context,
                      '개념 문제',
                      '${outcome.conceptCorrect}/${outcome.conceptTotal}',
                    ),
                  _line(
                    context,
                    '연습 문제',
                    '${outcome.practiceCorrect}/${outcome.practiceTotal}',
                  ),
                  SizedBox(height: scaledSpacing(context, 6)),
                  _chip(
                    context,
                    outcome.wrongSummary,
                    outcome.wrong == 0 ? Colors.greenAccent : Colors.amberAccent,
                    Icons.edit_note,
                    key: const ValueKey('science-result-wrong'),
                  ),
                  SizedBox(height: scaledSpacing(context, 6)),
                  _chip(
                    context,
                    outcome.refundSummary,
                    accent,
                    Icons.star,
                    key: const ValueKey('science-result-refund'),
                  ),
                  if (retryDone) ...[
                    SizedBox(height: scaledSpacing(context, 6)),
                    _chip(
                      context,
                      '오답 다시 풀기 결과 $retryCorrect/$retryTotal · 별과 기록은 그대로다',
                      Colors.lightBlueAccent,
                      Icons.replay,
                      key: const ValueKey('science-result-retry'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: scaledSpacing(context, 8),
            runSpacing: 4,
            children: [
              if (onRetryWrong != null && outcome.wrong > 0)
                OutlinedButton(
                  onPressed: onRetryWrong,
                  child: const Text('오답 다시 풀기'),
                ),
              if (hasNextUnit && onNextUnit != null)
                FilledButton(
                  onPressed: onNextUnit,
                  child: Text(nextUnitLabel),
                ),
              if (onBackToList != null)
                OutlinedButton(
                  onPressed: onBackToList,
                  child: const Text('목록으로'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value) => Padding(
        padding: EdgeInsets.symmetric(vertical: scaledSpacing(context, 2)),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.chalkLabel(context))),
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: scaledFont(context, 14),
              ),
            ),
          ],
        ),
      );

  Widget _chip(
    BuildContext context,
    String text,
    Color color,
    IconData icon, {
    Key? key,
  }) =>
      Container(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: scaledFont(context, 12.5),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      );
}
