/// 초등 과학 문항을 짧게 적는 도우미.
///
/// 객관식은 원본에서 첫 보기를 정답으로 적고, 세션을 만들 때 섞는다.
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

const kSciOxChoices = ['O', 'X'];

ElemScienceProblem sciOx(
  String id,
  String prompt,
  bool truth,
  String explain, {
  ElemSciArt? art,
  String? mark,
}) => ElemScienceProblem(
  id: id,
  kind: ElemSciKind.ox,
  prompt: prompt,
  choices: kSciOxChoices,
  answer: truth ? 0 : 1,
  explain: explain,
  art: art,
  mark: mark,
);

/// [choices]의 첫 보기가 정답이다.
ElemScienceProblem sciPick(
  String id,
  String prompt,
  List<String> choices,
  String explain, {
  ElemSciArt? art,
  String? mark,
}) => ElemScienceProblem(
  id: id,
  kind: ElemSciKind.choice,
  prompt: prompt,
  choices: choices,
  answer: 0,
  explain: explain,
  art: art,
  mark: mark,
);

/// 분류하기: [item]은 `'🐶 강아지'`처럼 이모지와 이름.
ElemScienceProblem sciSort(
  String id,
  String item,
  List<String> bins,
  int answer,
  String explain,
) {
  final name = item.contains(' ') ? item.substring(item.indexOf(' ') + 1) : item;
  return ElemScienceProblem(
    id: id,
    kind: ElemSciKind.sort,
    prompt: '$name, 어느 바구니에 넣을까요?',
    choices: bins,
    answer: answer,
    explain: explain,
    item: item,
  );
}

ElemSciArt art(ElemSciBg bg, [List<ElemSciSticker> stickers = const []]) =>
    ElemSciArt(bg, stickers: stickers);

ElemSciSticker st(String emoji, double x, double y, [double size = 0.16]) =>
    ElemSciSticker(emoji, x, y, size);
