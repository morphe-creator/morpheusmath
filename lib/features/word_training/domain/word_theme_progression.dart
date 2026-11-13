import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';

/// 내가 만든 단어장. 커리큘럼 순차 해금 줄에서는 빠진다.
bool isUserOwnedWordTheme(String id) =>
    id.startsWith('my_') || id.startsWith('user_');

/// 지금 보이는 목록에서 사용자 단어장을 건너뛴 바로 앞 단어장.
WordTheme? previousCurriculumWordTheme(List<WordTheme> themes, int index) {
  if (index <= 0 || index > themes.length) return null;
  for (var j = index - 1; j >= 0; j--) {
    if (isUserOwnedWordTheme(themes[j].id)) continue;
    return themes[j];
  }
  return null;
}

/// 단어장 테스트 시작 창이 처음 고르는 문항 수.
///
/// 20개 이하면 단어장 전체, 그보다 많으면 10개다.
int defaultWordTestCount(WordTheme theme) {
  final max = theme.isClozeHandwriting
      ? theme.vocabCountFor(WordVocabMode.basic)
      : theme.words.length;
  if (max <= 20) return max < 0 ? 0 : max;
  return 10;
}
