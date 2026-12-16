/// 원고 입력([ElemSocDialogSpec]) + 단원 데이터([ElemSocialUnit]) → 호롱이 대화 원고.
///
/// 모든 단원이 같은 순서를 따른다(공용 템플릿):
/// 1. 첫인사 「안녕하세요, 저는 호롱이에요!」 + 단원 소개
/// 2. 개념 5단계마다 「생활 장면」 → 「핵심 개념」 2스텝 (그림은 [ElemSocDialogSpec.stepImage])
/// 3. 2단계·4단계 뒤에 O/X 개념 확인 1개씩 (맞을 때까지 다시 고르기)
/// 4. 마무리(핵심 낱말 되짚기 → 연습 문제 · 단원 끝 활동)
library;

import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_spec.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

String _short(String s) => s.length <= 20 ? s : '${s.substring(0, 19)}…';

/// 개념 확인 단추를 누른 뒤 틀렸을 때의 공용 도움말.
const kElemSocCheckRetry = '음, 다시 생각해 봐요. 앞에서 함께 본 이야기를 떠올려 보세요.';

ElemSocDialogStep _check(String id, ElemSocialProblem p, ElemSocDialogVisual visual) {
  final isTrue = p.oxTrue ?? true;
  return ElemSocDialogStep(
    id: id,
    kind: ElemSocDialogKind.check,
    visual: visual,
    mood: ElemSocHorongMood.think,
    lines: ['퀴즈! 이 말은 맞을까요, 틀릴까요?', p.prompt],
    replies: [
      ElemSocDialogReply('⭕ 맞아요', isTrue ? '딩동댕! ${p.explain}' : kElemSocCheckRetry,
          mood: isTrue ? ElemSocHorongMood.cheer : ElemSocHorongMood.oops, correct: isTrue),
      ElemSocDialogReply('❌ 틀려요', isTrue ? kElemSocCheckRetry : '딩동댕! ${p.explain}',
          mood: isTrue ? ElemSocHorongMood.oops : ElemSocHorongMood.cheer, correct: !isTrue),
    ],
  );
}

/// O/X 문항에서 개념 확인용 2개(참 1 · 거짓 1)를 고른다.
List<ElemSocialProblem> elemSocCheckProblems(ElemSocialUnit unit) {
  final ox = unit.ox.where((p) => p.isOx).toList();
  final t = ox.where((p) => p.oxTrue == true);
  final f = ox.where((p) => p.oxTrue == false);
  return [if (t.isNotEmpty) t.first, if (f.isNotEmpty) f.first];
}

ElemSocDialogScript elemSocialDialogFromSpec(ElemSocialUnit unit, ElemSocDialogSpec spec) {
  ElemSocDialogVisual pic(int i, ElemSocScene scene) =>
      ElemSocDialogVisual(caption: spec.images[i].caption, asset: spec.assetAt(i), scene: scene);

  final firstScene = unit.steps.first.art.scene;
  final checks = elemSocCheckProblems(unit);
  final steps = <ElemSocDialogStep>[
    ElemSocDialogStep(
      id: '${unit.id}-hello',
      visual: pic(0, firstScene),
      mood: ElemSocHorongMood.hello,
      lines: ['안녕하세요, 저는 호롱이에요!', spec.hello],
      replies: const [
        ElemSocDialogReply('좋아요, 시작해요!', '좋아요! 그림을 잘 보면서 이야기를 들어 봐요.', mood: ElemSocHorongMood.cheer),
        ElemSocDialogReply('조금 어려울 것 같아요', '걱정 마요. 호롱이가 하나씩 천천히 알려 줄게요.', mood: ElemSocHorongMood.happy),
      ],
    ),
  ];

  for (var k = 0; k < unit.steps.length; k++) {
    final s = unit.steps[k];
    final img = spec.stepImage[k.clamp(0, spec.stepImage.length - 1)];
    final picture = pic(img, s.art.scene);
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
          ? ElemSocDialogVisual(caption: _short(s.data!.title), data: s.data, scene: s.art.scene)
          : picture,
      mood: ElemSocHorongMood.wow,
      tag: '핵심 개념',
      lines: [s.point],
      replies: [
        ElemSocDialogReply('예를 들어 줘요!', s.example),
        ElemSocDialogReply('알겠어요!', '좋아요! 예를 들면 이래요. ${s.example}', mood: ElemSocHorongMood.cheer),
      ],
    ));
    final c = k == 1 ? 0 : (k == 3 ? 1 : -1);
    if (c >= 0 && c < checks.length) {
      steps.add(_check('${unit.id}-check${c + 1}', checks[c], pic(img, s.art.scene)));
    }
  }

  steps.add(ElemSocDialogStep(
    id: '${unit.id}-finale',
    kind: ElemSocDialogKind.finale,
    visual: pic(spec.stepImage.last, unit.steps.last.art.scene),
    mood: ElemSocHorongMood.cheer,
    lines: ['개념 공부 끝! 정말 잘했어요.', '핵심: ${spec.recap}'],
  ));
  return ElemSocDialogScript(unitId: unit.id, steps: steps, handcrafted: true);
}
