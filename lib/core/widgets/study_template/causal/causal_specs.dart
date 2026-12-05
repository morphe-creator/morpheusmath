/// 인과 장치(원인 사슬 · 예상 먼저 · 대비 · 만약 ~라면? · 원리 움직임) 공용 데이터.
///
/// 화면 코드 없이 데이터만 담는다. 어느 과목이든(사회 · 과학 · 역사) 이 데이터로
/// `causal_*.dart` 위젯과 [CausalLessonSpec] 재생기를 쓸 수 있다.
library;

/// 사슬 칸의 역할. 원인 → 과정 → 결과 순서로 색과 머리말이 정해진다.
enum CausalRole { cause, process, result }

String causalRoleName(CausalRole r) => switch (r) {
      CausalRole.cause => '원인',
      CausalRole.process => '과정',
      CausalRole.result => '결과',
    };

/// 사슬의 한 칸.
class CausalNode {
  const CausalNode(this.role, this.label, {this.detail, this.at});

  final CausalRole role;

  /// 칸에 크게 쓰는 짧은 말(12자 안팎).
  final String label;

  /// 칸을 누르면 아래에 보이는 한 줄 풀이.
  final String? detail;

  /// (선택) 몇 번째 설명 마디에서 나타날지. 0부터. null이면 순서대로 하나씩.
  final int? at;
}

/// 원인 → 과정 → 결과 사슬.
class CausalChainSpec {
  const CausalChainSpec({required this.title, required this.nodes});

  final String title;
  final List<CausalNode> nodes;

  /// 설명 마디 [part](0부터)까지 왔을 때 보일 칸 수. [parts]는 전체 설명 마디 수.
  ///
  /// 칸에 [CausalNode.at]이 있으면 그것을 따르고, 없으면 마디에 고르게 나눈다.
  int revealedAt(int part, int parts) {
    if (nodes.isEmpty) return 0;
    if (nodes.every((n) => n.at != null)) {
      return nodes.where((n) => n.at! <= part).length;
    }
    if (parts <= 0) return nodes.length;
    final p = (part + 1).clamp(0, parts);
    return ((p * nodes.length) / parts).ceil().clamp(0, nodes.length);
  }
}

/// 설명보다 먼저 묻는 예상 질문. 고르기 전에는 설명이 열리지 않는다.
class CausalPredictSpec {
  const CausalPredictSpec({
    required this.ask,
    required this.choices,
    required this.answer,
    required this.reactions,
    required this.right,
  });

  final String ask;
  final List<String> choices;
  final int answer;

  /// 보기마다 호롱이의 짧은 반응(정답 칸은 비워 둬도 된다). 길이는 [choices]와 같아야 한다(시험에서 확인).
  final List<String> reactions;

  /// 맞혔을 때 반응(이어서 설명으로 넘어간다).
  final String right;
}

/// 대비 카드 한쪽.
class CausalContrastSide {
  const CausalContrastSide({required this.title, required this.rows, this.example});

  final String title;

  /// (항목, 내용) — 두 쪽이 같은 항목 순서를 쓴다.
  final List<(String, String)> rows;
  final String? example;
}

/// 헷갈리는 두 개념을 같은 상황에서 나란히 보는 카드.
class CausalContrastSpec {
  const CausalContrastSpec({required this.situation, required this.a, required this.b, this.punch});

  final String situation;
  final CausalContrastSide a;
  final CausalContrastSide b;

  /// 맨 아래 한 줄(구별 요령).
  final String? punch;
}

/// "만약 ~라면?" 조절 손잡이 하나. [toggle]이면 켜기/끄기(0 또는 1).
class CausalKnob {
  const CausalKnob({required this.label, this.min = 0, this.max = 1, this.divisions, this.initial = 0, this.unit = '', this.toggle = false});

  final String label;
  final double min;
  final double max;
  final int? divisions;
  final double initial;
  final String unit;
  final bool toggle;
}

/// 결과 막대 하나. [value]는 손잡이 값 목록으로 계산한다(0 ~ [max]).
class CausalGauge {
  const CausalGauge({required this.label, required this.value, required this.max, this.format});

  final String label;
  final double Function(List<double> v) value;
  final double max;
  final String Function(double v)? format;
}

/// "만약 ~라면?" 카드: 원인(손잡이)을 바꾸면 결과(막대)와 한 줄 풀이가 움직인다.
class CausalWhatIfSpec {
  const CausalWhatIfSpec({required this.title, required this.knobs, required this.gauges, required this.caption, this.note, this.goal});

  final String title;
  final List<CausalKnob> knobs;
  final List<CausalGauge> gauges;

  /// 지금 값에 맞는 한 줄 풀이(원인 → 결과).
  final String Function(List<double> v) caption;

  /// 카드 아래 작은 주의 문구(예: "경향을 보여 주는 그림이에요").
  final String? note;

  /// (선택) 목표 상태. 참이 되면 다음으로 넘어갈 수 있다(조작 → 질문 순서용).
  final bool Function(List<double> v)? goal;
}

/// 원리를 보여 주는 작은 움직임 종류.
enum CausalMotionKind {
  /// 두 판이 밀려와 부딪치고 지층이 휘어 산이 솟는다.
  plateCollision,

  /// 솟은 산이 오랜 비바람에 깎여 낮고 둥글어진다.
  erosion,
}

class CausalMotionSpec {
  const CausalMotionSpec({required this.kind, required this.caption, this.from = 0, this.to = 1, this.atReveal = 1});

  final CausalMotionKind kind;
  final String caption;

  /// 이 마디에서 움직일 구간(0 ~ 1). 마디가 바뀌면 [from]부터 [to]까지 움직인다.
  final double from;
  final double to;

  /// 사슬과 함께 쓸 때: 사슬 칸이 이만큼 보이면 이 움직임을 보여 준다(그 전에는 원래 그림).
  final int atReveal;
}

/// 사슬 칸 수 [revealed]에 맞는 움직임(가장 늦게 열린 것). 없으면 null.
CausalMotionSpec? causalMotionFor(List<CausalMotionSpec> motions, int revealed) {
  CausalMotionSpec? out;
  for (final m in motions) {
    if (revealed >= m.atReveal && (out == null || m.atReveal >= out.atReveal)) out = m;
  }
  return out;
}

/// 재생기의 한 마디 종류.
enum CausalBeatKind { talk, predict, interact, summary }

/// 재생기의 한 마디. 호롱이 말 + (선택) 왼쪽 무대의 장치.
class CausalBeat {
  const CausalBeat.talk(this.text, {this.tag, this.reveal, this.motion, this.contrast, this.whatIf, this.next})
      : kind = CausalBeatKind.talk,
        predict = null;

  /// 예상 먼저: [text]는 문제를 꺼내는 말, 보기는 [predict].
  const CausalBeat.predict(this.text, this.predict, {this.tag, this.motion, this.contrast, this.whatIf})
      : kind = CausalBeatKind.predict,
        reveal = null,
        next = null;

  /// 조작 먼저: [whatIf]의 목표를 이루면(또는 한 번 움직이면) 다음으로 넘어간다.
  const CausalBeat.interact(this.text, this.whatIf, {this.tag, this.reveal, this.next})
      : kind = CausalBeatKind.interact,
        predict = null,
        motion = null,
        contrast = null;

  const CausalBeat.summary(this.text, {this.tag, this.reveal, this.next})
      : kind = CausalBeatKind.summary,
        predict = null,
        motion = null,
        contrast = null,
        whatIf = null;

  final CausalBeatKind kind;
  final String text;
  final String? tag;

  /// 이 마디까지 보일 사슬 칸 수(null이면 앞 마디 그대로). 칸은 한 번 보이면 블록 끝까지 남는다.
  final int? reveal;
  final CausalPredictSpec? predict;
  final CausalMotionSpec? motion;
  final CausalContrastSpec? contrast;
  final CausalWhatIfSpec? whatIf;

  /// 「다음」 단추 글(null이면 「다음」).
  final String? next;
}

/// 한 개념 블록: 사슬 하나 + 마디 목록.
class CausalBlock {
  const CausalBlock({required this.title, required this.beats, this.chain});

  final String title;
  final CausalChainSpec? chain;
  final List<CausalBeat> beats;
}

/// 한 단원 개념 구간.
class CausalLessonSpec {
  const CausalLessonSpec({required this.badge, required this.title, required this.blocks, this.accent = 0xFFE0703A});

  final String badge;
  final String title;
  final List<CausalBlock> blocks;
  final int accent;

  /// 호롱이 말 글자 수(공백 제외) — 분량 점검용.
  int get horongChars => [
        for (final b in blocks)
          for (final t in b.beats) t.text.replaceAll(RegExp(r'\s'), '').length,
      ].fold(0, (a, b) => a + b);
}

/// 긴 호롱이 말을 「다음」 마디로 나눈다. 문장 단위로 [maxLen]자 안팎씩 묶되,
/// "그래서 · 따라서 · 그러니까 · 그 결과 · 즉 · 이처럼 · 그러면"으로 시작하는 문장(결과 · 결론)과
/// 계산식(=)이 들어간 문장은 앞 문장과 떼지 않는다.
List<String> causalChunks(String text, {int maxLen = 110}) {
  final sentences = text.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  final glue = RegExp(r'^(그래서|따라서|그러니까|그러니|그 결과|결국|즉|이처럼|그러면|그러므로)');
  final out = <String>[];
  var cur = '';
  for (final s in sentences) {
    final mustJoin = cur.isNotEmpty && (glue.hasMatch(s) || s.contains('='));
    if (cur.isEmpty) {
      cur = s;
    } else if (mustJoin || cur.length + s.length + 1 <= maxLen) {
      cur = '$cur $s';
    } else {
      out.add(cur);
      cur = s;
    }
  }
  if (cur.isNotEmpty) out.add(cur);
  return out;
}
