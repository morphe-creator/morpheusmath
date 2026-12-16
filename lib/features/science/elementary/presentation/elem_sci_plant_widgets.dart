/// 「매일 화분 키우기」 공용 작은 위젯: 단추·칩·카드 틀·색(대비 4.5:1 이상).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';

double plantContrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// 단추 색 모음. 모두 [plantContrast] 4.5:1 이상(테스트로 확인).
abstract final class ElemSciPlantPalette {
  static const water = Color(0xFF1565C0);
  static const sun = Color(0xFFB45309);
  static const shade = Color(0xFF455A64);
  static const drain = Color(0xFF6D4C41);
  static const save = Color(0xFF2E7D32);
  static const retro = Color(0xFF6A1B9A);
  static const record = Color(0xFF00695C);
  static const quiet = Colors.white; // 고르지 않은 칩·보기(먹색 글자)
  static const picked = Color(0xFF2E7D32); // 고른 칩(흰 글자)
  static const rightFill = Color(0xFFE3F6E5);
  static const rightInk = Color(0xFF1B5E20);
  static const retryFill = Color(0xFFFFEDE3);
  static const retryInk = Color(0xFF8A3A16);
  static const disabledFill = Color(0xFFE0DCD4);
  static const disabledInk = ElemSciColors.inkSoft;

  /// (면, 글자) 짝 — 대비 테스트용.
  static List<(Color, Color)> get pairs => [
        for (final c in [water, sun, shade, drain, save, retro, record, picked]) (elemSciButtonFill(c), elemSciOnFill(elemSciButtonFill(c))),
        (quiet, ElemSciColors.ink),
        (rightFill, rightInk),
        (retryFill, retryInk),
        (disabledFill, disabledInk),
        (ElemSciColors.paper, ElemSciColors.ink),
        (ElemSciColors.paper, ElemSciColors.inkSoft),
        (Colors.white, ElemSciColors.inkSoft),
        (ElemSciColors.goodFill, rightInk),
        (ElemSciColors.softFill, retryInk),
      ];
}

/// 미션 공용 단추. [fill]이 null이면 흰 바탕 + 먹색 글자 + 테두리.
class PlantButton extends StatelessWidget {
  const PlantButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fill,
    this.ink,
    this.emoji,
    this.icon,
    this.selected = false,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? fill;

  /// 글자색을 직접 정할 때(채점 표시 등). 없으면 자동.
  final Color? ink;
  final String? emoji;
  final IconData? icon;
  final bool selected;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? ElemSciPlantPalette.picked
        : fill == null
            ? ElemSciPlantPalette.quiet
            : elemSciButtonFill(fill!);
    final fg = ink ?? (bg == ElemSciPlantPalette.quiet ? ElemSciColors.ink : elemSciOnFill(bg));
    final outlined = bg == ElemSciPlantPalette.quiet || ink != null;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: ElemSciPlantPalette.disabledFill,
        disabledForegroundColor: ElemSciPlantPalette.disabledInk,
        minimumSize: Size(dense ? 44 : 64, 48),
        padding: EdgeInsets.symmetric(horizontal: dense ? 12 : 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: outlined ? BorderSide(color: fg.withValues(alpha: 0.45), width: 1.5) : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 18)), const SizedBox(width: 6)],
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 6)],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: dense ? 15 : 16, fontWeight: FontWeight.w900, height: 1.2),
            ),
          ),
          if (selected) ...[const SizedBox(width: 4), const Icon(Icons.check_rounded, size: 18)],
        ],
      ),
    );
  }
}

/// 오른쪽 칸의 하얀 카드 틀(제목 + 내용).
class PlantPanel extends StatelessWidget {
  const PlantPanel({super.key, required this.title, required this.child, this.emoji, this.leading, this.trailing});

  final String title;
  final String? emoji;

  /// 제목 앞 그림(소품 WebP 슬롯). 있으면 [emoji] 대신 보여 줘요.
  final Widget? leading;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6DFD2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leading != null)
                ...[leading!, const SizedBox(width: 6)]
              else if (emoji != null)
                ...[Text(emoji!, style: const TextStyle(fontSize: 20)), const SizedBox(width: 6)],
              Expanded(
                child: Text(title, style: const TextStyle(color: ElemSciColors.ink, fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// 돌봄 단계 한 줄 머리(① 물 ✔).
class PlantStepHead extends StatelessWidget {
  const PlantStepHead({super.key, required this.number, required this.title, required this.done, this.note});

  final int number;
  final String title;
  final bool done;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? ElemSciPlantPalette.picked : const Color(0xFFF1ECE2),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                : Text('$number', style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                if (note != null) TextSpan(text: '  $note', style: const TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
              style: const TextStyle(color: ElemSciColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
