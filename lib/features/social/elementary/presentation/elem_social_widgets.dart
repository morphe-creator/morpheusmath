/// 초등 사회 화면 공용 조각: 색·단추·자료 카드·그림 칸·채점 상자.
///
/// 모든 글자색과 바탕은 WCAG AA 4.5:1 이상이다(테스트에서 확인).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_calm_art.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_webp_slot.dart';

abstract final class ElemSocColors {
  static const card = Colors.white;
  static const goodBg = Color(0xFFE6F4EA);
  static const goodInk = Color(0xFF1B5E2E);
  static const badBg = Color(0xFFFDECEA);
  static const badInk = Color(0xFF9A2318);
  static const hintBg = Color(0xFFFFF4D6);
  static const hintInk = Color(0xFF634700);
  static const chipBg = Color(0xFFF1EEE8);

  static Color fill(int accent) => studyButtonFill(Color(accent));
  static Color onFill(int accent) => studyOnFill(fill(accent));

  /// 흰 카드 위 강조 글자색(4.5:1 이상이 될 때까지 어둡게).
  static Color inkOn(int accent, [Color bg = Colors.white]) {
    var c = Color(accent);
    for (var i = 0; i < 16 && studyContrast(c, bg) < 4.5; i++) {
      c = Color.lerp(c, Colors.black, 0.1)!;
    }
    return c;
  }

  /// 강조색을 옅게 깐 바탕(글자는 [StudyColors.ink]).
  static Color tint(int accent) => Color.lerp(Color(accent), Colors.white, 0.86)!;
}

/// 흰 카드.
class ElemSocPanel extends StatelessWidget {
  const ElemSocPanel({super.key, required this.child, this.color = ElemSocColors.card, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: StudyColors.line),
      ),
      child: child,
    );
  }
}

/// 작은 머리표(「생활 이야기」, 「핵심 질문」 등).
class ElemSocTag extends StatelessWidget {
  const ElemSocTag({super.key, required this.text, required this.accent, this.icon});

  final String text;
  final int accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fill = ElemSocColors.fill(accent);
    final on = ElemSocColors.onFill(accent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16, color: on), const SizedBox(width: 4)],
          Flexible(child: Text(text, style: TextStyle(color: on, fontSize: 14, fontWeight: FontWeight.w900))),
        ],
      ),
    );
  }
}

/// 큰 단추. 글이 길면 줄을 바꾼다.
class ElemSocButton extends StatelessWidget {
  const ElemSocButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.accent,
    this.filled = true,
    this.leading,
    this.background,
    this.foreground,
    this.minHeight = 48,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onTap;
  final int accent;
  final bool filled;
  final String? leading;
  final Color? background;
  final Color? foreground;
  final double minHeight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = !enabled
        ? StudyColors.disabledFill
        : background ?? (filled ? ElemSocColors.fill(accent) : Colors.white);
    final fg = !enabled
        ? StudyColors.ink
        : foreground ?? (filled ? ElemSocColors.onFill(accent) : StudyColors.ink);
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: filled && enabled ? bg : StudyColors.line, width: 1.5),
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  Text(leading!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: fg)),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg, height: 1.3)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum ElemSocFeedbackTone { good, bad, hint }

/// 채점·도움말 상자.
class ElemSocFeedback extends StatelessWidget {
  const ElemSocFeedback({super.key, required this.tone, required this.text, this.title});

  final ElemSocFeedbackTone tone;
  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final (bg, ink, icon) = switch (tone) {
      ElemSocFeedbackTone.good => (ElemSocColors.goodBg, ElemSocColors.goodInk, Icons.check_circle_rounded),
      ElemSocFeedbackTone.bad => (ElemSocColors.badBg, ElemSocColors.badInk, Icons.refresh_rounded),
      ElemSocFeedbackTone.hint => (ElemSocColors.hintBg, ElemSocColors.hintInk, Icons.lightbulb_rounded),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ink, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w900)),
                Text(text, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// WebP 또는 폴백 그림 칸. 칸 너비에 맞춰 높이를 정한다(최대 [maxHeight]).
class ElemSocPicture extends StatelessWidget {
  const ElemSocPicture({super.key, required this.art, this.maxHeight = 230, this.showStickers = true});

  final ElemSocArt art;
  final double maxHeight;
  final bool showStickers;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 320.0;
        final h = math.min(maxHeight, math.max(110.0, w * 0.6));
        return SizedBox(
          height: h,
          width: double.infinity,
          child: ElemSocialWebpOr(
            slotId: art.slotId,
            // UX v2: 물건·스티커를 흩뿌린 임시 장면 대신 차분한 안내 카드(아이콘 하나)로 대신해요.
            fallback: ElemSocCalmArt(scene: art.scene),
          ),
        );
      },
    );
  }
}

/// 자료 카드: 표 또는 연표.
class ElemSocDataCard extends StatelessWidget {
  const ElemSocDataCard({super.key, required this.data, required this.accent});

  final ElemSocData data;
  final int accent;

  @override
  Widget build(BuildContext context) {
    const cellStyle = TextStyle(fontSize: 15, color: StudyColors.ink, height: 1.3, fontWeight: FontWeight.w600);
    final headStyle = TextStyle(fontSize: 15, color: ElemSocColors.onFill(accent), fontWeight: FontWeight.w900);
    Widget body;
    if (data.kind == ElemSocDataKind.timeline) {
      body = Column(
        children: [
          for (var i = 0; i < data.rows.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: ElemSocColors.fill(accent), shape: BoxShape.circle),
                    child: Text('${i + 1}', style: headStyle.copyWith(fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${data.rows[i][0]}  ', style: cellStyle.copyWith(fontWeight: FontWeight.w900)),
                        TextSpan(text: data.rows[i].length > 1 ? data.rows[i][1] : '', style: cellStyle),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    } else {
      body = Table(
        border: TableBorder.all(color: StudyColors.line, borderRadius: BorderRadius.circular(8)),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          if (data.header.isNotEmpty)
            TableRow(
              decoration: BoxDecoration(color: ElemSocColors.fill(accent)),
              children: [
                for (final h in data.header)
                  Padding(padding: const EdgeInsets.all(6), child: Text(h, style: headStyle)),
              ],
            ),
          for (final r in data.rows)
            TableRow(
              children: [for (final c in r) Padding(padding: const EdgeInsets.all(6), child: Text(c, style: cellStyle))],
            ),
        ],
      );
    }
    return ElemSocPanel(
      key: const ValueKey('elem-soc-data-card'),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElemSocTag(
            text: data.kind == ElemSocDataKind.timeline ? '연표 · ${data.title}' : '자료 · ${data.title}',
            accent: accent,
            icon: data.kind == ElemSocDataKind.timeline ? Icons.timeline_rounded : Icons.table_chart_rounded,
          ),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}

/// 별 1~3.
class ElemSocStars extends StatelessWidget {
  const ElemSocStars({super.key, required this.stars, this.size = 30});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '별 $stars개',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                size: size, color: i < stars ? const Color(0xFFB7791F) : StudyColors.inkSoft),
        ],
      ),
    );
  }
}

/// 본문 글(해요체 설명).
class ElemSocBody extends StatelessWidget {
  const ElemSocBody(this.text, {super.key, this.bold = false, this.size = 18, this.color = StudyColors.ink});

  final String text;
  final bool bold;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(fontSize: size, height: 1.45, color: color, fontWeight: bold ? FontWeight.w900 : FontWeight.w600),
      );
}

/// 결과 화면 칸(인터랙션·연습 공통).
class ElemSocResultPanel extends StatelessWidget {
  const ElemSocResultPanel({
    super.key,
    required this.title,
    required this.message,
    required this.stars,
    required this.accent,
    required this.onRetry,
    required this.onDone,
    this.badge,
  });

  final String title;
  final String message;
  final int stars;
  final int accent;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return ElemSocPanel(
      key: const ValueKey('elem-soc-result'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (badge != null)
                Container(
                  key: const ValueKey('elem-soc-result-badge'),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: ElemSocColors.fill(accent), borderRadius: BorderRadius.circular(12)),
                  child: Text(badge!, style: TextStyle(color: ElemSocColors.onFill(accent), fontSize: 22, fontWeight: FontWeight.w900)),
                ),
              ElemSocStars(stars: stars),
            ],
          ),
          const SizedBox(height: 8),
          ElemSocBody(title, bold: true, size: 19),
          const SizedBox(height: 4),
          ElemSocBody(message, size: 16),
          const SizedBox(height: 12),
          ElemSocButton(key: const ValueKey('elem-soc-retry'), label: '다시 해 볼래요', onTap: onRetry, accent: accent, filled: false, leading: '↻'),
          const SizedBox(height: 8),
          ElemSocButton(key: const ValueKey('elem-soc-done'), label: '단원 지도로 돌아가기', onTap: onDone, accent: accent, leading: '✓'),
        ],
      ),
    );
  }
}
