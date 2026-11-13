import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 분석이 완성된 지문에서 사용자가 고른 다음 행동.
enum CompletedAnalysisChoice {
  /// 저장된 결과만 보고 학습 화면으로 바로 들어간다. 로그인·별·AI 없음.
  enter,

  /// 지금의 분석 흐름(로그인 확인, 별 차감 안내, AI 호출)을 다시 탄다.
  reanalyze,

  /// 기존처럼 암기 화면으로 간다.
  memorize,
}

/// 완성된 지문용 선택창. 바로 진입 / 재분석 (암기는 기존 경로 유지).
Future<CompletedAnalysisChoice?> showCompletedAnalysisChoiceDialog(
  BuildContext context,
) {
  return showDialog<CompletedAnalysisChoice>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '분석이 되어 있어요',
      accentColor: Colors.cyanAccent,
      maxWidth: 400,
      actions: [
        TextButton(
          key: const ValueKey('completed-analysis-cancel'),
          style: CosmicDialogShell.cancelButtonStyle,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('취소'),
        ),
        OutlinedButton(
          key: const ValueKey('completed-analysis-memorize'),
          onPressed: () => Navigator.of(ctx).pop(CompletedAnalysisChoice.memorize),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.amberAccent),
          child: const Text('암기'),
        ),
        OutlinedButton(
          key: const ValueKey('completed-analysis-reanalyze'),
          onPressed: () =>
              Navigator.of(ctx).pop(CompletedAnalysisChoice.reanalyze),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.cyanAccent),
          child: const Text('재분석'),
        ),
        FilledButton(
          key: const ValueKey('completed-analysis-enter'),
          onPressed: () => Navigator.of(ctx).pop(CompletedAnalysisChoice.enter),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.cyanAccent,
            foregroundColor: Colors.black87,
          ),
          child: const Text('바로 진입'),
        ),
      ],
      child: const Text(
        '저장된 분석으로 바로 들어가거나, 다시 분석할 수 있어요.',
        style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
      ),
    ),
  );
}

/// 바로 진입은 캐시만 쓰고, 재분석은 유료 AI 흐름을 탄다.
bool completedAnalysisOpensCachedOnly(CompletedAnalysisChoice choice) =>
    choice == CompletedAnalysisChoice.enter;

bool completedAnalysisStartsPaidFlow(CompletedAnalysisChoice choice) =>
    choice == CompletedAnalysisChoice.reanalyze;
