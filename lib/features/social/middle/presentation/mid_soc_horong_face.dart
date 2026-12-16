/// 호롱이(공식 마스코트 그림)와 말풍선, 장면 그림 상자.
///
/// - 호롱이는 앱 공통 아바타 WebP(하얀 부엉이·둥근 안경·남색 조끼·나비넥타이)를 그대로 쓴다.
///   표정 변화는 작은 기분 배지로 알려 주고, 장면 그림(WebP) 안의 호롱이가 실제 표정을 보여 준다.
/// - 고양이 귀·은설/흑설·말풍선 그림(이미지 안 글자)은 쓰지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_webp_slot.dart';

const kMidSocHorongAvatar = 'assets/images/mid_social/common/horong_avatar.webp';

class MidSocHorongFace extends StatelessWidget {
  const MidSocHorongFace({super.key, required this.mood, this.size = 120, this.showBadge = true});

  final MidSocHorongMood mood;
  final double size;
  final bool showBadge;

  static String moodLabel(MidSocHorongMood m) => switch (m) {
        MidSocHorongMood.calm => '두근두근 기다리는 호롱이',
        MidSocHorongMood.happy => '활짝 웃는 호롱이',
        MidSocHorongMood.hot => '더워서 땀 흘리는 호롱이',
        MidSocHorongMood.cold => '추워서 떨며 우는 호롱이',
        MidSocHorongMood.soggy => '눅눅해서 우는 호롱이',
        MidSocHorongMood.sad => '속상해서 우는 호롱이',
      };

  static String badge(MidSocHorongMood m) => switch (m) {
        MidSocHorongMood.calm => '기다려요',
        MidSocHorongMood.happy => '쾌적해요',
        MidSocHorongMood.hot => '더워요',
        MidSocHorongMood.cold => '추워요',
        MidSocHorongMood.soggy => '눅눅해요',
        MidSocHorongMood.sad => '불편해요',
      };

  static Color badgeColor(MidSocHorongMood m) => switch (m) {
        MidSocHorongMood.calm => const Color(0xFF5C6B7A),
        MidSocHorongMood.happy => const Color(0xFF1B7A3E),
        MidSocHorongMood.hot => const Color(0xFFC0461E),
        MidSocHorongMood.cold => const Color(0xFF2266A8),
        MidSocHorongMood.soggy => const Color(0xFF4F6B5A),
        MidSocHorongMood.sad => const Color(0xFF8A4B6A),
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: moodLabel(mood),
      image: true,
      child: SizedBox(
        key: ValueKey('mid-soc-horong-${mood.name}'),
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: MidSocHorongAvatar(size: size)),
            if (showBadge)
              Positioned(
                right: -6,
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor(mood),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(badge(mood),
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(fontSize: size < 70 ? 10 : 12, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 동그란 호롱이 아바타(공식 그림). 파일이 없으면 하얀 원으로 대신해요.
class MidSocHorongAvatar extends StatelessWidget {
  const MidSocHorongAvatar({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE6DFD2), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        kMidSocHorongAvatar,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// 호롱이 + 말풍선 한 줄(대화형 화면 공용).
class MidSocHorongSays extends StatelessWidget {
  const MidSocHorongSays({
    super.key,
    required this.text,
    this.mood = MidSocHorongMood.calm,
    this.avatar = 56,
    this.textKey,
    this.size = 17,
    this.showBadge = false,
  });

  final String text;
  final MidSocHorongMood mood;
  final double avatar;
  final Key? textKey;
  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MidSocHorongFace(mood: mood, size: avatar, showBadge: showBadge),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: const Color(0xFFE3DED3)),
            ),
            child: Text(text,
                key: textKey,
                style: TextStyle(fontSize: size, height: 1.45, fontWeight: FontWeight.w700, color: StudyColors.ink)),
          ),
        ),
      ],
    );
  }
}

/// 16:9 장면 그림 상자(생성 WebP, 글자 없음). 없으면 [fallback].
class MidSocSceneImage extends StatelessWidget {
  const MidSocSceneImage({
    super.key,
    required this.slotId,
    required this.fallback,
    this.caption,
    this.accent,
    this.aspect = 16 / 9,
  });

  final String slotId;
  final Widget fallback;
  final String? caption;
  final int? accent;
  final double aspect;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspect,
      child: Stack(
        children: [
          Positioned.fill(
            child: MidSocialWebpOr(slotId: slotId, fit: BoxFit.cover, radius: 18, fallback: fallback),
          ),
          if (caption != null)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: accent == null ? StudyColors.ink : Color(accent!))),
              ),
            ),
        ],
      ),
    );
  }
}
