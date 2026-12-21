import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

export 'package:morpheusmath/core/services/settings_repository.dart'
    show kWordStudyFontScaleMax, kWordStudyFontScaleMin;

final wordStudyFontScaleProvider =
    NotifierProvider<WordStudyFontScaleNotifier, double>(
      WordStudyFontScaleNotifier.new,
    );

class WordStudyFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).wordStudyFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(kWordStudyFontScaleMin, kWordStudyFontScaleMax);
    await ref.read(settingsRepositoryProvider).setWordStudyFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kWordStudyFontScaleStep);

  Future<void> increase() => setScale(state + kWordStudyFontScaleStep);
}

double wordStudyFontSize(BuildContext context, WidgetRef ref, double base) {
  return scaledFont(context, base) * ref.watch(wordStudyFontScaleProvider);
}

/// 단어 학습 화면 — 글자·여백·카드 크기를 함께 배율 적용.
class WordStudyMetrics {
  WordStudyMetrics(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  double get scale => ref.watch(wordStudyFontScaleProvider);

  double fs(double base) => wordStudyFontSize(context, ref, base);

  double sp(double base) => scaledSpacing(context, base) * scale;
}

class WordStudyFontScaleControls extends ConsumerWidget {
  const WordStudyFontScaleControls({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(wordStudyFontScaleProvider);
    final canDecrease = scale > kWordStudyFontScaleMin + 0.001;
    final canIncrease = scale < kWordStudyFontScaleMax - 0.001;
    final paper = WordNotebook.active(context);
    final accent = paper ? PaperTokens.socialAccent : Colors.lightGreenAccent;
    final iconSize = responsiveScaled(
      context,
      phone: compact ? 16 : 18,
      tablet: compact ? 20 : 22,
    );
    final btnConstraints = compact
        ? const BoxConstraints(minWidth: 44, minHeight: 44)
        : const BoxConstraints(minWidth: 44, minHeight: 44);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper ? PaperTokens.card : Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '글자 축소',
            onPressed: canDecrease
                ? () => ref.read(wordStudyFontScaleProvider.notifier).decrease()
                : null,
            icon: Icon(Icons.remove, size: iconSize, color: accent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              color: accent,
              fontSize: responsiveScaled(
                context,
                phone: compact ? 10 : 11,
                tablet: compact ? 12 : 13,
              ),
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: '글자 확대',
            onPressed: canIncrease
                ? () => ref.read(wordStudyFontScaleProvider.notifier).increase()
                : null,
            icon: Icon(Icons.add, size: iconSize, color: accent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
