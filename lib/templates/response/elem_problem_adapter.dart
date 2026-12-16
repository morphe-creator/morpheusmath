/// 수학 [ElemProblem] → 공용 답변 대응 모듈 연결(기존 수학 문항을 고치지 않고 모듈에 태운다).
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;

import 'numeric_answer.dart';
import 'response_spec.dart';

/// O/X 3지 → ox, 객관식 → choice(보기별 피드백 · 오개념 태그는 ElemProblem.choiceFeedback/misconceptionTags),
/// 수로 읽히는 답 → numeric, 그 밖 → basic.
ResponseSpec responseSpecFromElem(ElemProblem p, {List<String> hints = const [], String? typeId}) {
  if (p.ox) {
    return OxResponse(truth: p.answer == ElemProblem.oxO, explanation: p.explanation, hints: hints, typeId: typeId);
  }
  final choices = p.choices;
  if (choices != null) {
    return ChoiceResponse(
      options: [
        for (final c in choices)
          ChoiceOption(c, why: p.choiceFeedback?[c] ?? '', ok: c == p.answer, tag: p.misconceptionTags?[c]),
      ],
      explanation: p.explanation,
      hints: hints,
      typeId: typeId,
    );
  }
  if (NumericValue.parse(p.answer) != null) {
    return NumericResponse(answer: p.answer, explanation: p.explanation, hints: hints, typeId: typeId);
  }
  return BasicResponse(answer: p.answer, explanation: p.explanation, hints: hints, typeId: typeId);
}

/// 학생이 고른 글/입력 → 모듈 답. 「잘 모르겠다」는 [DontKnow].
StudentAnswer studentAnswerFromElem(ElemProblem p, String input) {
  if (p.ox) {
    if (p.isUnsure(input)) return const DontKnow();
    return OxPick(input == ElemProblem.oxO);
  }
  final choices = p.choices;
  if (choices != null) return ChoicePick(choices.indexOf(input));
  return TextInput(input);
}
