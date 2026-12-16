/// 개념 페이지 형식(템플릿) 목록. 순수 Dart 라서 동기화 스크립트도 그대로 쓴다.
///
/// 새 형식을 만들 때는 여기에 [ElemPageSpec] 을 한 줄 더하고,
/// `presentation/page_templates/` 에 위젯 파일과 레지스트리 등록을 더한다.
/// 자세한 순서는 `presentation/page_templates/README.md`.
library;

/// 형식 하나의 규칙.
class ElemPageSpec {
  const ElemPageSpec({
    required this.key,
    required this.label,
    required this.summary,
    this.aliases = const [],
    this.fieldTags = const {},
    this.requiredFields = const [],
    this.needsBeats = true,
    this.needsFigure = false,
  });

  /// 코드에서 쓰는 이름. 원고에도 이 이름을 그대로 쓸 수 있다.
  final String key;

  /// 한글 이름(원고에서도 쓸 수 있다).
  final String label;

  /// 언제 쓰는지 한 줄 설명.
  final String summary;

  /// 원고에서 쓸 수 있는 다른 이름.
  final List<String> aliases;

  /// 이 형식이 읽는 페이지 단위 줄 머리말 → 필드 이름. 예: `질문` → `question`.
  final Map<String, String> fieldTags;

  /// 반드시 있어야 하는 필드 이름.
  final List<String> requiredFields;

  /// 호롱 대사(`호롱:`)가 하나 이상 있어야 하는가.
  final bool needsBeats;

  /// `그림:` 이 하나 이상 있어야 하는가.
  final bool needsFigure;

  bool matches(String raw) {
    final v = raw.trim().toLowerCase();
    // 키에 대문자가 있는 형식(choiceFigure · inputFigure)도 찾도록 양쪽을 소문자로 비교한다.
    return v == key.toLowerCase() || v == label.toLowerCase() || aliases.any((a) => a.toLowerCase() == v);
  }
}

/// 페이지 형식 모음.
abstract final class ElemPageTypes {
  static const String intro = 'intro';
  static const String dialogue = 'dialogue';
  static const String infographic = 'infographic';
  static const String compare = 'compare';
  static const String supplement = 'supplement';
  static const String aiLab = 'aiLab';

  static const String choice = 'choice';
  static const String choiceFigure = 'choiceFigure';
  static const String input = 'input';
  static const String inputFigure = 'inputFigure';

  /// 연습 문항이 쓰는 문제 틀 이름.
  static String ofProblem({required bool isChoice, required bool hasFigure}) {
    if (isChoice) return hasFigure ? choiceFigure : choice;
    return hasFigure ? inputFigure : input;
  }

  /// 원고에서 형식을 고르는 줄 머리말. 예: `형식: 비교`
  static const String typeTag = '형식';

  /// 인트로를 제목 줄로 바로 시작할 때 쓰는 제목 이름. 예: `## 인트로`
  static const List<String> introHeadings = ['인트로', '시작'];

  static const List<ElemPageSpec> specs = [
    ElemPageSpec(
      key: intro,
      label: '인트로',
      summary: '단원 첫 화면. 왼쪽 단원 제목 | 오른쪽 호롱의 시작 질문.',
      aliases: ['시작', '도입'],
      fieldTags: {'질문': 'question', '단원': 'unitTitle'},
      requiredFields: ['question'],
      needsBeats: false,
    ),
    ElemPageSpec(
      key: dialogue,
      label: '대화',
      summary: '일반 페이지. 왼쪽 칠판(식·규칙·계산 줄), 오른쪽 호롱 대화와 입력. 형식을 안 쓰면 이것.',
      aliases: ['일반', '기본', '칠판'],
    ),
    ElemPageSpec(
      key: infographic,
      label: '인포그래픽',
      summary: '그림 중심 페이지. 왼쪽 그림(누르면 크게), 오른쪽 호롱 해설.',
      aliases: ['그림', '도해'],
      needsFigure: true,
    ),
    ElemPageSpec(
      key: compare,
      label: '비교',
      summary: '두 식·두 결과를 나란히 비교하는 그림 페이지. 그림 영역이 더 넓다.',
      aliases: ['대조'],
      needsFigure: true,
    ),
    ElemPageSpec(
      key: supplement,
      label: '보충학습',
      summary: '본편 개념 옆에 붙는 보충 페이지. 본편 Step과는 따로, 보충 단추로 연다.',
      aliases: ['보충', '보강'],
      fieldTags: {'붙임': 'afterStep'},
    ),
    ElemPageSpec(
      key: aiLab,
      label: 'AI 실험',
      summary: '고3 인공지능 수학 체험 페이지. 왼쪽 실험판(픽셀 그리기 · 스팸 필터 · 경사하강법), 오른쪽 호롱 대화. `AI실험:` 줄로 실험을 고른다.',
      aliases: ['AI실험', '실험실', 'ai체험'],
      fieldTags: {'AI실험': 'lab'},
      requiredFields: ['lab'],
    ),
    ElemPageSpec(
      key: choice,
      label: '객관식',
      summary: '문제 틀. 왼쪽 문항·보기, 오른쪽 연습장(필기). 연습 화면이 자동으로 고른다.',
      aliases: ['문제객관식'],
    ),
    ElemPageSpec(
      key: choiceFigure,
      label: '그림 객관식',
      summary: '문제 틀. 왼쪽 그림과 문항·보기, 오른쪽 연습장(필기).',
      aliases: ['그림객관식'],
      needsFigure: true,
    ),
    ElemPageSpec(
      key: input,
      label: '주관식',
      summary: '문제 틀. 왼쪽 문항·숫자 입력, 오른쪽 연습장(필기).',
      aliases: ['문제주관식'],
    ),
    ElemPageSpec(
      key: inputFigure,
      label: '그림 주관식',
      summary: '문제 틀. 왼쪽 그림과 문항·숫자 입력, 오른쪽 연습장(필기).',
      aliases: ['그림주관식'],
      needsFigure: true,
    ),
  ];

  static ElemPageSpec? find(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    for (final s in specs) {
      if (s.matches(raw)) return s;
    }
    return null;
  }

  /// 실행 중에는 모르는 이름이어도 대화(dialogue)로 보여 준다.
  static String resolve(String? raw) => find(raw)?.key ?? dialogue;

  static ElemPageSpec specOf(String key) => find(key) ?? specs.firstWhere((s) => s.key == dialogue);

  /// 오류 안내용 목록.
  static String get help => specs.map((s) => '${s.key}(${s.label})').join(', ');
}