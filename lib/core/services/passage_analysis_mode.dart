import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/server_ai_proxy.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';

enum PassageAnalysisMode { fast, precise }

extension PassageAnalysisModeX on PassageAnalysisMode {
  String get labelKo => this == PassageAnalysisMode.fast ? '빠른 분석' : '정밀 분석';

  String get descriptionKo => this == PassageAnalysisMode.fast
      ? '핵심 내용을 빠르게 정리합니다.'
      : '문장 구조와 근거까지 더 자세히 분석합니다.';

  CloudAIProvider get provider => this == PassageAnalysisMode.fast
      ? CloudAIProvider.grok
      : CloudAIProvider.openai;
}

Future<PassageAnalysisMode?> showPassageAnalysisModeDialog(
  BuildContext context, {
  PassageAnalysisMode initial = PassageAnalysisMode.precise,
}) {
  return showDialog<PassageAnalysisMode>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('AI 분석 방식 선택'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeOption(
            mode: PassageAnalysisMode.fast,
            selected: initial == PassageAnalysisMode.fast,
            onTap: () => Navigator.of(dialogContext).pop(PassageAnalysisMode.fast),
          ),
          const SizedBox(height: 10),
          _ModeOption(
            mode: PassageAnalysisMode.precise,
            selected: initial == PassageAnalysisMode.precise,
            onTap: () => Navigator.of(dialogContext).pop(PassageAnalysisMode.precise),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('취소'),
        ),
      ],
    ),
  );
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final PassageAnalysisMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = mode == PassageAnalysisMode.fast ? Colors.teal : Colors.indigo;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: selected ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: selected ? 0.8 : 0.3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              mode == PassageAnalysisMode.fast
                  ? Icons.bolt_outlined
                  : Icons.auto_awesome_outlined,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mode.labelKo, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(mode.descriptionKo),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }
}

const preciseAnalysisFallbackSnackMessage =
    '정밀 분석 지연으로 빠른 분석으로 전환해 완료했습니다.';

void beginPreciseAnalysisFallbackWatch() =>
    ServerAiProxy.beginFallbackWatch();

void showPreciseAnalysisFallbackSnackBarIfNeeded(BuildContext context) {
  if (!context.mounted) return;
  if (!ServerAiProxy.consumeOpenaiToGrokFallback()) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text(preciseAnalysisFallbackSnackMessage)),
  );
}
