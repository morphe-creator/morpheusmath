/// 트리 위에 줄지어 놓는 소단원 노드와 연결선.
///
/// 대단원 노드 → 소단원 노드 … → 응용·심화 노드 순으로 한 줄에 놓는다.
/// 초등 학습소와 앞으로 만들 중등 학습소가 함께 쓴다(진도 키·id는 모른다. 값만 받는다).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 총괄평가 상태.
enum ElemFinalState {
  /// 이 노드에는 총괄평가가 없다(응용·심화).
  none,
  locked,
  open,
  passed,
}

class ElemSubunitNode extends StatelessWidget {
  const ElemSubunitNode({
    super.key,
    required this.nodeKey,
    required this.label,
    required this.title,
    required this.passed,
    required this.total,
    required this.finalState,
    required this.onTap,
    this.applied = false,
    this.available = true,
    this.statusText,
    this.circleAccent,
  });

  static const double width = 108;
  static const double stackH = 92;
  static const double circle = 52;

  final Key nodeKey;

  /// 원 안에 쓰는 번호 또는 짧은 글.
  final String label;
  final String title;
  final int passed;
  final int total;
  final ElemFinalState finalState;
  final bool applied;
  final bool available;
  final String? statusText;
  final Color? circleAccent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = total > 0 && passed >= total;
    final ring = circleAccent ?? (done ? EyChrome.seal : EyChrome.line);
    final flag = switch (finalState) {
      ElemFinalState.passed => EyChrome.seal,
      ElemFinalState.open => const Color(0xFFE0A106),
      _ => EyChrome.line,
    };
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: nodeKey,
          onTap: available ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            children: [
              SizedBox(
                height: stackH,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: circle,
                      height: circle,
                      child: CircularProgressIndicator(
                        value: total == 0
                            ? 0
                            : (passed / total).clamp(0.0, 1.0),
                        strokeWidth: 4,
                        backgroundColor: circleAccent ?? EyChrome.line,
                        color: circleAccent ?? EyChrome.seal,
                      ),
                    ),
                    Container(
                      width: circle - 10,
                      height: circle - 10,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: available
                            ? (circleAccent ?? EyChrome.paperCard)
                            : EyChrome.disabledFill,
                        border: Border.all(
                          color: ring,
                          width: done ? 2.5 : 1.2,
                        ),
                      ),
                      child: !available
                          ? const Icon(
                              Icons.lock_outline,
                              color: EyChrome.disabledInk,
                              size: 20,
                            )
                          : done
                          ? const Icon(
                              Icons.check_rounded,
                              color: EyChrome.seal,
                              size: 24,
                            )
                          : Text(
                              label,
                              style: TextStyle(
                                color: available
                                    ? (circleAccent == null
                                          ? EyChrome.seal
                                          : Colors.white)
                                    : EyChrome.disabledInk,
                                fontWeight: FontWeight.w900,
                                fontSize: applied ? 13 : 18,
                              ),
                            ),
                    ),
                    if (finalState != ElemFinalState.none)
                      Positioned(
                        right: 14,
                        bottom: 10,
                        child: Icon(Icons.flag_rounded, size: 20, color: flag),
                      ),
                  ],
                ),
              ),
              elemMathText(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                statusText ?? '유형 $passed/$total',
                style: const TextStyle(
                  color: EyChrome.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElemUnitMapNode extends StatelessWidget {
  const ElemUnitMapNode({
    super.key,
    required this.id,
    required this.title,
    this.keyPrefix = 'elem-unit',
    this.showStars = true,
    required this.index,
    required this.stars,
    required this.onTap,
    this.prereq,
  });

  static const width = 116.0;
  static const stackHeight = 92.0;

  final String id;
  final String title;
  final String keyPrefix;
  final bool showStars;
  final int index;
  final int? stars;
  final VoidCallback onTap;

  /// 노드 아래 「준비 개념」 단추(준비 개념이 있는 대단원만).
  final Widget? prereq;

  @override
  Widget build(BuildContext context) {
    final filled = stars ?? 0;
    final done = stars == 3;
    final ring = done ? EyChrome.seal : EyChrome.line;
    final node = Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('${keyPrefix}-$id'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            SizedBox(
              width: width,
              height: stackHeight,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    key: ValueKey('${keyPrefix}-circle-$id'),
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EyChrome.paperCard.withValues(
                        alpha: done ? 0.7 : 1,
                      ),
                      border: Border.all(color: ring, width: done ? 3 : 1.5),
                    ),
                    child: done
                        ? const Icon(
                            Icons.check_rounded,
                            color: EyChrome.seal,
                            size: 30,
                          )
                        : Text(
                            '$index',
                            style: const TextStyle(
                              color: EyChrome.seal,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                  ),
                  if (showStars)
                    Positioned(
                      top: 0,
                      child: Row(
                        key: ValueKey('${keyPrefix}-stars-$id'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < filled
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 13,
                              color: const Color(0xFFE0A106),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
    final chip = prereq;
    return SizedBox(
      width: width,
      child: chip == null
          ? node
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                node,
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: chip,
                ),
              ],
            ),
    );
  }
}

/// 노드 사이 연결선(원 중심 높이에 맞춘다).
class ElemChainLink extends StatelessWidget {
  const ElemChainLink({super.key});

  static const double width = 20;

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: width,
      height: ElemSubunitNode.stackH,
      child: Center(
        child: SizedBox(height: 2, child: ColoredBox(color: EyChrome.line)),
      ),
    );
  }
}

/// 대단원 줄 끝의 「연산 연습」 노드: 그 대단원의 기초 연산만 빠르게 되풀이한다.
class ElemDrillNode extends StatelessWidget {
  const ElemDrillNode({
    super.key,
    required this.nodeKey,
    required this.subtitle,
    required this.onTap,
  });

  final Key nodeKey;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ElemSubunitNode.width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: nodeKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            children: [
              SizedBox(
                height: ElemSubunitNode.stackH,
                child: Center(
                  child: Container(
                    width: ElemSubunitNode.circle,
                    height: ElemSubunitNode.circle,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EyChrome.seal,
                      border: Border.all(color: EyChrome.line, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
              const Text(
                '연산 연습',
                maxLines: 1,
                style: TextStyle(
                  color: EyChrome.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: EyChrome.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
