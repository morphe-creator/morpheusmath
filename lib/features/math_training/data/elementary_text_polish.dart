import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 초등 레벨(add_/sub_/mul_/div_/E-) 인지
bool isElementaryLevelId(String levelId) =>
    levelId.startsWith('add_') ||
    levelId.startsWith('sub_') ||
    levelId.startsWith('mul_') ||
    levelId.startsWith('div_') ||
    levelId.startsWith('E-');

/// 초등 문제 글의 조사·활용을 앞말에 맞게 다듬습니다 (`조각를` → `조각을`, `공이(가)` → `공이`).
/// 수·정답 값은 바꾸지 않습니다.
MathProblem polishElementaryText(MathProblem p) {
  final q = _toElementaryInformal(fixKoreanJosa(p.question));
  final a = _toElementaryInformal(fixKoreanJosa(p.answer));
  final e = collapseDuplicateEqualities(
    _toElementaryInformal(fixKoreanJosa(p.explanation)),
  );
  final h = p.hint == null ? null : _toElementaryInformal(fixKoreanJosa(p.hint!));
  if (q == p.question && a == p.answer && e == p.explanation && h == p.hint) {
    return p;
  }
  return MathProblem(
    question: q,
    answer: a,
    explanation: e,
    hint: h,
    intermediateSteps: p.intermediateSteps,
    symbols: p.symbols,
    horizontalLayout: p.horizontalLayout,
    answerPrefix: p.answerPrefix,
    functionExtras: p.functionExtras,
    geometryExtras: p.geometryExtras,
    animalCounter: p.animalCounter,
    fractionShading: p.fractionShading,
    isOxQuiz: p.isOxQuiz,
    blackboardPages: p.blackboardPages,
    multipleChoiceGridLayout: p.multipleChoiceGridLayout,
  );
}

/// 초등 도형·측정 생성기에 남아 있던 존댓말 어미를 친구에게 설명하듯
/// 바꿔. 수식과 단위는 건드리지 않고 문장 끝 표현만 다듬어.
String _toElementaryInformal(String text) {
  var result = text;
  const replacements = <(String, String)>[
    ('계산하세요', '계산해'),
    ('구하세요', '구해'),
    ('찾으세요', '찾아'),
    ('확인하세요', '확인해'),
    ('비교하세요', '비교해'),
    ('아닙니다', '아니야'),
    ('있습니다', '있어'),
    ('없습니다', '없어'),
    ('않습니다', '않아'),
    ('됩니다', '돼'),
    ('입니다', '이야'),
    ('합니다', '해'),
    ('같습니다', '같아'),
    ('맞습니다', '맞아'),
    ('가능합니다', '가능해'),
    ('필요합니다', '필요해'),
    ('찾습니다', '찾아'),
    ('고릅니다', '골라'),
    ('나옵니다', '나와'),
    ('바꿉니다', '바꿔'),
    ('나눕니다', '나눠'),
    ('만듭니다', '만들어'),
    ('씁니다', '써'),
    ('뺍니다', '빼'),
    ('큽니다', '커'),
    ('높습니다', '높아'),
    ('많습니다', '많아'),
    ('무겁습니다', '무거워'),
    ('남았습니다', '남았어'),
    ('있었어요', '있었어'),
    ('쓰세요', '써'),
    ('넣으세요', '넣어'),
    ('터치하세요', '터치해'),
    ('고르시오', '골라'),
    ('구하시오', '구해'),
    ('큰가요?', '클까?'),
  ];
  for (final (formal, informal) in replacements) {
    result = result.replaceAll(formal, informal);
  }
  result = result
      .replaceAll('직육면체이야', '직육면체야')
      .replaceAll('직육면체이라서', '직육면체라서')
      .replaceAll('구이야', '구야')
      .replaceAll('구이 돼', '구가 돼');

  // '13개이다.' '□모둠이다.' 같은 문제 글 끝의 해라체도 반말로 맞춰.
  final countCopula = RegExp(
    r'((?:\d+|□)(?:개|명|권|원|자루|살|점|모둠|팀|줄|상자|묶음)?)이다(?=[.!?,\s]|$)',
  );
  result = result.replaceAllMapped(countCopula, (match) {
    final word = match[1]!;
    final last = word.codeUnitAt(word.length - 1);
    if (last == 0x25A1) return '$word야'; // □(네모)
    final isHangul = last >= 0xAC00 && last <= 0xD7A3;
    if (isHangul && (last - 0xAC00) % 28 == 0) return '$word야';
    return '$word이야'; // 받침 있는 단위, 숫자는 아래에서 다시 맞춰.
  });

  // '가지고 있었다.' '4개가 남았다.'처럼 문장 끝 해라체 과거형도 반말로.
  const pastEndings = <String, String>{
    '있었다': '있었어',
    '남았다': '남았어',
    '되었다': '됐어',
    '나왔다': '나왔어',
    '나누었다': '나눴어',
    '담았다': '담았어',
    '샀다': '샀어',
    '썼다': '썼어',
    '받았다': '받았어',
    '주었다': '줬어',
    '있다': '있어',
  };
  final pastEnding = RegExp(
    '(${pastEndings.keys.join('|')})(?=[.!?,]|\\s*\$)',
  );
  result = result.replaceAllMapped(
    pastEnding,
    (match) => pastEndings[match[1]!]!,
  );

  final numericCopula = RegExp(r'(\d+)(이야|야)(?=[^\d가-힣]|$)');
  result = result.replaceAllMapped(numericCopula, (match) {
    final digits = match.group(1)!;
    final last = digits.codeUnitAt(digits.length - 1) - 48;
    final hasFinalSound = {0, 1, 3, 6, 7, 8}.contains(last);
    return '$digits${hasFinalSound ? '이야' : '야'}';
  });
  return result;
}

final _duplicateEquality = RegExp(r'=\s*(\d+(?:\.\d+)?(?:/\d+)?)\s*=\s*\1(?![\d./])');

/// 풀이의 중복 등식 제거: `= 19/5 = 19/5` → `= 19/5`, `2×1 = 2 = 2` → `2×1 = 2`
String collapseDuplicateEqualities(String text) =>
    text.replaceAllMapped(_duplicateEquality, (m) => '= ${m[1]}');
