/// 고등 통합과학(통합과학1 · 통합과학2, 2022 개정) 새 학습소 모델.
///
/// 한 단원 = 호롱이 대화형 개념 스텝 + 연습 2세트(개념 다지기 · 모의고사 도전, 각 5지선다 6문항)
/// + 단원 중간 인터랙션 게임 1개(실험실 · 분류 · 짝 맞추기 · 순서 맞추기).
/// 진도 키는 단원 id(`high_is_c1_u01` …)로 시작해 기존 `과학학습소`(힘·역학) · 초등 과학 · 고등 통합과학(`mid_sci_*`) 키와 겹치지 않는다.
library;

/// 호롱이 표정.
enum HighIntSciMood { hello, think, happy, wow, cheer, oops }

/// 대화 스텝 종류.
enum HighIntSciStepKind {
  /// 말 걸기·예측: 어떤 답을 골라도 그 답에 맞춘 반응 뒤 넘어간다.
  talk,

  /// 개념 확인: 정답을 고를 때까지 도움말을 주며 다시 고른다.
  check,

  /// 마무리: 연습 · 인터랙션으로 이어지는 단추.
  finale,
}

class HighIntSciReply {
  const HighIntSciReply(this.label, this.reaction, {this.mood = HighIntSciMood.happy, this.correct});

  final String label;
  final String reaction;
  final HighIntSciMood mood;

  /// [HighIntSciStepKind.check]에서만: true = 정답.
  final bool? correct;
}

class HighIntSciStep {
  const HighIntSciStep({
    required this.id,
    required this.kind,
    required this.lines,
    required this.caption,
    this.replies = const [],
    this.mood = HighIntSciMood.hello,
    this.art = 0,
    this.formula,
  });

  final String id;
  final HighIntSciStepKind kind;

  /// 호롱이 말(최대 3문장).
  final List<String> lines;
  final List<HighIntSciReply> replies;
  final HighIntSciMood mood;

  /// 왼쪽 그림 번호([HighIntSciUnit.arts]).
  final int art;

  /// 왼쪽 그림 아래 한 줄 캡션(20자 이하).
  final String caption;

  /// 원리·공식 카드(오른쪽 말풍선 아래). 일상 장면 스텝 뒤에만 나온다.
  final String? formula;

  String get spokenText => lines.join(' ');
}

/// 고1 전국연합학력평가 · 모의고사 빈출 유형.
enum HighIntSciProblemKind {
  concept('개념 확인'),
  trap('개념 함정'),
  calc('계산'),
  graph('그래프 해석'),
  table('표 해석'),
  variable('실험 변인 통제'),
  compare('자료 비교'),
  combo('ㄱ·ㄴ·ㄷ 합답형');

  const HighIntSciProblemKind(this.label);
  final String label;
}

class HighIntSciTable {
  const HighIntSciTable({required this.headers, required this.rows, this.title = ''});

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

class HighIntSciSeries {
  const HighIntSciSeries(this.name, this.xs, this.ys);

  final String name;
  final List<double> xs;
  final List<double> ys;
}

/// 꺾은선 그래프 자료(점과 축만 그린다 — 답 표시·보조선 없음).
class HighIntSciGraph {
  const HighIntSciGraph({required this.xLabel, required this.yLabel, required this.series, this.title = ''});

  final String title;
  final String xLabel;
  final String yLabel;
  final List<HighIntSciSeries> series;
}

class HighIntSciProblem {
  const HighIntSciProblem({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explain,
    this.table,
    this.graph,
    this.statements = const [],
  });

  final String id;
  final HighIntSciProblemKind kind;
  final String prompt;

  /// ①~⑤ 보기. 실수 보기는 오름차순, 합답형은 고정 순서(ㄱ → ㄴ → ㄷ → ㄱ, ㄴ → ㄱ, ㄷ → ㄴ, ㄷ → ㄱ, ㄴ, ㄷ).
  final List<String> choices;

  /// 정답 번호(0~4).
  final int answer;
  final String explain;
  final HighIntSciTable? table;
  final HighIntSciGraph? graph;

  /// 합답형 <보기>의 ㄱ · ㄴ · ㄷ 글(글자 표시는 화면이 붙인다). 합답형이 아니면 빈 목록.
  final List<String> statements;

  String get correctText => choices[answer];
}

class HighIntSciSet {
  const HighIntSciSet({required this.title, required this.subtitle, required this.problems});

  final String title;
  final String subtitle;
  final List<HighIntSciProblem> problems;
}

// ───────────────────────── 인터랙션 게임 ─────────────────────────

/// 실험실 게임의 계산 모델(파이썬 검수 `lab_output`과 같은 식).
enum HighIntSciLabModel {
  /// 충격량: 평균 힘 = m·Δv ÷ 충돌 시간
  impulse,

  /// 중화: 넣은 OH⁻ 수 = 염기 부피 × 1 mL당 OH⁻ 수
  neutral,

  /// 전력 수송: 손실 전력 = (송전 전력 ÷ 송전 전압)² × 저항
  transmit,

  /// 변압기: 2차 전압 = 1차 전압 × 2차 감은 수 ÷ 1차 감은 수
  transformer;

  double compute(Map<String, double> p, double x) => switch (this) {
        HighIntSciLabModel.impulse => p['mass']! * p['dv']! / x,
        HighIntSciLabModel.neutral => x * p['ohPerMl']!,
        HighIntSciLabModel.transmit => (p['power']! / x) * (p['power']! / x) * p['r']!,
        HighIntSciLabModel.transformer => p['v1']! * x / p['n1']!,
      };
}

class HighIntSciLabRound {
  const HighIntSciLabRound({required this.params, required this.target, required this.answer, required this.prompt});

  final Map<String, double> params;
  final double target;
  final double answer;
  final String prompt;
}

class HighIntSciSortItem {
  const HighIntSciSortItem(this.text, this.bin);

  final String text;
  final int bin;
}

sealed class HighIntSciGame {
  const HighIntSciGame({required this.id, required this.title, required this.intro});

  final String id;
  final String title;
  final String intro;

  /// 화면에 보일 게임 종류 이름.
  String get kindLabel;
}

class HighIntSciLabGame extends HighIntSciGame {
  const HighIntSciLabGame({
    required super.id,
    required super.title,
    required super.intro,
    required this.model,
    required this.inputLabel,
    required this.inputUnit,
    required this.outputLabel,
    required this.outputUnit,
    required this.values,
    required this.rounds,
  });

  final HighIntSciLabModel model;
  final String inputLabel;
  final String inputUnit;
  final String outputLabel;
  final String outputUnit;
  final List<double> values;
  final List<HighIntSciLabRound> rounds;

  @override
  String get kindLabel => '실험실';
}

class HighIntSciSortGame extends HighIntSciGame {
  const HighIntSciSortGame({required super.id, required super.title, required super.intro, required this.bins, required this.items});

  final List<String> bins;
  final List<HighIntSciSortItem> items;

  @override
  String get kindLabel => '분류';
}

class HighIntSciMatchGame extends HighIntSciGame {
  const HighIntSciMatchGame({required super.id, required super.title, required super.intro, required this.pairs});

  final List<(String, String)> pairs;

  @override
  String get kindLabel => '짝 맞추기';
}

class HighIntSciOrderGame extends HighIntSciGame {
  const HighIntSciOrderGame({required super.id, required super.title, required super.intro, required this.items, this.hint = ''});

  /// 정답 순서.
  final List<String> items;
  final String hint;

  @override
  String get kindLabel => '순서 맞추기';
}

// ───────────────────────── 단원·학년 ─────────────────────────

class HighIntSciUnit {
  const HighIntSciUnit({
    required this.id,
    required this.grade,
    required this.number,
    required this.code,
    required this.title,
    required this.accent,
    required this.arts,
    required this.summary,
    required this.steps,
    required this.sets,
    required this.game,
  });

  /// `high_is_c<과목>_u<NN>` — 진도 키 접두로도 쓴다.
  final String id;

  /// 과목(1 = 통합과학1, 2 = 통합과학2).
  final int grade;
  final int number;

  /// `통과1-01`.
  final String code;
  final String title;
  final int accent;

  /// 실제 WebP 그림 경로(첫 장이 표지).
  final List<String> arts;
  final String summary;
  final List<HighIntSciStep> steps;
  final List<HighIntSciSet> sets;
  final HighIntSciGame game;

  String get cover => arts.first;

  /// 공용 템플릿 배치용 학년(통합과학은 고1 = 10).
  int get schoolGrade => 10;
}

class HighIntSciGrade {
  const HighIntSciGrade({required this.grade, required this.title, required this.subtitle, required this.units});

  final int grade;
  final String title;
  final String subtitle;
  final List<HighIntSciUnit> units;
}

// ───────────────────────── 보기 순서 규칙 ─────────────────────────

final RegExp _numChoice = RegExp(r'^([−-]?\d+(?:\.\d+)?)(?:/(\d+))?\s*([^0-9]*)$');

/// 보기 글의 (값, 단위). 수가 아니거나 단위에 숫자가 섞이면 null.
(double, String)? highIntSciChoiceValue(String s) {
  final m = _numChoice.firstMatch(s.trim());
  if (m == null) return null;
  var v = double.parse(m.group(1)!.replaceAll('−', '-'));
  if (m.group(2) != null) v = v / int.parse(m.group(2)!);
  return (v, m.group(3)!.trim());
}

/// 보기가 모두 같은 단위의 실수면 그 값들, 아니면 null.
List<double>? highIntSciNumericChoices(List<String> choices) {
  final out = <double>[];
  String? unit;
  for (final c in choices) {
    final v = highIntSciChoiceValue(c);
    if (v == null) return null;
    if (unit != null && unit != v.$2) return null;
    unit = v.$2;
    out.add(v.$1);
  }
  return out;
}
