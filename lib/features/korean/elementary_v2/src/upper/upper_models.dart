/// 초3~6 국어 — 대화형 개념(뜻 → 왜 → 기억) + 여러 모양 문제 단원 모델.
library;

/// 2022 개정 국어과 영역.
enum UpperDomain {
  listen('듣기·말하기'),
  read('읽기'),
  write('쓰기'),
  grammar('문법'),
  lit('문학'),
  media('매체');

  const UpperDomain(this.label);
  final String label;
}

/// 개념 카드 종류: 뜻(무엇일까?) → 왜(왜 그럴까?) → 기억(꼭 기억해!).
enum ConceptKind {
  meaning('뜻', '무엇일까?'),
  why('왜', '왜 그럴까?'),
  remember('기억', '꼭 기억해!');

  const ConceptKind(this.badge, this.prompt);
  final String badge;
  final String prompt;
}

/// 개념 대화 한 줄. [horong]이 아니면 학생(나)의 말.
class ConceptLine {
  const ConceptLine(this.text, {this.horong = true});
  final String text;
  final bool horong;
}

/// 개념 카드 — 호롱과 학생의 대화 + 오른쪽(또는 아래) 개념 칠판.
class ConceptCard {
  const ConceptCard({required this.kind, required this.title, required this.lines, required this.board});
  final ConceptKind kind;
  final String title;
  final List<ConceptLine> lines;

  /// 칠판에 적는 예시·정리 줄.
  final List<String> board;
}

/// 문제 모양: 고르기 · O/X · 순서 맞추기 · 문장 찾기.
enum ProblemType {
  choice('고르기'),
  ox('O·X'),
  order('순서 맞추기'),
  pick('문장 찾기');

  const ProblemType(this.label);
  final String label;
}

class UpperProblem {
  const UpperProblem({
    required this.type,
    required this.stem,
    required this.options,
    required this.answer,
    required this.explain,
    required this.hint,
    this.passage,
    this.display = const [],
    this.advanced = false,
  });

  final ProblemType type;
  final String stem;

  /// 고르기·문장 찾기: 선택지 / O·X: ['O','X'] / 순서: 바른 순서대로의 항목.
  final List<String> options;

  /// 정답 칸. 순서 문제는 -1(바른 순서는 [options] 그대로).
  final int answer;
  final String explain;

  /// 첫 오답 뒤 호롱이 주는 힌트.
  final String hint;
  final String? passage;

  /// 순서 문제의 화면 표시 순서(원래 칸 번호). 바른 순서와 다르게 섞여 있다.
  final List<int> display;

  /// 2022 개정 초등 교육과정 밖(중학교 등) 내용 — 「심화」 배지로 보인다.
  final bool advanced;
}

/// 초3~6 한 단원.
class UpperKoUnit {
  const UpperKoUnit({
    required this.id,
    required this.unitCode,
    required this.grade,
    required this.semester,
    required this.title,
    required this.goal,
    required this.standards,
    required this.domains,
    required this.cards,
    required this.problems,
    required this.learnedWords,
    this.advancedNote,
  });

  /// `초3-kor-…` — 보상 정책 정규식 ^(초|중|고)(\d) 와 맞춘다.
  final String id;

  /// 단원 지도 번호. 예: `3-1-01`.
  final String unitCode;
  final int grade;
  final int semester;
  final String title;
  final String goal;

  /// 2022 개정 성취기준 코드. 예: `4국04-01`.
  final List<String> standards;
  final List<UpperDomain> domains;
  final List<ConceptCard> cards;
  final List<UpperProblem> problems;
  final List<String> learnedWords;

  /// 교육과정 밖 내용을 심화로 둔 까닭(있으면).
  final String? advancedNote;

  String get unitLabel => '$grade학년 $semester학기 ${int.parse(unitCode.substring(4))}단원';
  ConceptCard? get rememberCard => cards.where((c) => c.kind == ConceptKind.remember).firstOrNull;
}

class UpperKoTerm {
  const UpperKoTerm({required this.grade, required this.semester, required this.units});
  final int grade;
  final int semester;
  final List<UpperKoUnit> units;
  String get code => '$grade-$semester';
  String get label => '$grade학년 $semester학기';
}

/// 단원 결과(첫 도전 기준).
class UpperResult {
  const UpperResult({required this.firstTry, required this.total});
  final int firstTry;
  final int total;
  double get ratio => total == 0 ? 0 : firstTry / total;
}
