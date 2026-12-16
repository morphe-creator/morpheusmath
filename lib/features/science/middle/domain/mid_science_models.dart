/// 중등 과학(중1~중3, 2022 개정) 새 학습소 모델.
///
/// 한 단원 = 호롱이 대화형 개념 스텝 + 연습 2세트(개념 다지기 · 내신 기출 도전, 각 5지선다 6문항)
/// + 단원 중간 인터랙션 게임 1개(실험실 · 분류 · 짝 맞추기 · 순서 맞추기).
/// 진도 키는 단원 id(`mid_sci_g1_u01` …)로 시작해 기존 `과학학습소`(힘·역학) 키와 겹치지 않는다.
library;

/// 호롱이 표정.
enum MidSciMood { hello, think, happy, wow, cheer, oops }

/// 대화 스텝 종류.
enum MidSciStepKind {
  /// 말 걸기·예측: 어떤 답을 골라도 그 답에 맞춘 반응 뒤 넘어간다.
  talk,

  /// 개념 확인: 정답을 고를 때까지 도움말을 주며 다시 고른다.
  check,

  /// 마무리: 연습 · 인터랙션으로 이어지는 단추.
  finale,
}

class MidSciReply {
  const MidSciReply(this.label, this.reaction, {this.mood = MidSciMood.happy, this.correct});

  final String label;
  final String reaction;
  final MidSciMood mood;

  /// [MidSciStepKind.check]에서만: true = 정답.
  final bool? correct;
}

class MidSciStep {
  const MidSciStep({
    required this.id,
    required this.kind,
    required this.lines,
    required this.caption,
    this.replies = const [],
    this.mood = MidSciMood.hello,
    this.art = 0,
    this.formula,
  });

  final String id;
  final MidSciStepKind kind;

  /// 호롱이 말(최대 3문장).
  final List<String> lines;
  final List<MidSciReply> replies;
  final MidSciMood mood;

  /// 왼쪽 그림 번호([MidSciUnit.arts]).
  final int art;

  /// 왼쪽 그림 아래 한 줄 캡션(20자 이하).
  final String caption;

  /// 원리·공식 카드(오른쪽 말풍선 아래). 일상 장면 스텝 뒤에만 나온다.
  final String? formula;

  String get spokenText => lines.join(' ');
}

/// 내신 기출 빈출 유형.
enum MidSciProblemKind {
  concept('개념 확인'),
  trap('개념 함정'),
  calc('계산'),
  graph('그래프 해석'),
  table('표 해석'),
  variable('실험 변인 통제'),
  compare('자료 비교');

  const MidSciProblemKind(this.label);
  final String label;
}

class MidSciTable {
  const MidSciTable({required this.headers, required this.rows, this.title = ''});

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

class MidSciSeries {
  const MidSciSeries(this.name, this.xs, this.ys);

  final String name;
  final List<double> xs;
  final List<double> ys;
}

/// 꺾은선 그래프 자료(점과 축만 그린다 — 답 표시·보조선 없음).
class MidSciGraph {
  const MidSciGraph({required this.xLabel, required this.yLabel, required this.series, this.title = ''});

  final String title;
  final String xLabel;
  final String yLabel;
  final List<MidSciSeries> series;
}

class MidSciProblem {
  const MidSciProblem({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explain,
    this.table,
    this.graph,
  });

  final String id;
  final MidSciProblemKind kind;
  final String prompt;

  /// ①~⑤ 보기. 실수 보기는 오름차순.
  final List<String> choices;

  /// 정답 번호(0~4).
  final int answer;
  final String explain;
  final MidSciTable? table;
  final MidSciGraph? graph;

  String get correctText => choices[answer];
}

class MidSciSet {
  const MidSciSet({required this.title, required this.subtitle, required this.problems});

  final String title;
  final String subtitle;
  final List<MidSciProblem> problems;
}

// ───────────────────────── 인터랙션 게임 ─────────────────────────

/// 실험실 게임의 계산 모델(파이썬 검수 `lab_output`과 같은 식).
enum MidSciLabModel {
  /// 열평형: (m₁T₁ + m₂T₂) ÷ (m₁ + m₂)
  mix,

  /// 용수철: 늘어난 길이 = (cm/N) × 무게
  spring,

  /// 보일 법칙: V₂ = P₁V₁ ÷ P₂
  boyle,

  /// 옴의 법칙: I = V ÷ R
  ohm,

  /// 일정 성분비: 산화물 = 금속 × (금속 + 산소) ÷ 금속
  oxide,

  /// 낙하: 운동 에너지 = 9.8 × m × h
  drop;

  double compute(Map<String, double> p, double x) => switch (this) {
        MidSciLabModel.mix => (p['hotMass']! * p['hotT']! + x * p['coldT']!) / (p['hotMass']! + x),
        MidSciLabModel.spring => p['cmPerN']! * x,
        MidSciLabModel.boyle => p['p1']! * p['v1']! / x,
        MidSciLabModel.ohm => p['volt']! / x,
        MidSciLabModel.oxide => x * (p['metal']! + p['oxygen']!) / p['metal']!,
        MidSciLabModel.drop => 9.8 * p['mass']! * x,
      };
}

class MidSciLabRound {
  const MidSciLabRound({required this.params, required this.target, required this.answer, required this.prompt});

  final Map<String, double> params;
  final double target;
  final double answer;
  final String prompt;
}

class MidSciSortItem {
  const MidSciSortItem(this.text, this.bin);

  final String text;
  final int bin;
}

sealed class MidSciGame {
  const MidSciGame({required this.id, required this.title, required this.intro});

  final String id;
  final String title;
  final String intro;

  /// 화면에 보일 게임 종류 이름.
  String get kindLabel;
}

class MidSciLabGame extends MidSciGame {
  const MidSciLabGame({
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

  final MidSciLabModel model;
  final String inputLabel;
  final String inputUnit;
  final String outputLabel;
  final String outputUnit;
  final List<double> values;
  final List<MidSciLabRound> rounds;

  @override
  String get kindLabel => '실험실';
}

class MidSciSortGame extends MidSciGame {
  const MidSciSortGame({required super.id, required super.title, required super.intro, required this.bins, required this.items});

  final List<String> bins;
  final List<MidSciSortItem> items;

  @override
  String get kindLabel => '분류';
}

class MidSciMatchGame extends MidSciGame {
  const MidSciMatchGame({required super.id, required super.title, required super.intro, required this.pairs});

  final List<(String, String)> pairs;

  @override
  String get kindLabel => '짝 맞추기';
}

class MidSciOrderGame extends MidSciGame {
  const MidSciOrderGame({required super.id, required super.title, required super.intro, required this.items, this.hint = ''});

  /// 정답 순서.
  final List<String> items;
  final String hint;

  @override
  String get kindLabel => '순서 맞추기';
}

// ───────────────────────── 단원·학년 ─────────────────────────

class MidSciUnit {
  const MidSciUnit({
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

  /// `mid_sci_g<학년>_u<NN>` — 진도 키 접두로도 쓴다.
  final String id;

  /// 중학교 학년(1~3).
  final int grade;
  final int number;

  /// `중과1-01`.
  final String code;
  final String title;
  final int accent;

  /// 실제 WebP 그림 경로(첫 장이 표지).
  final List<String> arts;
  final String summary;
  final List<MidSciStep> steps;
  final List<MidSciSet> sets;
  final MidSciGame game;

  String get cover => arts.first;

  /// 공용 템플릿 배치용 학년(중1 = 7).
  int get schoolGrade => grade + 6;
}

class MidSciGrade {
  const MidSciGrade({required this.grade, required this.title, required this.subtitle, required this.units});

  final int grade;
  final String title;
  final String subtitle;
  final List<MidSciUnit> units;
}

// ───────────────────────── 보기 순서 규칙 ─────────────────────────

final RegExp _numChoice = RegExp(r'^([−-]?\d+(?:\.\d+)?)(?:/(\d+))?\s*([^0-9]*)$');

/// 보기 글의 (값, 단위). 수가 아니거나 단위에 숫자가 섞이면 null.
(double, String)? midSciChoiceValue(String s) {
  final m = _numChoice.firstMatch(s.trim());
  if (m == null) return null;
  var v = double.parse(m.group(1)!.replaceAll('−', '-'));
  if (m.group(2) != null) v = v / int.parse(m.group(2)!);
  return (v, m.group(3)!.trim());
}

/// 보기가 모두 같은 단위의 실수면 그 값들, 아니면 null.
List<double>? midSciNumericChoices(List<String> choices) {
  final out = <double>[];
  String? unit;
  for (final c in choices) {
    final v = midSciChoiceValue(c);
    if (v == null) return null;
    if (unit != null && unit != v.$2) return null;
    unit = v.$2;
    out.add(v.$1);
  }
  return out;
}
