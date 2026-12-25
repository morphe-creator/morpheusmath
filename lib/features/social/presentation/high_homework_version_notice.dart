import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';

/// Recipient app versions are not advertised to the sender. Do not assume an
/// unknown client can open a high-school learning center assignment.
Future<bool> confirmHighHomeworkRecipientVersion(
  BuildContext context, {
  required Iterable<String> stageIds,
}) async {
  if (!stageIds.any(ElemHomework.isHighStage)) return true;
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const Text('학생 앱 버전 확인'),
          content: const Text(
            '고등 학습소 숙제를 열려면 받는 학생의 앱이 1.1.0(44) 이상이어야 해요. '
            '학생의 설치 버전은 여기서 확인할 수 없어요. 업데이트를 확인한 뒤 보내 주세요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('돌아가기'),
            ),
            FilledButton(
              key: const Key('confirm-high-homework-version'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('버전 확인 후 보내기'),
            ),
          ],
        ),
      ) ??
      false;
}
