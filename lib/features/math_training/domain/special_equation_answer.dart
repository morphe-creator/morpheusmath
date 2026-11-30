/// 일차방정식 특수해(해 없음 · 무수히 많음) 입력·채점.
///
/// 예전에 생성기가 저장한 문자열(`해 없음`, `모든 수` 등)과
/// 키패드/필기 버튼의 표준 토큰을 채점에서 모두 받는다.
const String kNoSolutionToken = 'NO_SOLUTION';
const String kInfiniteSolutionsToken = 'INFINITE_SOLUTIONS';

const String kNoSolutionLabel = '해 없음';
const String kInfiniteSolutionsLabel = '무수히 많음';

/// 특수해를 주관식으로 입력하는 단원. 해당 유형 전체에 버튼을 보여
/// 정답이 특수해인 문항만 버튼이 뜨는 일이 없게 한다.
/// M-EQ-14는 4지선다(일차방정식+특수해)로 바뀌어 이 집합에서 빠졌다.
const Set<String> kSpecialEquationAnswerLevelIds = <String>{};

enum SpecialEquationAnswerKind { noSolution, infiniteSolutions }

bool allowsSpecialEquationAnswers(String? levelId, {String? question}) {
  if (levelId != null && kSpecialEquationAnswerLevelIds.contains(levelId)) {
    return true;
  }
  // 오답노트 등에서 레벨 ID가 빠졌을 때를 위한 보조 판별.
  final q = question ?? '';
  return q.contains('모든 수 또는 해 없음');
}

String _compactSpecialAnswer(String raw) {
  var s = raw.trim().replaceAll(RegExp(r'\s+'), '');
  s = s.replaceAll('(', '').replaceAll(')', '');
  return s.toLowerCase();
}

const Set<String> _noSolutionAliases = {
  'no_solution',
  'nosolution',
  '해없음',
  '해가없음',
  '해가없다',
  '해가없습니다',
  '해가없어',
  '실수해없음',
  '근이없다',
  '무해',
  '불능',
};

const Set<String> _infiniteSolutionAliases = {
  'infinite_solutions',
  'infinitesolutions',
  'infinitelymany',
  '무수히많음',
  '무수히많다',
  '무수히많은',
  '해가무수히많다',
  '해가무수히많음',
  '무한히많다',
  '무한히많음',
  '모든수',
  '모든실수',
  '해는모든수',
  '해는모든실수',
  '부정',
};

SpecialEquationAnswerKind? parseSpecialEquationAnswer(String raw) {
  final s = _compactSpecialAnswer(raw);
  if (s.isEmpty) return null;
  if (_noSolutionAliases.contains(s)) {
    return SpecialEquationAnswerKind.noSolution;
  }
  if (_infiniteSolutionAliases.contains(s)) {
    return SpecialEquationAnswerKind.infiniteSolutions;
  }
  return null;
}

bool isSpecialEquationAnswer(String raw) =>
    parseSpecialEquationAnswer(raw) != null;

bool specialEquationAnswersEqual(String expected, String user) {
  final e = parseSpecialEquationAnswer(expected);
  final u = parseSpecialEquationAnswer(user);
  return e != null && e == u;
}

/// 표준 토큰은 한글 표기로, 그 밖의 기존 문자열은 그대로 보여 준다.
String formatSpecialEquationAnswer(String raw) {
  switch (parseSpecialEquationAnswer(raw)) {
    case SpecialEquationAnswerKind.noSolution:
      final compact = _compactSpecialAnswer(raw);
      if (compact == kNoSolutionToken.toLowerCase() ||
          compact == 'nosolution' ||
          compact == 'no_solution') {
        return kNoSolutionLabel;
      }
      return raw.trim().isEmpty ? kNoSolutionLabel : raw.trim();
    case SpecialEquationAnswerKind.infiniteSolutions:
      final compact = _compactSpecialAnswer(raw);
      if (compact == kInfiniteSolutionsToken.toLowerCase() ||
          compact == 'infinitesolutions' ||
          compact == 'infinite_solutions' ||
          compact == 'infinitelymany') {
        return kInfiniteSolutionsLabel;
      }
      return raw.trim().isEmpty ? kInfiniteSolutionsLabel : raw.trim();
    case null:
      return raw;
  }
}

String specialEquationToken(SpecialEquationAnswerKind kind) {
  return switch (kind) {
    SpecialEquationAnswerKind.noSolution => kNoSolutionToken,
    SpecialEquationAnswerKind.infiniteSolutions => kInfiniteSolutionsToken,
  };
}
