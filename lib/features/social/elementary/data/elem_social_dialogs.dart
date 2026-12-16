/// 단원 → 호롱이 대화형 개념 학습 원고.
///
/// 고르는 순서:
/// 1. 직접 쓴 원고(초3 1단원 시범 원고) → [kElemSocialHandcraftedDialogs]
/// 2. 원고 입력 표(초3 2단원~초6 6단원, 그림 3장씩) → [kElemSocialDialogSpecs] + 공용 변환기
///    [elemSocialDialogFromSpec] (첫인사 1 + 개념 10 + 개념 확인 2 + 마무리 1 = 14스텝)
/// 3. 그 밖의 단원 → 기존 개념 5단계를 자동 변환([elemSocialDialogFromLegacy], 하위 호환)
library;

import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_builder.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_g3u1.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_specs.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

/// 직접 쓴 원고 목록(단원 id → 원고).
const kElemSocialHandcraftedDialogs = <String, ElemSocDialogScript>{
  'g3-soc-1': g3SocUnit1Dialog,
};

ElemSocDialogScript elemSocialDialogFor(ElemSocialUnit unit) {
  final handcrafted = kElemSocialHandcraftedDialogs[unit.id];
  if (handcrafted != null) return handcrafted;
  final spec = kElemSocialDialogSpecs[unit.id];
  if (spec != null) return elemSocialDialogFromSpec(unit, spec);
  return elemSocialDialogFromLegacy(unit);
}

/// 단원 표지 그림(실제 WebP). 없으면 null.
String? elemSocialCoverAsset(String unitId) {
  final handcrafted = kElemSocialHandcraftedDialogs[unitId];
  if (handcrafted != null) return handcrafted.steps.first.visual.asset;
  final spec = kElemSocialDialogSpecs[unitId];
  return spec?.assetAt(0);
}

/// 단원이 쓰는 실제 WebP 전체(pubspec 등록·시험용).
List<String> elemSocialDialogAssets(String unitId) {
  final handcrafted = kElemSocialHandcraftedDialogs[unitId];
  if (handcrafted != null) {
    return {for (final s in handcrafted.steps) ?s.visual.asset}.toList();
  }
  return kElemSocialDialogSpecs[unitId]?.assets ?? const [];
}

String _caption(String title) => title.length <= 20 ? title : '${title.substring(0, 19)}…';

/// 기존 5단계 데이터를 호롱이 대화 스텝으로 바꾼다(하위 호환).
ElemSocDialogScript elemSocialDialogFromLegacy(ElemSocialUnit unit) {
  final steps = <ElemSocDialogStep>[];
  for (final s in unit.steps) {
    final picture = ElemSocDialogVisual(caption: _caption(s.title), slotId: s.art.slotId, scene: s.art.scene);
    steps.add(ElemSocDialogStep(
      id: '${s.id}-a',
      visual: picture,
      mood: ElemSocHorongMood.hello,
      tag: '생활 장면',
      lines: s.story,
      replies: [
        ElemSocDialogReply('나도 본 적 있어요!', '그렇죠? 그럼 같이 생각해 봐요. ${s.question}', mood: ElemSocHorongMood.think),
        ElemSocDialogReply('처음 들어 봐요', '괜찮아요, 같이 알아봐요! ${s.question}', mood: ElemSocHorongMood.think),
      ],
    ));
    steps.add(ElemSocDialogStep(
      id: '${s.id}-b',
      visual: s.data != null
          ? ElemSocDialogVisual(caption: _caption(s.data!.title), data: s.data, scene: s.art.scene)
          : picture,
      mood: ElemSocHorongMood.wow,
      tag: '핵심 개념',
      lines: [s.point],
      replies: [
        ElemSocDialogReply('예를 들어 줘요!', s.example),
        ElemSocDialogReply('알겠어요!', '좋아요! 예를 들면 이래요. ${s.example}', mood: ElemSocHorongMood.cheer),
      ],
    ));
  }
  steps.add(ElemSocDialogStep(
    id: '${unit.id}-finale',
    kind: ElemSocDialogKind.finale,
    visual: ElemSocDialogVisual(
      caption: _caption(unit.title),
      slotId: '${unit.id}-cover',
      scene: unit.steps.first.art.scene,
    ),
    mood: ElemSocHorongMood.cheer,
    lines: ['「${unit.title}」 개념을 다 알아봤어요. 정말 잘했어요!', '이제 무엇을 해 볼까요?'],
  ));
  return ElemSocDialogScript(unitId: unit.id, steps: steps);
}
