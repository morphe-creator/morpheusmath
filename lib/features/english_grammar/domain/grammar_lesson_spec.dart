/// 영문법학습소 「호롱이 설명 구조」 데이터 형식 (2026-12-17, 장휘님 t3823u).
///
/// 한 단원 = 인트로(왜 이 문법이 필요할까?) → 장면(왼쪽 핵심 개념 보드 + 오른쪽 호롱이 대화)
/// → 영작 전 개념 O/X → 개념 객관식 → 기존 영작(compose/complete) 연습.
///
/// 순수 Dart 라서 검사 · 변환 스크립트에서도 그대로 쓴다. 화면은 공용 템플릿
/// (개념 대화: `ElemStepConceptView`, 퀴즈: `lib/templates/response/assessment_screen.dart`)이 그린다.
/// 나머지 단원도 같은 형식으로 `data/lessons/` 에 파일 하나씩 더해 순차 이관한다.
library;

/// 왼쪽 보드 한 칸의 종류.
enum GrammarBoardKind {
  /// 공식 · 구조(예: 1형식 = 주어 + 동사).
  formula,

  /// 예문 한 줄(핵심 부분 강조 + 우리말 뜻).
  example,

  /// 비교표.
  compare,

  /// 핵심 포인트(체크 표시).
  point,

  /// 한 줄 정리(꼭 기억할 문장).
  remember,
}

/// 왼쪽 「기억할 개념」 보드의 한 칸. [at] 번째 대사가 나올 때부터 보인다(0부터).
class GrammarBoardItem {
  const GrammarBoardItem.formula(this.text, {this.at = 0})
      : kind = GrammarBoardKind.formula,
        ko = '',
        core = const [],
        headers = const [],
        rows = const [];

  const GrammarBoardItem.example(this.text, {this.ko = '', this.core = const [], this.at = 0})
      : kind = GrammarBoardKind.example,
        headers = const [],
        rows = const [];

  const GrammarBoardItem.compare({required this.headers, required this.rows, this.text = '', this.at = 0})
      : kind = GrammarBoardKind.compare,
        ko = '',
        core = const [];

  const GrammarBoardItem.point(this.text, {this.at = 0})
      : kind = GrammarBoardKind.point,
        ko = '',
        core = const [],
        headers = const [],
        rows = const [];

  const GrammarBoardItem.remember(this.text, {this.at = 0})
      : kind = GrammarBoardKind.remember,
        ko = '',
        core = const [],
        headers = const [],
        rows = const [];

  final GrammarBoardKind kind;

  /// 본문(공식 · 예문 · 포인트 · 정리 문장, 비교표는 표 제목).
  final String text;

  /// 예문의 우리말 뜻.
  final String ko;

  /// 예문 안에서 강조할 부분(핵심 주어 · 동사 등). 본문에 그대로 들어 있어야 한다.
  final List<String> core;

  final List<String> headers;
  final List<List<String>> rows;

  /// 이 칸이 나타나는 대사 번호(장면 안에서 0부터).
  final int at;
}

/// 오른쪽 대화 한 장면(「다음」 한 번). [choices] 가 있으면 호롱이 묻고 학생이 고른다.
class GrammarLessonBeat {
  const GrammarLessonBeat(
    this.speech, {
    this.student = false,
    this.question = '',
    this.choices = const [],
    this.answer = '',
    this.reactions = const {},
    this.hint = '',
    this.reveal = '',
  });

  /// 호롱이(또는 학생) 대사.
  final String speech;
  final bool student;

  /// 대화 중 물음. 비어 있으면 설명 대사.
  final String question;
  final List<String> choices;

  /// [choices] 중 정답(글자 그대로).
  final String answer;

  /// 보기 글 → 그 보기를 골랐을 때 호롱이 반응.
  final Map<String, String> reactions;
  final String hint;
  final String reveal;

  bool get asks => choices.isNotEmpty;
}

/// 장면 하나 = 왼쪽 보드 + 오른쪽 대사들.
class GrammarLessonScene {
  const GrammarLessonScene({required this.title, required this.board, required this.beats});

  final String title;
  final List<GrammarBoardItem> board;
  final List<GrammarLessonBeat> beats;
}

/// 영작 전 개념 퀴즈 한 문항(O/X 또는 객관식).
class GrammarConceptQuizItem {
  /// O/X: [prompt] 문장이 맞으면 [truth] = true.
  const GrammarConceptQuizItem.ox({
    required this.id,
    required String statement,
    required this.truth,
    required this.explanation,
    this.correction,
  })  : prompt = statement,
        options = const [],
        correctIndex = -1,
        isOx = true;

  const GrammarConceptQuizItem.choice({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  })  : truth = false,
        correction = null,
        isOx = false;

  final String id;
  final String prompt;
  final bool isOx;
  final bool truth;
  final String? correction;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// 한 단원의 호롱이 설명 수업.
class GrammarLessonSpec {
  const GrammarLessonSpec({
    required this.levelId,
    required this.title,
    required this.why,
    required this.scenes,
    required this.oxQuiz,
    required this.choiceQuiz,
  });

  /// 문법 지도 개념 노드 id(예: `E-GR-B-00-T`).
  final String levelId;
  final String title;

  /// 인트로에서 호롱이 던지는 「왜 이 문법이 필요할까?」 질문.
  final String why;
  final List<GrammarLessonScene> scenes;
  final List<GrammarConceptQuizItem> oxQuiz;
  final List<GrammarConceptQuizItem> choiceQuiz;
}

/// 데이터 검사. 문제가 없으면 빈 목록.
List<String> grammarLessonIssues(GrammarLessonSpec spec) {
  final out = <String>[];
  final tag = spec.levelId;
  if (!spec.levelId.endsWith('-T')) out.add('$tag: 개념 노드(-T) id 여야 해요.');
  if (spec.title.trim().isEmpty) out.add('$tag: 제목이 비었어요.');
  if (spec.why.trim().isEmpty) out.add('$tag: 「왜 필요할까」 질문이 비었어요.');
  if (spec.scenes.length < 2) out.add('$tag: 장면이 2개 이상 필요해요.');
  var remembers = 0;
  for (final (si, scene) in spec.scenes.indexed) {
    final where = '$tag 장면${si + 1}';
    if (scene.beats.isEmpty) out.add('$where: 대사가 없어요.');
    if (scene.board.isEmpty) out.add('$where: 왼쪽 보드가 비었어요.');
    if (scene.board.isNotEmpty && scene.board.every((b) => b.at > 0)) {
      out.add('$where: 첫 대사에서 보일 보드 칸(at: 0)이 없어요.');
    }
    for (final item in scene.board) {
      if (item.kind == GrammarBoardKind.remember) remembers++;
      if (item.at < 0 || item.at >= scene.beats.length) {
        out.add('$where: 보드 칸 「${item.text}」의 at(${item.at})이 대사 범위 밖이에요.');
      }
      for (final c in item.core) {
        if (!item.text.contains(c)) out.add('$where: 강조 「$c」가 예문 「${item.text}」에 없어요.');
      }
      if (item.kind == GrammarBoardKind.compare) {
        if (item.headers.isEmpty || item.rows.isEmpty) out.add('$where: 비교표가 비었어요.');
        for (final row in item.rows) {
          if (row.length != item.headers.length) out.add('$where: 비교표 칸 수가 머리줄과 달라요.');
        }
      }
    }
    for (final beat in scene.beats) {
      if (beat.speech.trim().isEmpty && beat.question.trim().isEmpty) out.add('$where: 빈 대사가 있어요.');
      if (beat.asks) {
        if (beat.question.trim().isEmpty) out.add('$where: 보기는 있는데 물음이 없어요.');
        if (!beat.choices.contains(beat.answer)) out.add('$where: 정답 「${beat.answer}」이 보기에 없어요.');
        if (beat.choices.toSet().length != beat.choices.length) out.add('$where: 같은 보기가 두 번 있어요.');
        for (final key in beat.reactions.keys) {
          if (!beat.choices.contains(key)) out.add('$where: 반응 「$key」이 보기에 없어요.');
        }
      }
    }
  }
  if (remembers == 0) out.add('$tag: 한 줄 정리(remember)가 하나 이상 필요해요.');
  if (spec.oxQuiz.length < 4) out.add('$tag: 개념 O/X 는 4문항 이상이어야 해요.');
  if (spec.choiceQuiz.length < 3) out.add('$tag: 개념 객관식은 3문항 이상이어야 해요.');
  if (spec.oxQuiz.isNotEmpty &&
      (spec.oxQuiz.every((q) => q.truth) || spec.oxQuiz.every((q) => !q.truth))) {
    out.add('$tag: O/X 정답이 한쪽으로만 몰렸어요.');
  }
  final ids = <String>{};
  for (final q in [...spec.oxQuiz, ...spec.choiceQuiz]) {
    if (!ids.add(q.id)) out.add('$tag: 문항 id 「${q.id}」가 겹쳐요.');
    if (q.prompt.trim().isEmpty || q.explanation.trim().isEmpty) out.add('$tag ${q.id}: 문항 · 해설이 비었어요.');
  }
  for (final q in spec.oxQuiz) {
    if (!q.isOx) out.add('$tag ${q.id}: O/X 목록에 객관식이 있어요.');
  }
  for (final q in spec.choiceQuiz) {
    if (q.isOx) out.add('$tag ${q.id}: 객관식 목록에 O/X 가 있어요.');
    if (q.options.length < 3 || q.options.length > 5) out.add('$tag ${q.id}: 보기는 3~5개여야 해요.');
    if (q.correctIndex < 0 || q.correctIndex >= q.options.length) out.add('$tag ${q.id}: 정답 번호가 보기 범위 밖이에요.');
    if (q.options.toSet().length != q.options.length) out.add('$tag ${q.id}: 같은 보기가 있어요.');
  }
  return out;
}
