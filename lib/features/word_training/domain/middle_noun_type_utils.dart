/// 중등 명사 종류 테마 ID와 예문 라벨 매핑.
const middleNounCommonThemeId = 'middle_noun_common';
const middleNounAbstractThemeId = 'middle_noun_abstract';
const middleNounMaterialThemeId = 'middle_noun_material';
const middleNounCompoundThemeId = 'middle_noun_compound';
const middleNounCollectiveThemeId = 'middle_noun_collective';
const middleNounProperThemeId = 'middle_noun_proper';

const middleNounTypeThemeIds = {
  middleNounCommonThemeId,
  middleNounAbstractThemeId,
  middleNounMaterialThemeId,
  middleNounCompoundThemeId,
  middleNounCollectiveThemeId,
  middleNounProperThemeId,
};

bool isMiddleNounTypeTheme(String? themeId) =>
    themeId != null && middleNounTypeThemeIds.contains(themeId);

/// 단어 학습 카드에 표시할 명사 종류별 예문 라벨.
String? nounTypeExampleLabel(String? themeId) {
  return switch (themeId) {
    middleNounCommonThemeId => '보통명사 예문',
    middleNounAbstractThemeId => '추상명사 예문',
    middleNounMaterialThemeId => '물질명사 예문',
    middleNounCompoundThemeId => '복합명사 예문',
    middleNounCollectiveThemeId => '집합명사 예문',
    middleNounProperThemeId => '고유명사 예문',
    _ => null,
  };
}