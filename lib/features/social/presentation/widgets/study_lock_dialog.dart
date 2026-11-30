import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 사회·비문학 학습소에서 잠긴 항목을 눌렀을 때 쓰는 해금 안내 창.
class StudyLockDialog extends StatelessWidget {
  const StudyLockDialog({
    super.key,
    this.title,
    required this.message,
    this.confirmLabel = '닫기',
    this.actionLabel,
  });

  final String? title;
  final String message;
  final String confirmLabel;
  final String? actionLabel;

  static const messageKey = ValueKey<String>('study-lock-message');
  static const confirmKey = ValueKey<String>('study-lock-close');
  static const actionKey = ValueKey<String>('study-lock-action');

  static Future<bool?> show(
    BuildContext context, {
    Key? key,
    String? title,
    required String message,
    String confirmLabel = '닫기',
    String? actionLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => StudyLockDialog(
        key: key,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        actionLabel: actionLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heading = title?.trim() ?? '';
    final action = actionLabel?.trim() ?? '';
    return Dialog(
      backgroundColor: SocialStudyChrome.paperCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: SocialStudyChrome.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (heading.isNotEmpty) ...[
              Text(
                heading,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              message,
              key: messageKey,
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    key: confirmKey,
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: SocialStudyChrome.ink,
                    ),
                    child: Text(confirmLabel),
                  ),
                ),
                if (action.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: actionKey,
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.seal,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(action),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
