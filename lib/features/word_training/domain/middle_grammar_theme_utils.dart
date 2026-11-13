import 'package:morpheusmath/features/word_training/domain/middle_noun_type_utils.dart';
import 'package:morpheusmath/features/word_training/domain/middle_time_utils.dart';
import 'package:morpheusmath/features/word_training/domain/middle_verb_pattern_utils.dart';

/// 학습 테마(문법·시간 등)에 맞는 예문 라벨.
String? grammarThemeExampleLabel(String? themeId) =>
    verbPatternExampleLabel(themeId) ??
    nounTypeExampleLabel(themeId) ??
    timeThemeExampleLabel(themeId);

bool isMiddleGrammarTheme(String? themeId) =>
    isMiddleVerbPatternTheme(themeId) || isMiddleNounTypeTheme(themeId);