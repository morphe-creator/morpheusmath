import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/domain/practical_exam_builder.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 실전 시험 — 문제 수 선택 (10~30, 5단위).
Future<int?> showPracticalExamCountDialog({
  required BuildContext context,
  required int passageCount,
  required int maxPossible,
}) {
  if (maxPossible <= 0) return Future.value(null);

  var selected = PracticalExamBuilder.minQuestions;
  if (selected > maxPossible) selected = maxPossible;
  final options = <int>[
    for (var n = PracticalExamBuilder.minQuestions;
        n <= PracticalExamBuilder.maxQuestions;
        n += 5)
      if (n <= maxPossible) n,
    for (var n = 1; n < PracticalExamBuilder.minQuestions; n++)
      if (n <= maxPossible) n,
  ]..sort();
  if (options.isEmpty) options.add(maxPossible);
  if (!options.contains(selected)) selected = options.last;

  return showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlg) {
        final l10n = AppLocalizations.of(ctx)!;
        return CosmicDialogShell(
          title: l10n.practicalExamCountTitle,
          accentColor: Colors.deepOrangeAccent,
          maxWidth: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.practicalExamCountSubtitle(
                  passageCount,
                  maxPossible,
                  PracticalExamBuilder.maxPerPassage,
                ),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.practicalExamCountPrompt,
                style: const TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...options.map(
                (n) => RadioListTile<int>(
                  value: n,
                  groupValue: selected,
                  onChanged: (v) => setDlg(() => selected = v ?? selected),
                  title: Text(
                    l10n.practicalExamCountOption(n),
                    style: const TextStyle(color: Colors.white),
                  ),
                  activeColor: Colors.deepOrangeAccent,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
              ),
              child: Text(l10n.start),
            ),
          ],
        );
      },
    ),
  );
}