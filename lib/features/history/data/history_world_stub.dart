import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

/// 중등 세계사(HST3) 뼈대 단원.
///
/// 본문·문항은 아직 없다. 개념 정리와 문제 목록이 비어 있어 학습 지도에서는
/// "준비 중"으로 보이고 들어갈 수 없다. 내용을 넣을 때는 대단원 파일
/// (history_world_area*_units.dart)에서 이 단원의 호출을 완성된
/// [SocialIntegratedUnit]으로 바꾸면 된다. id·number·title은 바꾸지 않는다.
///
/// [why]는 설명 본문에 녹일 '왜?' 질문, [hint]는 풀이 방향이다.
/// 둘 다 [SocialIntegratedUnit.overview]에 보관한다(화면에는 나오지 않는다).
SocialIntegratedUnit historyWorldStub({
  required String id,
  required int number,
  required String areaTitle,
  required String title,
  required String scope,
  required String why,
  String hint = '',
}) {
  return SocialIntegratedUnit(
    id: id,
    number: number,
    areaTitle: areaTitle,
    title: title,
    subtitle: scope,
    overview: hint.isEmpty ? '왜? $why' : '왜? $why\n(풀이 방향: $hint)',
    sections: const [],
    glossary: const [],
    conceptQuestions: const [],
    practiceQuestions: const [],
    examQuestions: const [],
    thinkingSteps: const [],
    oneLineSummary: '',
    examTrap: '',
  );
}

/// 뼈대(내용·문제가 모두 비어 있는) 단원인지.
bool isHistoryWorldPlaceholder(SocialIntegratedUnit unit) =>
    !unit.hasNotes && !unit.hasQuestions;