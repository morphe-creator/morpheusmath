import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

GrammarPracticeItem gCompose(
  String id,
  String ko,
  List<String> words,
  String why, {
  List<String> distractors = const [],
  List<List<String>> acceptedVariants = const [],
  String tenseHint = '',
  String areaId = '',
}) {
  // 시제 단원만 한글 분류를 붙인다. 영어 정답·형태(was cleaned 등)는 문제에 넣지 않는다.
  final gloss = tenseHint.isEmpty ? ko : '$ko  〔$tenseHint〕';
  final used = <String>{...words};
  for (final variant in acceptedVariants) {
    used.addAll(variant);
  }
  final cleanDistractors = [
    for (final token in distractors)
      if (!used.contains(token)) token,
  ];
  return GrammarPracticeItem.compose(
    id: id,
    prompt: '한글로 주어진 말을 영어 문장으로 만드세요.',
    koreanGloss: gloss,
    correctWords: words,
    distractors: cleanDistractors,
    acceptedVariants: acceptedVariants,
    explanation: why,
    areaId: areaId,
  );
}

List<String> swapFirstToken(List<String> words, String from, String to) {
  final index = words.indexOf(from);
  if (index < 0) return List<String>.of(words);
  final out = List<String>.of(words);
  out[index] = to;
  return out;
}

List<List<String>> _relSwapVariants(List<String> words, String a, String b) {
  if (words.contains(a) && !words.contains(b)) {
    return [swapFirstToken(words, a, b)];
  }
  if (words.contains(b) && !words.contains(a)) {
    return [swapFirstToken(words, b, a)];
  }
  return const [];
}

/// 사람 선행사: who 또는 that. 오답 파편은 which/where처럼 명백한 것만.
GrammarPracticeItem gRelPerson(
  String id,
  String ko,
  List<String> words,
  String why, {
  List<String> distractors = const ['which', 'where'],
}) {
  final variants = _relSwapVariants(words, 'who', 'that');
  final note = '사람 선행사에는 who 또는 that을 씁니다.';
  return gCompose(
    id,
    ko,
    words,
    why.contains(note) ? why : '$why $note',
    distractors: distractors,
    acceptedVariants: variants,
  );
}

/// 사물 선행사: which 또는 that. 오답 파편은 who/where처럼 명백한 것만.
GrammarPracticeItem gRelThing(
  String id,
  String ko,
  List<String> words,
  String why, {
  List<String> distractors = const ['who', 'where'],
}) {
  final variants = _relSwapVariants(words, 'which', 'that');
  final note = '사물 선행사에는 which 또는 that을 씁니다.';
  return gCompose(
    id,
    ko,
    words,
    why.contains(note) ? why : '$why $note',
    distractors: distractors,
    acceptedVariants: variants,
  );
}

/// 목적격 관계대명사 생략형. 생략·who/that(사람) 또는 생략·which/that(사물)을 모두 정답으로 둔다.
GrammarPracticeItem gRelOmit(
  String id,
  String ko,
  List<String> omitted,
  List<String> withPronoun,
  String why, {
  required bool person,
}) {
  final variants = <List<String>>[withPronoun];
  if (person) {
    variants.addAll(_relSwapVariants(withPronoun, 'who', 'that'));
  } else {
    variants.addAll(_relSwapVariants(withPronoun, 'which', 'that'));
  }
  final note = person
      ? '목적격은 생략하거나 who 또는 that을 쓸 수 있습니다.'
      : '목적격은 생략하거나 which 또는 that을 쓸 수 있습니다.';
  return gCompose(
    id,
    ko,
    omitted,
    why.contains(note) ? why : '$why $note',
    distractors: person ? const ['which', 'where'] : const ['who', 'where'],
    acceptedVariants: variants,
  );
}

GrammarPracticeItem gComplete(
  String id,
  String ko,
  List<String> words,
  List<String> extra,
  String why,
) {
  return GrammarPracticeItem.complete(
    id: id,
    prompt: '알맞은 말을 골라 문장을 완성하세요.',
    koreanGloss: ko,
    correctWords: words,
    distractors: extra,
    explanation: why,
  );
}

/// 조립된 단어 표시. 번호 없이 단어만 이어 문장처럼 보이게 한다.
String builtLabel(int index, String word) => word;

/// 초보자용 해설: 문법이 하는 일 + 읽는 방법 + 한글 뜻.
String grammarExplain(String role, String ko) {
  return '이 문장에서 문법이 하는 일: $role\n'
      '한글로 읽으면: $ko\n'
      '먼저 누가–무슨 일인지(핵심)를 잡고, 나머지 말은 장면이나 부가 정보로 붙여 읽으세요.';
}

GrammarPracticeItem gInterpret(
  String id,
  String en,
  List<String> options,
  int correctIndex,
  String why, {
  String prompt = '올바른 해석은?',
  String koreanGloss = '',
}) {
  return GrammarPracticeItem.interpret(
    id: id,
    prompt: prompt,
    sentence: en,
    options: options,
    correctIndex: correctIndex,
    explanation: why,
    koreanGloss: koreanGloss,
  );
}
