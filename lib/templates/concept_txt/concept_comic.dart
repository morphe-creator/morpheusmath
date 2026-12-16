/// 공용 대화 화면에서 2×2 만화 한 장을 순차 표시하는 등록명.
const kConceptComicFigure = 'concept_comic';

String conceptComicFigureId(
  String asset,
  int visibleCount, {
  bool focus = false,
}) => 'ext:$kConceptComicFigure:$asset,$visibleCount${focus ? ',focus' : ''}';
