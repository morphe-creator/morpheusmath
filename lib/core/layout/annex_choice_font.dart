import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';

/// 짧은 변이 600 미만이면 1이다. 기본 테스트 창 800×600은 배율 1을 유지한다.
/// 800에서는 약 1.57, 880 이상에서는 1.8이다.
double annexChoiceDeviceFactor(Size size) {
  final shortest = size.shortestSide;
  if (shortest < 600) return 1;
  final t = ((shortest - 600) / 280).clamp(0.0, 1.0);
  return 1 + t * 0.8;
}

double annexChoiceEffectiveScale(BuildContext context, double saved) {
  return annexChoiceDeviceFactor(MediaQuery.sizeOf(context)) * saved;
}

/// 고정 칸 보기에 배율을 곱한다. 칸이 놀이 폭보다 넓어지지 않게 막는다.
double annexChoiceBox(double fitted, double scale, double room) {
  final grown = fitted * scale;
  if (!room.isFinite || room <= 1) return grown;
  return grown.clamp(1.0, room).toDouble();
}

/// 글자가 흐르는 보기에만 글자 배율을 얹는다.
class AnnexChoiceFontScope extends ConsumerWidget {
  const AnnexChoiceFontScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(annexChoiceFontScaleProvider);
    final effective = annexChoiceEffectiveScale(context, saved);
    final media = MediaQuery.of(context);
    final base = media.textScaler.scale(1);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(base * effective)),
      child: child,
    );
  }
}

/// 고정 칸 크기를 계산할 때 저장 배율을 넘긴다.
class AnnexChoiceScale extends ConsumerWidget {
  const AnnexChoiceScale({super.key, required this.builder});

  final Widget Function(BuildContext context, double scale) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = annexChoiceEffectiveScale(
      context,
      ref.watch(annexChoiceFontScaleProvider),
    );
    return builder(context, scale);
  }
}

/// 앱 바 설정 버튼 바로 앞에 두는 보기 글자 조절.
class AnnexChoiceFontControls extends ConsumerWidget {
  const AnnexChoiceFontControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(annexChoiceFontScaleProvider);
    final canDecrease = saved > kAnnexChoiceFontScaleMin + 0.001;
    final canIncrease = saved < kAnnexChoiceFontScaleMax - 0.001;
    final percent = (saved * 100).round();
    final color = IconTheme.of(context).color;
    return Row(
      key: const Key('annex-choice-font-controls'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: '보기 글자 $percent%',
          child: Icon(Icons.format_size, size: 18, color: color),
        ),
        IconButton(
          key: const Key('annex-choice-font-down'),
          tooltip: '보기 글자 축소',
          onPressed: canDecrease
              ? () => ref.read(annexChoiceFontScaleProvider.notifier).decrease()
              : null,
          icon: const Icon(Icons.remove, size: 18),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: const Size(32, 32),
          ),
        ),
        IconButton(
          key: const Key('annex-choice-font-up'),
          tooltip: '보기 글자 확대',
          onPressed: canIncrease
              ? () => ref.read(annexChoiceFontScaleProvider.notifier).increase()
              : null,
          icon: const Icon(Icons.add, size: 18),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: const Size(32, 32),
          ),
        ),
      ],
    );
  }
}
