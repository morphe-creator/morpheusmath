import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 동사 3단 변화 — 현재·과거·분사형 (컴팩트, Wrap으로 오버플로우 방지)
class WordVerbFormsSummary extends StatelessWidget {
  const WordVerbFormsSummary({
    super.key,
    required this.forms,
    this.fontSize = 10,
    this.spacing = 4,
    this.runSpacing = 3,
  });

  final VerbForms forms;
  final double fontSize;
  final double spacing;
  final double runSpacing;

  static bool isVerbCloze(WordClozeData? cloze) =>
      cloze != null && cloze.agreement.wordClass == 'verb';

  static bool isVerbWord(WordEntry word, WordClozeData? cloze) =>
      word.pos == 'verb' || isVerbCloze(cloze);

  /// 목록·학습 화면용 — 동사일 때 보강된 [VerbForms], 아니면 null
  static VerbForms? formsForDisplay({
    required WordEntry word,
    WordClozeData? cloze,
  }) {
    if (!isVerbWord(word, cloze)) return null;
    if (cloze != null) return enrich(cloze.verbForms);
    return enrich(VerbForms(base: word.en));
  }

  /// 누락된 과거·분사형을 규칙 기반으로 보완
  static VerbForms enrich(VerbForms forms) {
    final base = forms.base.trim();
    if (base.isEmpty) return forms;
    final past = forms.past?.trim();
    final resolvedPast =
        (past != null && past.isNotEmpty) ? past : _regularPast(base);
    final ing = forms.presentParticiple?.trim();
    final resolvedIng =
        (ing != null && ing.isNotEmpty) ? ing : _regularPresentParticiple(base);
    final ed = forms.pastParticiple?.trim();
    final resolvedEd =
        (ed != null && ed.isNotEmpty) ? ed : resolvedPast;
    return VerbForms(
      base: base,
      thirdSingular: forms.thirdSingular,
      past: resolvedPast,
      presentParticiple: resolvedIng,
      pastParticiple: resolvedEd,
    );
  }

  static List<({String label, String form})> parts(VerbForms forms) {
    final enriched = enrich(forms);
    final out = <({String label, String form})>[
      (label: '현재', form: enriched.base),
      (label: '과거', form: enriched.past!),
    ];
    final ing = enriched.presentParticiple!;
    final ed = enriched.pastParticiple!;
    if (ed != ing) {
      out.add((label: '분사', form: '$ing/$ed'));
    } else {
      out.add((label: '분사', form: ing));
    }
    return out;
  }

  static String _regularPast(String base) {
    final b = base.toLowerCase();
    if (b.endsWith('e')) return '${b}d';
    if (b.endsWith('y') && b.length > 1 && !_isVowel(b[b.length - 2])) {
      return '${b.substring(0, b.length - 1)}ied';
    }
    return '${b}ed';
  }

  static String _regularPresentParticiple(String base) {
    final b = base.toLowerCase();
    if (b.endsWith('e') && !b.endsWith('ee')) {
      return '${b.substring(0, b.length - 1)}ing';
    }
    return '${b}ing';
  }

  static bool _isVowel(String c) => 'aeiou'.contains(c);

  @override
  Widget build(BuildContext context) {
    final items = parts(forms);
    final labelStyle = TextStyle(
      color: WordLibraryPalette.goldLight.withValues(alpha: 0.85),
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
    );
    final formStyle = TextStyle(
      color: Colors.white70,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
    );

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: [
        for (final p in items)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${p.label} ', style: labelStyle),
                TextSpan(text: p.form, style: formStyle),
              ],
            ),
          ),
      ],
    );
  }
}