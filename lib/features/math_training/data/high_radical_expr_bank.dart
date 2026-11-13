import 'dart:math';

import 'package:morpheusmath/features/math_training/data/middle_abs_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// H-FN-12 무리식의 뜻 — 개념연산문제 B.
///
/// 세 가지 큰 유형(무리식 알아보기 · 실수가 되는 x의 범위 · 값 구하기와 근호 벗기기)을
/// 고를 수 있고, 유형을 고르지 않으면 세 유형 전체(전체 테스트)가 나온다.
/// 수는 모두 깔끔하게 떨어지도록 만들며(완전제곱수·작은 정수), 표기는 앱 수식 위젯이
/// 그리는 평문(√(x+1), (x+1)/(x−2), x²)만 쓴다.
class HighRadicalExprBank {
  const HighRadicalExprBank._();

  static const String levelId = 'H-FN-12';
  static const String typeIdentify = 'rad_identify';
  static const String typeDomain = 'rad_domain';
  static const String typeValue = 'rad_value';
  static const List<String> allTypeIds = [typeIdentify, typeDomain, typeValue];

  static List<String> selectedTypeIds(String? typeId) {
    if (typeId == null || typeId.trim().isEmpty) return allTypeIds;
    final wanted = typeId.split(',').map((s) => s.trim()).toSet();
    final picked = [
      for (final id in allTypeIds)
        if (wanted.contains(id)) id,
    ];
    return picked.isEmpty ? allTypeIds : picked;
  }

  /// [count]개의 서로 다른 문제. 유형을 번갈아 가며 만든다.
  static List<MathProblem> round({
    required int count,
    String? typeId,
    Random? random,
  }) {
    final r = random ?? Random();
    final types = selectedTypeIds(typeId);
    final out = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard++ < count * 60) {
      final p = one(out.length, r, types);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return _balanceSlots(out, r);
  }

  /// 객관식 정답 번호가 한 회차에서 쏠리지 않도록 정답 보기와 그 자리 보기를 맞바꾼다.
  static List<MathProblem> _balanceSlots(List<MathProblem> ps, Random r) {
    final bag = <int>[];
    final res = <MathProblem>[];
    for (final p in ps) {
      final lines = p.question.split('\n');
      final isMc =
          lines.length >= 4 &&
          [for (var i = 0; i < 4; i++) lines[lines.length - 4 + i]]
              .asMap()
              .entries
              .every((e) => e.value.startsWith('${e.key + 1}. '));
      final cur = int.tryParse(p.answer);
      if (!isMc || cur == null || cur < 1 || cur > 4) {
        res.add(p);
        continue;
      }
      if (bag.isEmpty) bag.addAll([0, 1, 2, 3]..shuffle(r));
      final target = bag.removeLast();
      final first = lines.length - 4;
      final texts = [
        for (var i = 0; i < 4; i++) lines[first + i].substring('${i + 1}. '.length),
      ];
      final from = cur - 1;
      final tmp = texts[from];
      texts[from] = texts[target];
      texts[target] = tmp;
      final rebuilt = [
        ...lines.sublist(0, first),
        for (var i = 0; i < 4; i++) '${i + 1}. ${texts[i]}',
      ].join('\n');
      res.add(
        MathProblem(
          question: rebuilt,
          answer: '${target + 1}',
          explanation: p.explanation,
          hint: p.hint,
          horizontalLayout: p.horizontalLayout,
          multipleChoiceGridLayout: p.multipleChoiceGridLayout,
        ),
      );
    }
    return res;
  }

  /// [index] 번째 문제. 유형 = types[index % n], 같은 유형 안에서는 만드는 방식을 돌려 쓴다.
  static MathProblem? one(int index, Random r, List<String> types) {
    final type = types[index % types.length];
    final slot = index ~/ types.length;
    final variant = slot ~/ 6;
    switch (type) {
      case typeIdentify:
        final b = <MathProblem? Function()>[
          () => pickIrrational(r, variant),
          () => pickNotIrrational(r, variant),
          () => countByKind(r, askIrrational: true),
          () => countByKind(r, askIrrational: false),
          () => describeForm(r, variant),
          () => pickIrrational(r, variant + 1),
        ];
        return b[slot % b.length]();
      case typeDomain:
        final b = <MathProblem? Function()>[
          () => rangeChoice(r, minus: true),
          () => rangeChoice(r, minus: false),
          () => smallestInteger(r),
          () => countIntegers(r),
          () => notRealValue(r),
          () => conditionChoice(r),
        ];
        return b[slot % b.length]();
      default:
        final b = <MathProblem? Function()>[
          () => single(r),
          () => twoRadicals(r),
          () => sameValueChoice(r),
          () => squareRootSign(r, variant),
          () => evaluateMix(r),
          () => rootFactChoice(r),
        ];
        return b[slot % b.length]();
    }
  }

  // ── 공통 ──────────────────────────────────────────────

  static String d(int n) => n < 0 ? '−${-n}' : '$n';

  /// 이에요/예요(받침 규칙은 [MiddleAbsProblemGenerator.ieyo]와 같다).
  static String ieyo(String s) => MiddleAbsProblemGenerator.ieyo(s);

  /// 수를 읽을 때 마지막 소리에 받침이 있는가(영·일·삼·육·칠·팔).
  static bool _batchim(int n) => const {0, 1, 3, 6, 7, 8}.contains(n.abs() % 10);

  /// 을/를
  static String eul(int n) => _batchim(n) ? '을' : '를';

  /// 은/는
  static String eun(int n) => _batchim(n) ? '은' : '는';

  /// 이/가
  static String iga(int n) => _batchim(n) ? '이' : '가';

  /// 과/와
  static String gwa(int n) => _batchim(n) ? '과' : '와';

  /// 으로/로 (일·칠·팔은 ㄹ 받침이라 '로')
  static String euro(int n) {
    final m = n.abs() % 10;
    return (m == 1 || m == 7 || m == 8 || !_batchim(n)) ? '로' : '으로';
  }

  static T pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

  static int between(Random r, int lo, int hi) => lo + r.nextInt(hi - lo + 1);

  /// 근호 안에 문자가 있는 식(무리식) 후보.
  static List<String> irrationalPool(Random r) {
    final p = between(r, 1, 6);
    final q = between(r, 1, 6);
    final a = between(r, 2, 5);
    return [
      '√(x+$p)',
      '√(x−$q)',
      '√(${a}x)',
      '$a√(x−$p)',
      '√($q−x)',
      '√(x)',
      '$a√(x+$q)',
      '√(x²+$p)',
    ];
  }

  /// 무리식이 아닌 식(근호가 없거나, 근호 안이 숫자뿐인 식) 후보.
  static List<String> notIrrationalPool(Random r) {
    final p = between(r, 1, 6);
    final q = between(r, 1, 6);
    final a = between(r, 2, 5);
    final s = pick(r, [2, 3, 5, 6, 7]);
    return [
      '(x+$p)/($a)',
      'x²+√($s)',
      '√($s)x',
      '(x+$p)/(x−${p + q})',
      'x²−$q',
      '√($s)+x',
      '${a}x+√($s)',
      '(x²−$p)/(x+$q)',
      '($a)/(x)',
    ];
  }

  static MathProblem? _choice({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
    String? hint,
  }) => MiddleAbsProblemGenerator.fourChoice(
    stem: stem,
    correct: correct,
    distractors: distractors,
    left: left,
    right: right,
    hint: hint,
  );

  static MathProblem _short({
    required String question,
    required String answer,
    required String left,
    required String right,
    String? hint,
  }) => MathProblem(
    question: question,
    answer: answer,
    explanation: DualPaneText.encode(left, right, polish: false),
    horizontalLayout: true,
    hint: hint,
  );

  static MathProblem? _mc({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
    String? hint,
  }) {
    final p = _choice(
      stem: stem,
      correct: correct,
      distractors: distractors,
      left: left,
      right: right,
      hint: hint,
    );
    if (p == null) return null;
    return MathProblem(
      question: p.question,
      answer: p.answer,
      explanation: DualPaneText.encode(left, right, polish: false),
      hint: p.hint,
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
    );
  }

  // ── 유형 1. 무리식 알아보기 ────────────────────────────

  static MathProblem? pickIrrational(Random r, int variant) {
    final irr = irrationalPool(r)..shuffle(r);
    final non = notIrrationalPool(r)..shuffle(r);
    final correct = irr.first;
    return _mc(
      stem: variant.isEven ? '다음 중 무리식인 것은?' : '다음 보기 중 무리식인 것을 고르시오.',
      correct: correct,
      distractors: non.take(3).toList(),
      left: '정답 $correct\n근호 안에 문자가 있다',
      right:
          '무리식은 근호 안에 문자가 있는 식이에요. $correct에서는 근호 안에 x가 있으므로 무리식이에요. '
          '나머지는 근호가 없는 식이거나, 근호 안이 숫자뿐이어서 근호가 그냥 수(또는 계수)인 식이에요.',
      hint: '근호 안에 문자가 있는지 확인하세요.',
    );
  }

  static MathProblem? pickNotIrrational(Random r, int variant) {
    final irr = irrationalPool(r)..shuffle(r);
    final non = notIrrationalPool(r)..shuffle(r);
    final correct = non.first;
    return _mc(
      stem: variant.isEven ? '다음 중 무리식이 아닌 것은?' : '다음 보기 중 무리식이 아닌 것을 고르시오.',
      correct: correct,
      distractors: irr.take(3).toList(),
      left: '정답 $correct\n근호 안에 문자가 없다',
      right:
          '$correct에는 근호 안에 문자가 있는 부분이 없어요. 근호가 없거나, 근호 안이 숫자뿐이면 무리식이 아니에요. '
          '나머지 보기는 모두 근호 안에 문자 x가 있는 무리식이에요.',
      hint: '근호 안에 문자가 있으면 무리식이에요.',
    );
  }

  static MathProblem? countByKind(Random r, {required bool askIrrational}) {
    final k = between(r, 2, 4);
    final irr = irrationalPool(r).toSet().toList()..shuffle(r);
    final non = notIrrationalPool(r).toSet().toList()..shuffle(r);
    final items = [...irr.take(k), ...non.take(5 - k)];
    if (items.toSet().length != 5) return null;
    items.shuffle(r);
    const marks = ['①', '②', '③', '④', '⑤'];
    final shown = [for (var i = 0; i < 5; i++) '${marks[i]} ${items[i]}'];
    final irrIdx = [
      for (var i = 0; i < 5; i++)
        if (irr.take(k).contains(items[i])) marks[i],
    ];
    final nonIdx = [
      for (var i = 0; i < 5; i++)
        if (!irr.take(k).contains(items[i])) marks[i],
    ];
    final ans = askIrrational ? k : 5 - k;
    final which = askIrrational ? irrIdx : nonIdx;
    return _short(
      question:
          askIrrational
          ? '다음 다섯 식 중 무리식은 모두 몇 개인지 구하시오.\n${shown.join('\n')}'
          : '다음 다섯 식 중 유리식(다항식 포함)은 모두 몇 개인지 구하시오.\n${shown.join('\n')}',
      answer: '$ans',
      left: '정답 $ans개\n${which.join(' ')}',
      right: askIrrational
          ? '근호 안에 문자가 있는 식을 하나씩 찾아요. 무리식은 ${irrIdx.join(', ')}${ieyo(irrIdx.last)}. 모두 $k개예요. '
                '나머지는 근호가 없거나 근호 안이 숫자뿐이에요.'
          : '무리식이 아닌 식을 세면 돼요. 근호 안에 문자가 있는 무리식은 ${irrIdx.join(', ')}${ieyo(irrIdx.last)}($k개). '
                '무리식이 아닌 식은 ${nonIdx.join(', ')}${ieyo(nonIdx.last)}. 따라서 유리식(다항식 포함)은 $ans개예요.',
      hint: '근호 안에 문자가 있는지 하나씩 확인하세요.',
    );
  }

  static MathProblem? describeForm(Random r, int variant) {
    final s = pick(r, [2, 3, 5, 7]);
    final a = between(r, 2, 5);
    if (variant.isEven) {
      return _mc(
        stem: '√($s)x에 대한 설명으로 옳은 것은?',
        correct: 'x의 일차식이며 무리식이 아니다.',
        distractors: [
          '근호 안에 x가 있으므로 무리식이다.',
          '분모에 x가 있으므로 무리식이다.',
          'x의 값에 따라 무리식이 되기도 한다.',
        ],
        left: '정답 x의 일차식이며 무리식이 아니다.\n√($s)${eun(s)} x에 곱해진 계수',
        right:
            '근호 안은 숫자 $s뿐이고 x는 근호 밖에 있어요. √($s)${eun(s)} x에 곱해진 계수이므로 '
            '√($s)x는 x의 일차식이며 무리식이 아니에요. 근호 안에 x가 있는 √(${s}x)와 구별해야 해요.',
        hint: '근호가 어디까지 덮는지 확인하세요.',
      );
    }
    return _mc(
      stem: '√(${a}x)에 대한 설명으로 옳은 것은?',
      correct: '근호 안에 x가 있으므로 무리식이다.',
      distractors: [
        'x의 일차식이므로 무리식이 아니다.',
        '근호 안이 숫자뿐이므로 무리식이 아니다.',
        '분모에 x가 있으므로 유리식이다.',
      ],
      left: '정답 근호 안에 x가 있으므로 무리식이다.\n√(${a}x)와 √($a)x는 다른 식',
      right:
          '√(${a}x)는 근호가 ${a}x 전체를 덮고 있어서 근호 안에 문자 x가 있어요. 그래서 무리식이에요. '
          '근호 밖에 x가 있는 √($a)x는 일차식이어서 달라요.',
      hint: '근호 안에 x가 있는지 확인하세요.',
    );
  }

  // ── 유형 2. 실수가 되는 x의 범위 ──────────────────────

  static MathProblem? rangeChoice(Random r, {required bool minus}) {
    final p = between(r, 1, 9);
    final a = pick(r, [1, 1, 2, 3, 4]);
    final coef = a == 1 ? '' : '$a';
    final expr = minus ? '$coef√(x−$p)' : '$coef√(x+$p)';
    final b = minus ? p : -p;
    final inside = minus ? 'x−$p≥0' : 'x+$p≥0';
    final correct = 'x≥${d(b)}';
    return _mc(
      stem: '$expr의 값이 실수가 되도록 하는 x의 값의 범위는?',
      correct: correct,
      distractors: ['x≤${d(b)}', 'x>${d(b)}', 'x≥${d(-b)}'],
      left: '정답 $correct\n$inside',
      right:
          '근호 안이 0 이상이어야 하므로 $inside${ieyo(inside)}. '
          '${minus ? '양변에 $p${eul(p)} 더하면' : '양변에서 $p${eul(p)} 빼면'} $correct${ieyo(correct)}. '
          'x=${d(b)}일 때 근호 안이 0이어서 값이 있으므로 등호가 포함돼요.'
          '${a == 1 ? '' : ' 근호 밖의 $a${eun(a)} 범위에 영향을 주지 않아요.'}',
      hint: '근호 안 ≥ 0',
    );
  }

  static MathProblem? smallestInteger(Random r) {
    final p = between(r, 1, 8);
    final minus = r.nextBool();
    final lowest = minus ? p : -p;
    final expr = minus ? '√(x−$p)' : '√(x+$p)';
    return _short(
      question: '$expr의 값이 실수가 되도록 하는 정수 x 중에서 가장 작은 값을 구하시오.',
      answer: '$lowest',
      left: '정답 ${d(lowest)}\n${minus ? 'x−$p≥0' : 'x+$p≥0'}, x≥${d(lowest)}',
      right:
          '근호 안이 0 이상이어야 하므로 ${minus ? 'x−$p≥0' : 'x+$p≥0'}, 곧 x≥${d(lowest)}${ieyo(d(lowest))}. '
          '이 범위의 정수 중 가장 작은 값은 ${d(lowest)}${ieyo(d(lowest))}. x=${d(lowest)}일 때 근호 안이 0이어서 값이 있으므로 포함돼요.',
      hint: '먼저 x의 범위를 구하세요.',
    );
  }

  static MathProblem? countIntegers(Random r) {
    final a = between(r, 2, 5);
    final p = between(r, 1, 4);
    final m = p + between(r, 1, 3);
    final n = between(r, 2, 6);
    final count = n + p + 1;
    return _short(
      question:
          'y=$a√(x+$p)의 값이 실수가 되는 x 중에서, −$m 이상 $n 이하인 정수 x는 모두 몇 개인지 구하시오.',
      answer: '$count',
      left: '정답 $count개\nx≥−$p, −$p부터 $n까지',
      right:
          '근호 밖의 $a${eun(a)} 범위에 영향이 없으므로 근호 안만 봐요. x+$p≥0에서 x≥−$p${ieyo('$p')}. '
          '−$m 이상 $n 이하인 정수 중 x≥−$p인 것은 −$p부터 $n까지이므로 모두 $count개예요.',
      hint: '근호 밖의 수는 범위와 상관없어요.',
    );
  }

  static MathProblem? notRealValue(Random r) {
    final p = between(r, 2, 8);
    final bad = p - between(r, 1, 3);
    final good = [p, p + 1, p + 3];
    return _mc(
      stem: '다음 중 √(x−$p)의 값이 실수가 되지 않도록 하는 x의 값은?',
      correct: d(bad),
      distractors: [for (final g in good) d(g)],
      left: '정답 ${d(bad)}\n${d(bad)}−$p=${d(bad - p)}<0',
      right:
          'x=${d(bad)}${eul(bad)} 넣으면 근호 안이 ${d(bad)}−$p=${d(bad - p)}이므로 음수여서 값이 없어요. '
          '나머지 보기는 근호 안이 0 이상이라 실수 값이 있어요. 조건은 x≥$p${ieyo('$p')}.',
      hint: '근호 안이 음수가 되는 값을 찾으세요.',
    );
  }

  static MathProblem? conditionChoice(Random r) {
    final p = between(r, 1, 9);
    final minus = r.nextBool();
    final inner = minus ? 'x−$p' : 'x+$p';
    return _mc(
      stem: '√($inner)의 값이 실수가 되기 위한 조건은?',
      correct: '$inner≥0',
      distractors: ['$inner>0', '$inner≤0', '$inner≠0'],
      left: '정답 $inner≥0\n근호 안 ≥ 0',
      right:
          '근호 안이 0 이상이어야 하므로 $inner≥0이에요. $inner>0은 근호 안이 0인 경우를 빼먹었고, '
          '$inner≤0은 방향이 반대이며, $inner≠0은 음수인 경우까지 허용해요.',
      hint: '근호 안 ≥ 0',
    );
  }

  // ── 유형 3. 값 구하기와 근호 벗기기 ────────────────────

  static MathProblem? single(Random r) {
    final p = between(r, 1, 4);
    final t = between(r, 3, 9);
    final minus = r.nextBool();
    final x = minus ? t * t + p : t * t - p;
    final expr = minus ? '√(x−$p)' : '√(x+$p)';
    final inside = minus ? '$x−$p=${t * t}' : '$x+$p=${t * t}';
    return _short(
      question: 'x=$x일 때 $expr의 값을 구하시오.',
      answer: '$t',
      left: '정답 $t\n√(${t * t})=$t',
      right: 'x=$x${eul(x)} 넣으면 근호 안이 $inside이고 √(${t * t})=$t${ieyo('$t')}. 근호 안이 0 이상이므로 값이 있어요.',
      hint: '근호 안부터 계산하세요.',
    );
  }

  static MathProblem? twoRadicals(Random r) {
    for (var tries = 0; tries < 40; tries++) {
      final u = between(r, 2, 5);
      final v = between(r, 2, 7);
      final a = between(r, 1, 3);
      final x = u * u + a;
      final b = v * v - x;
      if (b < 1 || b > 9) continue;
      return _short(
        question: 'x=$x일 때 √(x−$a)+√(x+$b)의 값을 구하시오.',
        answer: '${u + v}',
        left: '정답 ${u + v}\n√(${u * u})+√(${v * v})=$u+$v',
        right:
            'x=$x${eul(x)} 넣으면 √($x−$a)+√($x+$b)=√(${u * u})+√(${v * v})${ieyo('${v * v}')}. '
            '√(${u * u})=$u, √(${v * v})=$v이므로 합은 $u+$v=${u + v}${ieyo('${u + v}')}.',
        hint: '각 근호 안을 먼저 계산하세요.',
      );
    }
    return null;
  }

  static MathProblem? sameValueChoice(Random r) {
    final k = between(r, 2, 9);
    final correct = '−√(${k * k})';
    return _mc(
      stem: '다음 중 값이 나머지 셋과 다른 것은?',
      correct: correct,
      distractors: ['√($k²)', '√((−$k)²)', '(√($k))²'],
      left: '정답 $correct\n−√(${k * k})=−$k',
      right:
          '√($k²)=√(${k * k})=$k, √((−$k)²)=√(${k * k})=$k, (√($k))²=$k${ieyo('$k')}. '
          '$correct에서는 근호의 값 $k 앞에 −가 붙으므로 값이 −$k${ieyo('$k')}. 그래서 이 보기만 값이 달라요.',
      hint: '근호의 값은 0 이상이에요.',
    );
  }

  static MathProblem? squareRootSign(Random r, int variant) {
    final v = variant.isEven ? 'x' : 'a';
    return _mc(
      stem: '$v<0일 때, √($v²)과 항상 같은 것은?',
      correct: '−$v',
      distractors: [v, '0', '$v²'],
      left: '정답 −$v\n√($v²)=|$v|=−$v',
      right:
          '√($v²)=|$v|이고 $v<0이면 |$v|=−$v${ieyo(v)}. 예를 들어 $v=−2이면 √(4)=2=−$v${ieyo(v)}. '
          '$v 자체는 음수이지만 √($v²)은 0 이상이므로 $v와 같지 않아요.',
      hint: '√(x²)=|x|',
    );
  }

  static MathProblem? evaluateMix(Random r) {
    for (var tries = 0; tries < 40; tries++) {
      final a = between(r, 2, 9);
      final b = between(r, 2, 9);
      final c = pick(r, [2, 3, 5, 6, 7, 10, 11]);
      final total = a + b - c;
      if (total < 1) continue;
      return _short(
        question: '√($a²)+√((−$b)²)−(√($c))²의 값을 구하시오.',
        answer: '$total',
        left: '정답 $total\n$a+$b−$c=$total',
        right:
            '√($a²)=$a, √((−$b)²)=√(${b * b})=$b, (√($c))²=$c${ieyo('$c')}. 따라서 $a+$b−$c=$total${ieyo('$total')}.',
        hint: '근호의 값은 0 이상이에요.',
      );
    }
    return null;
  }

  static MathProblem? rootFactChoice(Random r) {
    final k = between(r, 2, 9);
    final n = k * k;
    final correct = '√($n)=$k';
    return _mc(
      stem: '다음 중 옳은 것은?',
      correct: correct,
      distractors: ['√($n)=±$k', '√($n)=−$k', '√((−$k)²)=−$k'],
      left: '정답 $correct\n근호의 값은 0 이상',
      right:
          '근호의 값은 0 이상인 수 하나뿐이므로 √($n)=$k만 맞아요. '
          '√($n)=±$k${gwa(k)} √($n)=−$k${eun(k)} 값이 둘이거나 음수여서 틀리고, '
          '√((−$k)²)=√($n)=$k이므로 √((−$k)²)=−$k도 틀려요.',
      hint: '근호의 값은 0 이상이에요.',
    );
  }
}
