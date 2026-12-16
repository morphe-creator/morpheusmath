/// 고등 통합과학 공용 위젯: 색, 호롱이 아바타, 그림, 단추, 위 막대, 읽어 주기.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';

const kHighIntSciHorongAvatar = 'assets/images/high_integrated_science/common/horong_avatar.webp';

abstract final class HighIntSciColors {
  /// 단추 채움색(흰 글씨 대비 4.5:1 이상으로 어둡게).
  static Color fill(int accent) => studyButtonFill(Color(accent));

  static Color tint(int accent) => Color.lerp(Color(accent), Colors.white, 0.86)!;
  static Color soft(int accent) => Color.lerp(Color(accent), Colors.white, 0.6)!;
  static const good = Color(0xFF2E7D4F);
  static const goodTint = Color(0xFFE5F4EA);
  static const bad = Color(0xFFB3412E);
  static const badTint = Color(0xFFFBE9E5);
  static const gold = Color(0xFFE0A100);
}

String highIntSciMoodEmoji(HighIntSciMood m) => switch (m) {
      HighIntSciMood.hello => '👋',
      HighIntSciMood.think => '🤔',
      HighIntSciMood.happy => '😊',
      HighIntSciMood.wow => '✨',
      HighIntSciMood.cheer => '🎉',
      HighIntSciMood.oops => '💡',
    };

/// 읽어 주기(설정의 「읽어 주기」가 켜져 있을 때만 자동).
class HighIntSciSpeaker {
  const HighIntSciSpeaker(this.ref);

  final WidgetRef ref;

  bool get autoOn {
    try {
      return ref.read(elemReadAloudEnabledProvider);
    } catch (_) {
      return false;
    }
  }

  void speak(String text) {
    try {
      unawaited(ref.read(wordTtsServiceProvider).speakKorean(text));
    } catch (_) {}
  }

  void auto(String text) {
    if (autoOn) speak(text);
  }
}

class HighIntSciHorongAvatar extends StatelessWidget {
  const HighIntSciHorongAvatar({super.key, required this.mood, this.size = 60, this.bounceKey});

  final HighIntSciMood mood;
  final double size;
  final Object? bounceKey;

  @override
  Widget build(BuildContext context) {
    final badge = size * 0.42;
    return Semantics(
      label: '호롱이',
      image: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('high-is-horong-bounce-$bounceKey-${mood.name}'),
        tween: Tween(begin: 0.86, end: 1),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
        builder: (context, v, child) => Transform.scale(scale: v, child: child),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipOval(
                  child: Image.asset(
                    kHighIntSciHorongAvatar,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFFF7F1E3),
                      alignment: Alignment.center,
                      child: Text('🦉', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: size * 0.55, height: 1)),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -badge * 0.18,
                bottom: -badge * 0.12,
                child: Container(
                  width: badge,
                  height: badge,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: StudyColors.line, width: 1.2),
                  ),
                  child: Text(highIntSciMoodEmoji(mood), textScaler: TextScaler.noScaling, style: TextStyle(fontSize: badge * 0.58, height: 1)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 실제 WebP 그림(글자 없음). 파일이 없으면 차분한 색 면.
class HighIntSciArt extends StatelessWidget {
  const HighIntSciArt({super.key, required this.path, required this.accent, this.fit = BoxFit.cover, this.radius = 18});

  final String path;
  final int accent;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => Container(
          color: HighIntSciColors.tint(accent),
          alignment: Alignment.center,
          child: Icon(Icons.science_rounded, size: 48, color: HighIntSciColors.soft(accent)),
        ),
      ),
    );
  }
}

/// 둥근 단추(최소 높이 46).
class HighIntSciButton extends StatelessWidget {
  const HighIntSciButton({
    super.key,
    required this.label,
    required this.accent,
    this.onTap,
    this.filled = true,
    this.icon,
    this.minHeight = 46,
    this.fontSize = 16,
    this.shrink = false,
  });

  final String label;
  final int accent;
  final VoidCallback? onTap;
  final bool filled;
  final IconData? icon;
  final double minHeight;
  final double fontSize;

  /// true면 글자 폭만큼만(Wrap 안 카드용).
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = !enabled ? StudyColors.disabledFill : (filled ? HighIntSciColors.fill(accent) : Colors.white);
    final fg = !enabled ? StudyColors.disabledInk : (filled ? studyOnFill(bg) : StudyColors.ink);
    final style = TextStyle(color: fg, fontSize: fontSize, fontWeight: FontWeight.w800, height: 1.25);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: filled && enabled ? bg : HighIntSciColors.soft(accent), width: 1.5),
            ),
            child: Row(
              mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: fg, size: fontSize + 4), const SizedBox(width: 6)],
                Flexible(child: Text(label, textAlign: TextAlign.center, style: style)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HighIntSciBackButton extends StatelessWidget {
  const HighIntSciBackButton({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: StudyColors.line, width: 1.5)),
      child: InkWell(
        key: const ValueKey('high-is-back'),
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(Icons.chevron_left_rounded, size: 26, color: onTap == null ? StudyColors.disabledInk : StudyColors.ink),
        ),
      ),
    );
  }
}

/// 얇은 위 막대(50px): 뒤로 · 제목 · (진행) · 다시 듣기 · ⚙️.
class HighIntSciTopBar extends StatelessWidget {
  const HighIntSciTopBar({
    super.key,
    required this.title,
    required this.accent,
    this.onBack,
    this.progress,
    this.dots,
    this.onReplay,
    this.badge,
  });

  final String title;
  final int accent;
  final VoidCallback? onBack;

  /// 예: `3 / 8`.
  final String? progress;

  /// (현재, 전체) — 넓은 화면에서만 점으로 보인다.
  final (int, int)? dots;
  final VoidCallback? onReplay;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: StudyColors.line)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final showDots = dots != null && c.maxWidth >= 700 && dots!.$2 <= 14;
          return Row(
            children: [
              HighIntSciBackButton(onTap: onBack ?? () => Navigator.of(context).maybePop()),
              const SizedBox(width: 8),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: HighIntSciColors.fill(accent), borderRadius: BorderRadius.circular(10)),
                  child: Text(badge!,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(color: studyOnFill(HighIntSciColors.fill(accent)), fontSize: 13, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(color: StudyColors.ink, fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ),
              if (showDots) ...[
                for (var i = 0; i < dots!.$2; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: i == dots!.$1 ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i <= dots!.$1 ? HighIntSciColors.fill(accent) : StudyColors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                const SizedBox(width: 8),
              ],
              if (progress != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: HighIntSciColors.tint(accent), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    progress!,
                    key: const ValueKey('high-is-progress'),
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(color: StudyColors.ink, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              if (onReplay != null)
                IconButton(
                  key: const ValueKey('study-replay'),
                  tooltip: '다시 듣기',
                  iconSize: 24,
                  color: StudyColors.ink,
                  onPressed: onReplay,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              const StudySettingsButton(),
            ],
          );
        },
      ),
    );
  }
}

/// 작은 칩.
class HighIntSciChip extends StatelessWidget {
  const HighIntSciChip({super.key, required this.text, required this.accent, this.icon});

  final String text;
  final int accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: HighIntSciColors.tint(accent),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HighIntSciColors.soft(accent)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16, color: StudyColors.ink), const SizedBox(width: 4)],
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: StudyColors.ink, fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

/// 별 1~3개.
class HighIntSciStars extends StatelessWidget {
  const HighIntSciStars({super.key, required this.stars, this.size = 22});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size, color: i < stars ? HighIntSciColors.gold : StudyColors.line),
      ],
    );
  }
}

/// 결과 판(연습·게임 공통).
class HighIntSciResultPanel extends StatelessWidget {
  const HighIntSciResultPanel({
    super.key,
    required this.accent,
    required this.headline,
    required this.detail,
    required this.mood,
    this.stars,
    this.reward,
    required this.actions,
  });

  final int accent;
  final String headline;
  final String detail;
  final HighIntSciMood mood;
  final int? stars;
  final String? reward;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            key: const ValueKey('high-is-result'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: HighIntSciColors.soft(accent), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    HighIntSciHorongAvatar(mood: mood, size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(headline, style: const TextStyle(color: StudyColors.ink, fontSize: 21, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(detail, style: const TextStyle(color: StudyColors.inkSoft, fontSize: 15, fontWeight: FontWeight.w700, height: 1.35)),
                        ],
                      ),
                    ),
                    if (stars != null) HighIntSciStars(stars: stars!, size: 26),
                  ],
                ),
                if (reward != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    key: const ValueKey('high-is-reward'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFFFF4D6), borderRadius: BorderRadius.circular(14)),
                    child: Text('🔮 $reward', style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w900)),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: actions),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
