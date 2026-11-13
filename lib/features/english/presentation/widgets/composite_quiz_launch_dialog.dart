import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 종합 유형 출제 — 유형별 개수 선택 결과.
class CompositeQuizSelection {
  const CompositeQuizSelection({
    required this.countsByType,
    required this.totalCount,
  });

  final Map<String, int> countsByType;
  final int totalCount;

  bool get isEmpty => totalCount <= 0;
}

/// 종합 유형 유형 정의.
class CompositeQuizTypeOption {
  const CompositeQuizTypeOption({
    required this.id,
    required this.label,
    required this.available,
    this.requiresAi = false,
  });

  final String id;
  final String label;
  final int available;
  final bool requiresAi;
}

Future<CompositeQuizSelection?> showCompositeQuizLaunchDialog({
  required BuildContext context,
  required List<CompositeQuizTypeOption> types,
  int defaultPerType = 2,
}) async {
  final counts = <String, int>{
    for (final t in types)
      if (t.available > 0) t.id: min(defaultPerType, t.available),
  };

  return showDialog<CompositeQuizSelection>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setLocal) {
        final l10n = AppLocalizations.of(context)!;
        int total() => counts.values.fold(0, (a, b) => a + b);

        return CosmicDialogShell(
          title: l10n.compositeQuizLaunchTitle,
          accentColor: Colors.deepPurpleAccent,
          maxWidth: 460,
          maxHeight: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.compositeQuizLaunchBody,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 12),
                ...types.map((t) {
                  final enabled = t.available > 0;
                  final current = counts[t.id] ?? 0;
                  return Opacity(
                    opacity: enabled ? 1 : 0.45,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: current > 0
                              ? Colors.deepPurpleAccent.withValues(alpha: 0.7)
                              : Colors.white24,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.label,
                                  style: TextStyle(
                                    color: enabled ? Colors.white : Colors.white54,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  enabled
                                      ? l10n.compositeTypeAvailableWithAi(t.available)
                                      : l10n.compositeTypeUnavailable,
                                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: !enabled || current <= 0
                                ? null
                                : () => setLocal(() => counts[t.id] = current - 1),
                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                            color: Colors.white70,
                          ),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '$current',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.deepPurpleAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: !enabled || current >= t.available
                                ? null
                                : () => setLocal(() => counts[t.id] = current + 1),
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                            color: Colors.deepPurpleAccent,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Text(
                  l10n.compositeQuizTotalQuestions(total()),
                  style: TextStyle(
                    color: total() >= StarEconomy.compositeExamMinQuestions
                        ? Colors.amberAccent
                        : Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (total() < StarEconomy.compositeExamMinQuestions)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '종합 유형 시험은 최소 ${StarEconomy.compositeExamMinQuestions}문항 이상 선택해 주세요.',
                      style: TextStyle(
                        color: Colors.orangeAccent.withValues(alpha: 0.9),
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: total() >= StarEconomy.compositeExamMinQuestions
                  ? () => Navigator.pop(
                        ctx,
                        CompositeQuizSelection(
                          countsByType: Map<String, int>.from(counts)..removeWhere((_, v) => v <= 0),
                          totalCount: total(),
                        ),
                      )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.compositeQuizLaunchButton(total())),
            ),
          ],
        );
      },
    ),
  );
}

int min(int a, int b) => a < b ? a : b;