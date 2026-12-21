import 'package:morpheusmath/features/english_grammar/data/lessons/lesson_art1_articles.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/lesson_b00_what_is_grammar.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/lesson_b01_sentence_core.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/lesson_b02_pattern1.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';

/// 호롱이 설명 구조로 이관한 단원 목록(2026-12-17 파일럿 4단원).
///
/// 여기 등록된 개념 노드는 새 흐름(호롱이 대화 → 개념 O/X → 개념 객관식 → 영작 연습)으로 열리고,
/// 등록되지 않은 단원은 기존 개념 화면(GrammarTheoryScreen)으로 그대로 열린다.
/// 단원을 이관할 때는 `data/lessons/` 에 파일 하나를 더하고 이 목록에 한 줄을 더한다.
const List<GrammarLessonSpec> grammarHollongLessons = [
  lessonB00,
  lessonB01,
  lessonArt1,
  lessonB02,
];

final Map<String, GrammarLessonSpec> _byLevel = {
  for (final lesson in grammarHollongLessons) lesson.levelId: lesson,
};

/// [levelId] 개념 노드의 호롱이 설명 수업. 아직 이관 전이면 null.
GrammarLessonSpec? grammarLessonFor(String levelId) => _byLevel[levelId];

bool hasGrammarLesson(String levelId) => _byLevel.containsKey(levelId);
