/// 호롱이(하얀 부엉이) 아바타 + 표정 배지 (UX v2 대화형 개념 학습).
///
/// 앱의 호롱이 초상(`assets/images/elem_social/common/horong_avatar.webp`)을 쓰고,
/// 파일이 없으면 🦉 원으로 대신한다. 표정은 오른쪽 아래 작은 배지로 바뀌고,
/// 표정이 바뀔 때 살짝 통통 튀는 연출을 한다. 고양이 귀·은설/흑설은 쓰지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';

const kElemSocHorongAvatar = 'assets/images/elem_social/common/horong_avatar.webp';

String elemSocHorongMoodEmoji(ElemSocHorongMood m) => switch (m) {
      ElemSocHorongMood.hello => '👋',
      ElemSocHorongMood.think => '🤔',
      ElemSocHorongMood.happy => '😊',
      ElemSocHorongMood.wow => '✨',
      ElemSocHorongMood.cheer => '🎉',
      ElemSocHorongMood.oops => '💡',
    };

class ElemSocHorongAvatar extends StatelessWidget {
  const ElemSocHorongAvatar({super.key, required this.mood, this.size = 64, this.bounceKey});

  final ElemSocHorongMood mood;
  final double size;

  /// 값이 바뀌면 한 번 통통 튄다(스텝·반응이 바뀔 때).
  final Object? bounceKey;

  @override
  Widget build(BuildContext context) {
    final badge = size * 0.42;
    return Semantics(
      label: '호롱이',
      image: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('elem-soc-horong-bounce-$bounceKey-${mood.name}'),
        tween: Tween(begin: 0.86, end: 1),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
        builder: (context, v, child) => Transform.scale(scale: v, child: child),
        child: SizedBox(
          key: ValueKey('elem-soc-horong-${mood.name}'),
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipOval(
                  child: Image.asset(
                    kElemSocHorongAvatar,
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
                    border: Border.all(color: const Color(0xFFE2DCCF), width: 1.2),
                  ),
                  child: Text(
                    elemSocHorongMoodEmoji(mood),
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: badge * 0.58, height: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
