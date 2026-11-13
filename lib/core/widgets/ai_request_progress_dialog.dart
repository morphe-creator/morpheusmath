import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/ai_request_runner.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// AI 요청 진행·재시도 상태를 표시하는 팝업.
class AiRequestProgressDialog extends StatelessWidget {
  const AiRequestProgressDialog({
    super.key,
    required this.notifier,
    this.accentColor = const Color(0xFF81C784),
  });

  final ValueNotifier<AiRequestProgressSnapshot> notifier;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ValueListenableBuilder<AiRequestProgressSnapshot>(
        valueListenable: notifier,
        builder: (context, snap, _) {
          final l10n = AppLocalizations.of(context)!;
          final attemptProgress = snap.maxAttempts <= 0
              ? 0.0
              : (snap.attempt / snap.maxAttempts).clamp(0.0, 1.0);

          return CosmicDialogShell(
            title: snap.taskTitle,
            accentColor: snap.isFailed ? const Color(0xFFE57373) : accentColor,
            maxWidth: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        snap.attempt > 0
                            ? l10n.aiRequestAttemptProgress(snap.attempt, snap.maxAttempts)
                            : l10n.aiRequestPreparing,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (snap.isRunning && !snap.isFailed)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    if (snap.isComplete && !snap.isFailed)
                      Icon(Icons.check_circle, color: accentColor, size: 20),
                    if (snap.isFailed)
                      const Icon(Icons.error_outline, color: Color(0xFFE57373), size: 20),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: snap.isComplete ? 1.0 : attemptProgress,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    color: snap.isFailed ? const Color(0xFFE57373) : accentColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  snap.statusMessage,
                  style: TextStyle(
                    color: snap.isFailed ? const Color(0xFFE57373) : Colors.white70,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                if (snap.gaps.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    l10n.aiRequestGenerationStatus,
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...snap.gaps.map(_gapRow),
                ],
                if (snap.isFailed && snap.errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    snap.errorMessage!,
                    style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.35),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (snap.isRunning && snap.attempt > 1 && !snap.isFailed) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.aiRequestRetryHint,
                    style: const TextStyle(color: Colors.white38, fontSize: 11, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _gapRow(AiRequestGap gap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            gap.isSatisfied ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: gap.isSatisfied ? const Color(0xFF81C784) : Colors.white38,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              gap.label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          Text(
            '${gap.current}/${gap.target}',
            style: TextStyle(
              color: gap.isSatisfied ? const Color(0xFF81C784) : Colors.amberAccent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (!gap.isSatisfied) ...[
            const SizedBox(width: 6),
            Text(
              '(-${gap.remaining})',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}