import 'dart:math';

import '../domain/math_problem.dart';
import '../domain/solution_hint_resolver.dart';

/// 추가 학습: 수평선 교점 → 중심을 지나지 않는 직선 → 한 점에서 만나는 조건.
const rationalSupplementIds = {'H-FN-49', 'H-FN-10', 'H-FN-50'};

MathProblem rationalSupplement(String level, int index, Random random) {
  const shifts = [(1, 2), (-2, 3), (3, -1), (-1, -2), (2, 1), (4, -3)];
  const pairs = [
    (2, 4),
    (-2, 3),
    (-4, -1),
    (1, 5),
    (3, 5),
    (-3, 2),
    (-5, -2),
    (-2, 4),
  ];
  final (p, q) = shifts[(index ~/ pairs.length) % shifts.length];
  final (u, v) = pairs[index % pairs.length];
  String n(int x) => '$x'.replaceAll('-', '−');
  String s(int x) => x == 0
      ? ''
      : x > 0
      ? ' + $x'
      : ' − ${-x}';
  final shifted = 'x${s(-p)}';
  String fn(int a) => '${n(a)}/($shifted)${s(q)}';

  late final String stem, answer, prompt, contrast, step, solution;
  late final List<String> wrong;
  switch (level) {
    case 'H-FN-49':
      final d = v > 0 ? 2 : -2;
      final a = d * u;
      final k = q + d;
      stem = '유리함수 y = ${fn(a)}의 그래프가 수평선 y = ${n(k)}와 만나는 점의 x좌표는?';
      answer = n(p + u);
      wrong = [
        for (final offset in [-2, -1, 1, 2]) n(p + u + offset),
      ];
      prompt = '점근선을 읽어 냈다면 한 걸음만 더! 수평선 위의 점은 y값이 모두 같은데, 그걸 식에 어떻게 넣을까?';
      contrast =
          '점근선 y = ${n(q)}는 그래프가 가까워지는 기준선이야. 문제의 y = ${n(k)}는 다른 선이므로, 점근선을 읽는 것만으로는 교점의 x좌표를 알 수 없어.';
      step =
          '두 식의 y값을 같게 놓고 ${n(q)}를 이항하면 ${n(a)}/($shifted) = ${n(d)}이야. x ≠ ${n(p)}에서 분모를 곱해 보자.';
      solution = '$shifted = ${n(u)}이므로 x = $answer. x ≠ ${n(p)}도 만족해.';
    case 'H-FN-10':
      final a = -u * v, b = -u - v;
      stem =
          '유리함수 y = ${fn(a)}와 직선 y = x${s(q - p + b)}는 서로 다른 두 점에서 만난다.\n한 교점의 x좌표가 ${n(p + u)}일 때, 다른 교점의 x좌표는?';
      answer = n(p + v);
      wrong = [
        for (final offset in [-2, -1, 1, 2]) n(p + v + offset),
      ];
      prompt = '중심을 지나는 직선에서는 교점의 x좌표를 중심 기준으로 뒤집었지? 이번 직선도 그래프의 중심을 지날까?';
      contrast =
          '직선에 x = ${n(p)}를 넣으면 y = ${n(q + b)}야. 그래프 중심의 y좌표 ${n(q)}와 달라. 따라서 이미 아는 교점을 중심 기준으로 뒤집어도 다른 교점을 찾을 수 없어.';
      final bt = b == 1
          ? ' + t'
          : b == -1
          ? ' − t'
          : '${s(b)}t';
      step = 't = $shifted로 놓고 식을 같게 두면, t ≠ 0에서 t²$bt${s(-a)} = 0이야.';
      solution =
          '두 근의 합은 ${n(-b)}이야. 한 근이 ${n(u)}이므로 나머지는 ${n(v)}. x = t${s(p)}이므로 다른 교점의 x좌표는 ${answer}야.';
    case 'H-FN-50':
      final t = u.abs() + 1;
      final a = -t * t;
      stem =
          '유리함수 y = ${fn(a)}와 직선 y = ($shifted)${s(q)} + b가 한 점에서만 만난다.\n실수 b의 값으로 가능한 것을 모두 고른 것은?';
      answer = '±${2 * t}';
      wrong = ['±$t', '±${2 * t - 1}', '±${2 * t + 1}', '±${2 * t + 2}'];
      prompt =
          '지난번에는 교점 하나를 이미 알고 있었지. 이번에는 좌표를 모르는데, 교점이 하나라는 말은 방정식으로 무슨 뜻일까?';
      contrast =
          '직선과 함수의 식을 같게 놓는 건 그대로야. 하지만 교점 하나를 미리 아는 게 아니어서 근의 합으로 다른 근을 바로 구할 수 없어. 대신 서로 다른 실근의 개수가 하나여야 한다는 조건을 쓰자.';
      step =
          't = $shifted, t ≠ 0으로 두면 t² + bt + ${-a} = 0. 상수항이 0이 아니므로 t = 0은 근이 아니야. 교점이 하나려면 중근 조건 D = 0을 쓰면 돼.';
      solution = 'D = b² − ${-4 * a} = 0이므로 b = $answer. 두 경우 모두 중근은 0이 아니야.';
    default:
      throw ArgumentError.value(level, 'level');
  }
  final choices = [answer, ...wrong]..shuffle(random);
  return MathProblem(
    question: [
      stem,
      '(답: 번호만 1~5)',
      for (var i = 0; i < choices.length; i++) '${i + 1}. ${choices[i]}',
    ].join('\n'),
    answer: '${choices.indexOf(answer) + 1}',
    hint: encodeHorongHint([prompt, contrast, step, solution]),
    explanation: '$step\n$solution',
    horizontalLayout: true,
    multipleChoiceGridLayout: true,
  );
}
