/// 초등 사회 「호롱이 대화형」 개념 학습 모델 (UX v2).
///
/// 한 단원의 개념 학습을 짧은 스텝([ElemSocDialogStep]) 여러 개로 나눈다.
/// 스텝마다
/// - 왼쪽: 시각 자료 1장([ElemSocDialogVisual]) + 한 줄 캡션(설명 본문은 넣지 않는다)
/// - 오른쪽: 호롱이 말풍선(2~3문장) + 학생 반응 단추 1~2개 → 호롱이의 맞춤 반응
/// 으로 이어진다. 스텝이 짧아 가로 화면에서 세로 스크롤 없이 한 번에 보인다.
library;

import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

/// 호롱이 표정(아바타 옆 작은 표정 배지로 보여 준다).
enum ElemSocHorongMood { hello, think, happy, wow, cheer, oops }

/// 스텝 종류.
enum ElemSocDialogKind {
  /// 말 걸기 · 공감 · 예측: 어떤 단추를 눌러도 그 답에 맞춘 반응을 보여 준다.
  talk,

  /// 개념 확인: 정답([ElemSocDialogReply.correct])을 고를 때까지 도움말을 주며 다시 고른다.
  check,

  /// 단원 마무리: 연습 문제·단원 끝 인터랙션으로 이어지는 단추를 보여 준다.
  finale,
}

/// 학생이 누르는 짧은 반응 단추와, 그것을 눌렀을 때의 호롱이 반응.
class ElemSocDialogReply {
  const ElemSocDialogReply(this.label, this.reaction, {this.mood = ElemSocHorongMood.happy, this.correct});

  /// 단추 글(짧게, 15자 안팎).
  final String label;

  /// 호롱이 맞춤 반응(1~2문장, 해요체).
  final String reaction;
  final ElemSocHorongMood mood;

  /// [ElemSocDialogKind.check]에서만 쓴다: true = 정답, false = 다시 고르기.
  final bool? correct;
}

/// 왼쪽 시각 자료. [asset] → [slotId] WebP → [data] 자료 카드 → 차분한 안내 카드 순서로 고른다.
class ElemSocDialogVisual {
  const ElemSocDialogVisual({
    required this.caption,
    this.asset,
    this.slotId,
    this.data,
    this.scene = ElemSocScene.town,
  });

  /// 그림 아래 한 줄 캡션(최대 20자).
  final String caption;

  /// 단원 전용 WebP 경로(예: `assets/images/elem_social/g3/unit01/...webp`).
  final String? asset;

  /// 기존 WebP 슬롯 id(`kElemSocialWebpSlots`). 준비되지 않았으면 건너뛴다.
  final String? slotId;

  /// 표·연표 자료(그림 대신 보여 준다).
  final ElemSocData? data;

  /// WebP가 없을 때 차분한 안내 카드의 아이콘을 고르는 장면 값.
  final ElemSocScene scene;

  /// 같은 그림이면 같은 값 → 왼쪽 그림이 다시 깜빡이지 않는다.
  String get identity => asset ?? slotId ?? (data != null ? 'data:${data!.title}' : 'scene:${scene.name}');
}

/// 대화 스텝 하나.
class ElemSocDialogStep {
  const ElemSocDialogStep({
    required this.id,
    required this.visual,
    required this.lines,
    this.kind = ElemSocDialogKind.talk,
    this.replies = const [],
    this.mood = ElemSocHorongMood.hello,
    this.tag,
  });

  final String id;
  final ElemSocDialogKind kind;
  final ElemSocDialogVisual visual;

  /// 호롱이 말(2~3문장). 한 줄 = 한 문단.
  final List<String> lines;
  final List<ElemSocDialogReply> replies;
  final ElemSocHorongMood mood;

  /// 말풍선 위 작은 머리표(예: 「개념 확인」). 없으면 종류에 따라 정한다.
  final String? tag;

  String get spokenText => lines.join(' ');
}

/// 한 단원의 대화형 개념 학습.
class ElemSocDialogScript {
  const ElemSocDialogScript({required this.unitId, required this.steps, this.handcrafted = false});

  final String unitId;
  final List<ElemSocDialogStep> steps;

  /// true = 호롱이 대화 원고를 직접 쓴 단원, false = 기존 5단계 데이터를 자동 변환한 단원.
  final bool handcrafted;
}
