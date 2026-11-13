import 'package:flutter/material.dart';

/// 잠긴 다음 단어장을 눌렀을 때의 선택.
enum PreviousUnitTestChoice {
  /// 바로 앞 단어장의 테스트로 들어간다.
  enterTest,

  /// 만능별로 누른 단어장만 연다.
  unlockWithStars,
}

/// 이전 단원 테스트를 마쳐야 다음 단어장이 열린다는 안내.
///
/// [previousTitle]이 있으면 그 단원 테스트로 바로 들어갈지를 묻는다.
Future<PreviousUnitTestChoice?> showPreviousUnitTestDialog(
  BuildContext context, {
  required String? previousTitle,
  required int starCost,
  required bool canSpendStars,
}) {
  final title = previousTitle?.trim();
  final hasPrevious = title != null && title.isNotEmpty;
  return showDialog<PreviousUnitTestChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('이전 단원 테스트'),
      content: Text(
        hasPrevious
            ? '이전 단원의 테스트를 완료해야 진행할 수 있습니다.\n\n'
                  '바로 이전 단원 「$title」 테스트로 들어갈까요?'
            : '이전 단원의 테스트를 완료해야 진행할 수 있습니다.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: canSpendStars
              ? () => Navigator.of(
                  dialogContext,
                ).pop(PreviousUnitTestChoice.unlockWithStars)
              : null,
          child: Text('만능별 $starCost개로 열기'),
        ),
        if (hasPrevious)
          FilledButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(PreviousUnitTestChoice.enterTest),
            child: const Text('테스트로 들어가기'),
          ),
      ],
    ),
  );
}
