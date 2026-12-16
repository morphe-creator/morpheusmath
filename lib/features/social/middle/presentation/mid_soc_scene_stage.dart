/// 장면 무대(공용 템플릿): 분위기·상황 장면 그림 위 상단에 호롱이 대사를 반투명 말풍선으로 얹는다.
///
/// - 자료·도표 그림이 아니라 분위기/상황 장면(가옥 짓기·선택형 체험 등)에 쓴다.
/// - 그림 상자는 [MidSocSceneImage] 하나만 쓰고, 대사 띠는 이 위젯 한 곳에서만 그린다.
///   (말풍선 색·크기·글씨를 바꾸려면 이 파일만 고치면 돼요.)
/// - 세로가 짧은 화면(예: 800×360 폰 가로)에서도 잘리지 않도록, 대사 띠는 그림 높이의 일정 비율 안에서
///   글씨·아바타 크기를 줄이고, 그래도 넘치면 통째로 축소(FittedBox.scaleDown)해 글자가 절대 잘리지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';

class MidSocSceneStage extends StatelessWidget {
  const MidSocSceneStage({
    super.key,
    required this.slotId,
    required this.fallback,
    this.caption,
    this.accent,
    this.aspect = 16 / 9,
    this.line,
    this.mood = MidSocHorongMood.calm,
    this.showBadge = true,
    this.lineKey,
    this.overlayKey,
    this.imageKey,
  });

  final String slotId;
  final Widget fallback;
  final String? caption;
  final int? accent;
  final double aspect;

  /// 호롱이 대사. null이면 그림만 보여요.
  final String? line;
  final MidSocHorongMood mood;
  final bool showBadge;
  final Key? lineKey;
  final Key? overlayKey;
  final Key? imageKey;

  /// 대사 띠가 차지할 수 있는 그림 높이 비율(나머지는 장면이 보이도록).
  static const double maxOverlayFraction = 0.58;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      key: const ValueKey('mid-soc-scene-overlay-box'),
      aspectRatio: aspect,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          final compact = h < 240;
          return Stack(
            children: [
              Positioned.fill(
                child: MidSocSceneImage(
                  key: imageKey,
                  slotId: slotId,
                  fallback: fallback,
                  caption: caption,
                  accent: accent,
                  aspect: aspect,
                ),
              ),
              if (line != null && w > 40)
                Positioned(
                  left: 8,
                  right: 8,
                  top: 8,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: h * maxOverlayFraction),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: w - 16,
                        child: _Banner(
                          key: overlayKey,
                          text: line!,
                          mood: mood,
                          showBadge: showBadge,
                          lineKey: lineKey,
                          compact: compact,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    super.key,
    required this.text,
    required this.mood,
    required this.showBadge,
    required this.compact,
    this.lineKey,
  });

  final String text;
  final MidSocHorongMood mood;
  final bool showBadge;
  final bool compact;
  final Key? lineKey;

  @override
  Widget build(BuildContext context) {
    final avatar = compact ? 38.0 : 50.0;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 7, 12, showBadge ? 11 : 7),
      decoration: BoxDecoration(
        color: const Color(0xE6FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MidSocHorongFace.badgeColor(mood).withValues(alpha: 0.8), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MidSocHorongFace(mood: mood, size: avatar, showBadge: showBadge),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Text(
              text,
              key: lineKey,
              style: TextStyle(
                fontSize: compact ? 14.5 : 16.5,
                height: 1.35,
                fontWeight: FontWeight.w800,
                color: StudyColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
