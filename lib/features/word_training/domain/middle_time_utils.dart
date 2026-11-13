/// 중등 시간·날짜 테마.
const middleTimeThemeId = 'middle_time';

bool isMiddleTimeTheme(String? themeId) => themeId == middleTimeThemeId;

/// 단어 학습 카드에 표시할 시간 관련 예문 라벨.
String? timeThemeExampleLabel(String? themeId) {
  if (themeId != middleTimeThemeId) return null;
  return '시간 예문';
}