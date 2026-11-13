import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 문제 생산소에서 지문 선택 시 표시되는 우주 테마 확인 팝업.
///
/// [CosmicDialogShell] 이 본문 스크롤·하단 액션 고정을 담당하므로
/// 여기서는 스크롤 래퍼 없이 내용만 구성합니다.
class PassageProductionLaunchDialog extends StatelessWidget {
  const PassageProductionLaunchDialog({super.key, required this.passage});

  final EnglishPassage passage;

  static Future<bool?> show(BuildContext context, EnglishPassage passage) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => PassageProductionLaunchDialog(passage: passage),
    );
  }

  bool get _hasAiData => passage.aiProblemBanks?.isNotEmpty ?? false;

  int get _aiTypeCount {
    final banks = passage.aiProblemBanks;
    if (banks == null || banks.isEmpty) return 0;
    return banks.entries.where((e) {
      final v = e.value;
      if (v is List) return v.isNotEmpty;
      if (v is Map) return v.isNotEmpty;
      return false;
    }).length;
  }

  String get _previewText {
    final text = passage.displayText.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length <= 180) return text;
    return '${text.substring(0, 180)}…';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const accent = Colors.amberAccent;

    return CosmicDialogShell(
      title: l10n.passageProductionLaunchTitle,
      accentColor: accent,
      maxWidth: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: CosmicDialogShell.cancelButtonStyle,
          child: Text(l10n.cancel),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.rocket_launch_outlined, size: 18),
          label: Text(l10n.passageProductionLaunchButton),
          style: CosmicDialogShell.primaryButtonStyle(accent),
        ),
      ],
      // 스크롤은 CosmicDialogShell 본문 Flexible 영역에서 처리
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: accent,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  passage.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _infoChip(
                      Icons.format_list_numbered,
                      l10n.sentenceCount(passage.sentences.length),
                    ),
                    _infoChip(Icons.school_outlined, passage.level),
                    _infoChip(
                      _hasAiData
                          ? Icons.auto_awesome
                          : Icons.hourglass_empty_outlined,
                      _hasAiData
                          ? l10n.passageAiDataCount(_aiTypeCount)
                          : l10n.passageNoAiData,
                      highlight: _hasAiData,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.passageProductionLaunchDesc,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Text(
              _previewText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 12,
                height: 1.45,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.availableProductionTypes,
            style: const TextStyle(
              color: accent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _TypeChip(label: l10n.typeReorder),
              _TypeChip(label: l10n.typeWordArrangement),
              _TypeChip(label: l10n.typeInsertion),
              _TypeChip(label: l10n.typeVocabReinforcement),
              _TypeChip(label: l10n.typeAiProblem),
              _TypeChip(label: l10n.typePassageAnalysis),
            ],
          ),
          // 스크롤 끝 여유 (하단 고정 버튼과 겹치지 않도록)
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.greenAccent.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlight
              ? Colors.greenAccent.withValues(alpha: 0.5)
              : Colors.white24,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlight ? Colors.greenAccent : Colors.white54,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: highlight ? Colors.greenAccent : Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amberAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.amberAccent,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
