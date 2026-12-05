/// 객관식 선지 원문자(① ② ③ ④ ⑤) 공용 함수(2026-12-05 t3260u · 과학 v2).
///
/// 시험지 형식: 「① ㄱ  ② ㄷ  ③ ㄱ, ㄴ  ④ ㄴ, ㄷ  ⑤ ㄱ, ㄴ, ㄷ」, 5지선다도 ① ~ ⑤.
/// 화면 · 은행 · 생성기 · (나중에) Word 시험지 내보내기가 같은 함수로 붙이도록 모아 둔다.
/// 선지 데이터(`ElemStepPrompt.choices`)에는 원문 그대로 두고(채점 · 풀이 반응 열쇠가 그대로 유지되도록),
/// 보여 줄 때 [elemMarkedChoice] / [elemNumberedChoices] 로 붙인다.
library;

const kElemChoiceMarks = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩'];

/// i 번째(0부터) 선지의 원문자. 10개를 넘으면 「(11)」.
String elemChoiceMark(int i) => i >= 0 && i < kElemChoiceMarks.length ? kElemChoiceMarks[i] : '(${i + 1})';

/// 이미 원문자로 시작하는 선지인가.
bool elemHasChoiceMark(String s) => s.isNotEmpty && kElemChoiceMarks.contains(s.trimLeft().substring(0, 1));

/// 「① 산소」처럼 원문자를 붙인다(이미 붙어 있으면 그대로).
String elemMarkedChoice(int i, String text) => elemHasChoiceMark(text) ? text : '${elemChoiceMark(i)} $text';

/// 선지 목록 전체에 원문자를 붙인다.
List<String> elemNumberedChoices(List<String> choices) => [for (var i = 0; i < choices.length; i++) elemMarkedChoice(i, choices[i])];

/// 원문자를 떼어 낸 원문(「① ㄱ, ㄴ」→「ㄱ, ㄴ」).
String elemStripChoiceMark(String s) => elemHasChoiceMark(s) ? s.trimLeft().substring(1).trimLeft() : s;
