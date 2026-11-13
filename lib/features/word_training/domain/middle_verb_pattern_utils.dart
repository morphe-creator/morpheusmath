/// 중등 5형식 동사 테마 ID와 예문 라벨 매핑.
const middleVerbType1ThemeId = 'middle_verb_type1';
const middleVerbType2ThemeId = 'middle_verb_type2';
const middleVerbType3ThemeId = 'middle_verb_type3';
const middleVerbType4ThemeId = 'middle_verb_type4';
const middleVerbType5ThemeId = 'middle_verb_type5';

const middleVerbPatternThemeIds = {
  middleVerbType1ThemeId,
  middleVerbType2ThemeId,
  middleVerbType3ThemeId,
  middleVerbType4ThemeId,
  middleVerbType5ThemeId,
};

bool isMiddleVerbPatternTheme(String? themeId) =>
    themeId != null && middleVerbPatternThemeIds.contains(themeId);

/// 단어 학습 카드에 표시할 형식별 예문 라벨.
String? verbPatternExampleLabel(String? themeId) {
  return switch (themeId) {
    middleVerbType1ThemeId => '1형식 예문 (S + V)',
    middleVerbType2ThemeId => '2형식 예문 (S + V + C)',
    middleVerbType3ThemeId => '3형식 예문 (S + V + O)',
    middleVerbType4ThemeId => '4형식 예문 (S + V + IO + DO)',
    middleVerbType5ThemeId => '5형식 예문 (S + V + O + OC)',
    _ => null,
  };
}