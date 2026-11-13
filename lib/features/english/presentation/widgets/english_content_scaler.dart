import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

export 'package:morpheusmath/core/services/settings_repository.dart'
    show
        kPassagePanelFontScaleDefault,
        kPassagePanelFontScaleMax,
        kPassagePanelFontScaleMin,
        kPassagePanelFontScaleStep,
        kOptionPanelFontScaleMax,
        kOptionPanelFontScaleMin,
        kOptionPanelFontScaleStep,
        kVocabReinforcementFontScaleMax,
        kVocabReinforcementFontScaleMin,
        kAnalysisPanelFontScaleDefault,
        kAnalysisPanelFontScaleMax,
        kAnalysisPanelFontScaleMin,
        kAnalysisPanelFontScaleStep;

/// 지문 패널 추가 배율 — SharedPreferences에 저장되어 다음 진입 시에도 유지됩니다.
final passagePanelFontScaleProvider =
    NotifierProvider<PassagePanelFontScaleNotifier, double>(
  PassagePanelFontScaleNotifier.new,
);

class PassagePanelFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).passagePanelFontScale;

  Future<void> setScale(double scale) async {
    final clamped =
        scale.clamp(kPassagePanelFontScaleMin, kPassagePanelFontScaleMax);
    await ref.read(settingsRepositoryProvider).setPassagePanelFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kPassagePanelFontScaleStep);

  Future<void> increase() => setScale(state + kPassagePanelFontScaleStep);
}

/// 문제·보기 패널 추가 배율 — 지문 배율과 독립적으로 저장됩니다.
final optionPanelFontScaleProvider =
    NotifierProvider<OptionPanelFontScaleNotifier, double>(
  OptionPanelFontScaleNotifier.new,
);

class OptionPanelFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).optionPanelFontScale;

  Future<void> setScale(double scale) async {
    final clamped =
        scale.clamp(kOptionPanelFontScaleMin, kOptionPanelFontScaleMax);
    await ref.read(settingsRepositoryProvider).setOptionPanelFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kOptionPanelFontScaleStep);

  Future<void> increase() => setScale(state + kOptionPanelFontScaleStep);
}

/// 어휘력 강화(비-AI) 화면 글자 배율 — SharedPreferences에 저장됩니다.
final vocabReinforcementFontScaleProvider =
    NotifierProvider<VocabReinforcementFontScaleNotifier, double>(
  VocabReinforcementFontScaleNotifier.new,
);

class VocabReinforcementFontScaleNotifier extends Notifier<double> {
  @override
  double build() =>
      ref.read(settingsRepositoryProvider).vocabReinforcementFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(
      kVocabReinforcementFontScaleMin,
      kVocabReinforcementFontScaleMax,
    );
    await ref
        .read(settingsRepositoryProvider)
        .setVocabReinforcementFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() =>
      setScale(state - kVocabReinforcementFontScaleStep);

  Future<void> increase() =>
      setScale(state + kVocabReinforcementFontScaleStep);
}

/// 지문분석 오른쪽(해설) 패널 글자 배율 — SharedPreferences에 저장됩니다.
final analysisPanelFontScaleProvider =
    NotifierProvider<AnalysisPanelFontScaleNotifier, double>(
  AnalysisPanelFontScaleNotifier.new,
);

class AnalysisPanelFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).analysisPanelFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(
      kAnalysisPanelFontScaleMin,
      kAnalysisPanelFontScaleMax,
    );
    await ref.read(settingsRepositoryProvider).setAnalysisPanelFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kAnalysisPanelFontScaleStep);

  Future<void> increase() => setScale(state + kAnalysisPanelFontScaleStep);
}

double vocabReinforcementFontSize(
  BuildContext context,
  WidgetRef ref,
  double base,
) {
  return scaledFont(context, base) * ref.watch(vocabReinforcementFontScaleProvider);
}

/// 지문 전용 — 상위 [EnglishContentScaler] TextScaler와 이중 적용되지 않도록 함.
const TextScaler englishPassageTextScaler = TextScaler.noScaling;

/// 지문 실효 배율 = 전역 설정 × 지문 패널 추가 배율.
double englishPassageFontScale(WidgetRef ref) {
  final global = ref.watch(contentFontScaleProvider);
  final panel = ref.watch(passagePanelFontScaleProvider);
  return global * panel;
}

/// 설정·기기·지문 패널 배율을 반영한 지문 본문 글자 크기.
double englishContentFontSize(BuildContext context, WidgetRef ref, double base) {
  return scaledFont(context, base) * englishPassageFontScale(ref);
}

TextStyle englishPassageTextStyle(
  BuildContext context,
  WidgetRef ref, {
  double base = 13,
  Color color = Colors.white,
  double height = 1.4,
  FontWeight fontWeight = FontWeight.normal,
  TextDecoration? decoration,
  Color? decorationColor,
  double decorationThickness = 1,
}) {
  return TextStyle(
    color: color,
    fontSize: englishContentFontSize(context, ref, base),
    height: height,
    fontWeight: fontWeight,
    decoration: decoration,
    decorationColor: decorationColor,
    decorationThickness: decorationThickness,
  );
}

/// 지문 학습·문제 풀이 화면 본문 글자 크기 배율 적용 (오른쪽 문제·선지 영역).
class EnglishContentScaler extends ConsumerWidget {
  const EnglishContentScaler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(contentFontScaleProvider);
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(scale)),
      child: child,
    );
  }
}

/// 오른쪽 문제·보기 패널에만 적용되는 추가 배율.
class EnglishOptionPanelScaler extends ConsumerWidget {
  const EnglishOptionPanelScaler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(optionPanelFontScaleProvider);
    final mq = MediaQuery.of(context);
    final baseScale = mq.textScaler.scale(1);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(baseScale * scale)),
      child: child,
    );
  }
}

/// 어휘력 강화 화면 +/- 폰트 조절.
class VocabReinforcementFontScaleControls extends ConsumerWidget {
  const VocabReinforcementFontScaleControls({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(vocabReinforcementFontScaleProvider);
    final canDecrease = scale > kVocabReinforcementFontScaleMin + 0.001;
    final canIncrease = scale < kVocabReinforcementFontScaleMax - 0.001;
    final iconSize = compact ? 16.0 : 18.0;
    final btnConstraints = compact
        ? const BoxConstraints(minWidth: 28, minHeight: 28)
        : const BoxConstraints(minWidth: 32, minHeight: 32);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '글자 축소',
            onPressed: canDecrease
                ? () => ref
                    .read(vocabReinforcementFontScaleProvider.notifier)
                    .decrease()
                : null,
            icon: Icon(Icons.remove, size: iconSize, color: Colors.tealAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              color: Colors.tealAccent,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: '글자 확대',
            onPressed: canIncrease
                ? () => ref
                    .read(vocabReinforcementFontScaleProvider.notifier)
                    .increase()
                : null,
            icon: Icon(Icons.add, size: iconSize, color: Colors.tealAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// 지문 패널 우측 상단 +/- 폰트 조절.
class PassageFontScaleControls extends ConsumerWidget {
  const PassageFontScaleControls({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(passagePanelFontScaleProvider);
    final canDecrease = scale > kPassagePanelFontScaleMin + 0.001;
    final canIncrease = scale < kPassagePanelFontScaleMax - 0.001;
    final iconSize = compact ? 16.0 : 18.0;
    final btnConstraints = compact
        ? const BoxConstraints(minWidth: 28, minHeight: 28)
        : const BoxConstraints(minWidth: 32, minHeight: 32);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '지문 글자 축소',
            onPressed: canDecrease
                ? () => ref.read(passagePanelFontScaleProvider.notifier).decrease()
                : null,
            icon: Icon(Icons.remove, size: iconSize, color: Colors.amberAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              color: Colors.amberAccent,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: '지문 글자 확대',
            onPressed: canIncrease
                ? () => ref.read(passagePanelFontScaleProvider.notifier).increase()
                : null,
            icon: Icon(Icons.add, size: iconSize, color: Colors.amberAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// 문제·보기 패널 우측 상단 +/- 폰트 조절.
class OptionFontScaleControls extends ConsumerWidget {
  const OptionFontScaleControls({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(optionPanelFontScaleProvider);
    final canDecrease = scale > kOptionPanelFontScaleMin + 0.001;
    final canIncrease = scale < kOptionPanelFontScaleMax - 0.001;
    final iconSize = compact ? 16.0 : 18.0;
    final btnConstraints = compact
        ? const BoxConstraints(minWidth: 28, minHeight: 28)
        : const BoxConstraints(minWidth: 32, minHeight: 32);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '보기 글자 축소',
            onPressed: canDecrease
                ? () => ref.read(optionPanelFontScaleProvider.notifier).decrease()
                : null,
            icon: Icon(Icons.remove, size: iconSize, color: Colors.cyanAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              color: Colors.cyanAccent,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: '보기 글자 확대',
            onPressed: canIncrease
                ? () => ref.read(optionPanelFontScaleProvider.notifier).increase()
                : null,
            icon: Icon(Icons.add, size: iconSize, color: Colors.cyanAccent),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// 지문분석 오른쪽(해설) 패널 +/- 폰트 조절 — 앱바 설정 버튼과 같은 행에 둔다.
class AnalysisFontScaleControls extends ConsumerWidget {
  const AnalysisFontScaleControls({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(analysisPanelFontScaleProvider);
    final canDecrease = scale > kAnalysisPanelFontScaleMin + 0.001;
    final canIncrease = scale < kAnalysisPanelFontScaleMax - 0.001;
    final iconSize = compact ? 16.0 : 18.0;
    final btnConstraints = compact
        ? const BoxConstraints(minWidth: 28, minHeight: 28)
        : const BoxConstraints(minWidth: 32, minHeight: 32);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF80DEEA).withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '해설 글자 축소',
            onPressed: canDecrease
                ? () => ref.read(analysisPanelFontScaleProvider.notifier).decrease()
                : null,
            icon: Icon(Icons.remove, size: iconSize, color: const Color(0xFF80DEEA)),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
          Text(
            '${(scale * 100).round()}%',
            style: TextStyle(
              color: const Color(0xFF80DEEA),
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: '해설 글자 확대',
            onPressed: canIncrease
                ? () => ref.read(analysisPanelFontScaleProvider.notifier).increase()
                : null,
            icon: Icon(Icons.add, size: iconSize, color: const Color(0xFF80DEEA)),
            padding: EdgeInsets.zero,
            constraints: btnConstraints,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// 지문 패널 제목 + 우측 폰트 조절 버튼.
class PassagePanelHeader extends ConsumerWidget {
  const PassagePanelHeader(
    this.label, {
    super.key,
    this.compact = false,
    this.labelStyle,
  });

  final String label;
  final bool compact;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style: labelStyle ??
                TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: compact ? 12 : 13,
                ),
          ),
        ),
        PassageFontScaleControls(compact: compact),
      ],
    );
  }
}

/// 지문 본문 [Text] — 전역·지문 패널 배율이 반영됨.
class EnglishPassageText extends ConsumerWidget {
  const EnglishPassageText(
    this.text, {
    super.key,
    this.base = 13,
    this.color = Colors.white,
    this.height = 1.4,
    this.fontWeight = FontWeight.normal,
    this.textAlign,
  });

  final String text;
  final double base;
  final Color color;
  final double height;
  final FontWeight fontWeight;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(
      text,
      textAlign: textAlign,
      textScaler: englishPassageTextScaler,
      style: englishPassageTextStyle(
        context,
        ref,
        base: base,
        color: color,
        height: height,
        fontWeight: fontWeight,
      ),
    );
  }
}
