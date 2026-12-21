/// 초등 문항 생성 공통 도구: 보기 만들기, 식 고르기, 생활 장면 문장제.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 화면에 쓰는 빼기 기호(−, U+2212).
const String kMinus = '−';

int rnd(Random r, int lo, int hi) => lo + r.nextInt(hi - lo + 1);

T pick<T>(Random r, List<T> items) => items[r.nextInt(items.length)];

String plus(int a, int b) => '$a + $b';
String minus(int a, int b) => '$a $kMinus $b';

/// 정답이 들어간, 겹치지 않는 보기 목록(섞음).
/// [padComputed] 이면 부족한 칸을 계산 오답으로 채운다(중등 5지선다).
List<String> choicesWith(Random r, String correct, Iterable<String> others,
    {int count = 3, bool padComputed = false}) {
  final out = <String>[correct];
  void add(String o) {
    if (out.length >= count || o.isEmpty || out.contains(o)) return;
    if (midChoicesEquivalent(correct, o)) return;
    if (out.any((e) => e != correct && midChoicesEquivalent(e, o))) return;
    out.add(o);
  }

  for (final o in others) {
    add(o);
  }
  if (padComputed && out.length < count && !midIsJudgmentChoice(correct)) {
    for (final o in midComputedDistractors(correct)) {
      add(o);
      if (out.length >= count) break;
    }
  }
  out.shuffle(r);
  return out;
}

/// 예/아니요·대소 비교처럼 보기 내용을 지어 넣으면 안 되는 답.
bool midIsJudgmentChoice(String s) {
  const words = {
    '예', '아니요', 'O', 'X', '양수', '음수', '유리수', '무리수', '유한소수', '무한소수',
    '평행하다', '평행하지 않다', '만들 수 있다', '만들 수 없다', '합동이다', '합동이라고 할 수 없다',
    '직각삼각형이다', '직각삼각형이 아니다', '평행사변형이다', '평행사변형이라고 할 수 없다',
    '중앙값', '평균', '1반', '2반', '예각삼각형', '둔각삼각형', '직각삼각형',
    '양의 상관관계', '음의 상관관계', '상관관계가 없다', '직사각형', '마름모', '정사각형',
  };
  final t = s.trim();
  if (words.contains(t)) return true;
  if (t.startsWith('∠') && (t.contains('90') || t.contains('직각'))) return true;
  // 한글만 있고 수식이 없으면 판단형으로 본다.
  final hasMath = RegExp(r'[0-9π√^={}/⁄+\-−×÷]').hasMatch(t);
  final onlyWords = RegExp(r'^[가-힣A-Za-z()△□\s·.,?]+$').hasMatch(t);
  return !hasMath && onlyWords && t.length >= 2;
}

/// 두 보기가 같은 값이면 true. 해석할 수 없으면 글자가 같을 때만 true.
bool midChoicesEquivalent(String a, String b) {
  if (a == b) return true;
  final x = midParseChoiceValue(a);
  final y = midParseChoiceValue(b);
  if (x == null || y == null) return false;
  return (x - y).abs() < 1e-9;
}

double? midParseChoiceValue(String raw) {
  var t = raw.trim().replaceAll('−', '-').replaceAll(' ', '').replaceAll('⁄', '/');
  t = t.replaceAll(RegExp(r'(cm²|cm|°|개|각형)$'), '');
  var mul = 1.0;
  if (t.endsWith('π')) {
    mul = pi;
    t = t.substring(0, t.length - 1);
    if (t.isEmpty || t == '-') t = '${t}1';
  }
  final stacked = RegExp(r'^\{√\{(\d+)\}/(\d+)\}$').firstMatch(t);
  if (stacked != null) return sqrt(int.parse(stacked[1]!)) / int.parse(stacked[2]!) * mul;
  if (t.startsWith('{') && t.endsWith('}') && !t.substring(1, t.length - 1).contains('{')) {
    t = t.substring(1, t.length - 1);
  }
  if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(t)) return double.parse(t) * mul;
  final fr = RegExp(r'^-?(-?\d+)/(\d+)$').firstMatch(t);
  if (fr != null) return int.parse(fr[1]!) / int.parse(fr[2]!) * mul;
  final rt = RegExp(r'^(-?)(\d*)√\{(\d+)\}$').firstMatch(t);
  if (rt != null) {
    final sign = rt[1] == '-' ? -1 : 1;
    final c = rt[2]!.isEmpty ? 1 : int.parse(rt[2]!);
    return sign * c * sqrt(int.parse(rt[3]!)) * mul;
  }
  return null;
}

String _midSigned(int n) => n < 0 ? '$kMinus${n.abs()}' : '$n';

/// 전형적 실수를 계산해 만든 오답 후보(정답과 같지 않음).
List<String> midComputedDistractors(String correct) {
  final out = <String>[];
  void add(String s) {
    if (s.isEmpty || s == correct || out.contains(s) || midChoicesEquivalent(correct, s)) return;
    out.add(s);
  }

  final norm = correct.trim().replaceAll('−', '-');
  // A ± answer represents a pair, not a signed scalar. Never prefix − to it.
  if (norm.startsWith('±')) {
    final magnitude = norm.substring(1).trim();
    final value = midParseChoiceValue(magnitude);
    if (value == null || value <= 0 || !value.isFinite) return out;
    add(magnitude);
    add('$kMinus$magnitude');

    final pairValues = <double>[value];
    void addPair(String candidate) {
      final v = midParseChoiceValue(candidate);
      if (v == null || v <= 0 || pairValues.any((x) => (x - v).abs() < 1e-9)) {
        return;
      }
      pairValues.add(v);
      add('±$candidate');
    }

    final root = RegExp(r'^√\{(\d+)\}$').firstMatch(magnitude);
    if (root != null) {
      final radicand = int.parse(root[1]!);
      addPair('$radicand');
      addPair('√{${radicand + 1}}');
      addPair('√{${radicand + 2}}');
    } else {
      final integer = int.tryParse(magnitude);
      if (integer != null) {
        addPair('${integer + 1}');
        addPair('${integer - 1}');
        addPair('${integer + 2}');
      }
    }
    return out;
  }

  // integers
  final n = int.tryParse(norm);
  if (n != null) {
    add(_midSigned(-n));
    add(_midSigned(n + 1));
    add(_midSigned(n - 1));
    add(_midSigned(n + 2));
    add(_midSigned(2 * n));
    if (n != 0 && n.abs() % 2 == 0) add(_midSigned(n ~/ 2));
    if (n.abs() > 1) add(_midSigned(n + 10));
    add(_midSigned(n - 2));
    if (n.abs() < 20 && n != 0) add(_midSigned(n * n));
    return out;
  }
  // fractions n/d or {n/d}
  final fr = RegExp(r'^\{?(-?\d+)/(\d+)\}?$').firstMatch(norm.replaceAll(' ', ''));
  if (fr != null) {
    final a = int.parse(fr[1]!), b = int.parse(fr[2]!);
    add('{$b/$a}');
    add('{${_midSigned(-a)}/$b}');
    add('{${a + 1}/$b}');
    add('{$a/${b + 1}}');
    add('{${a + b}/$b}');
    add('${a * b}'); // 나누기를 빼먹음
    add('{$a/$b}'); // 표기만 다른 같은 값은 add()가 걸러 냄
    if (a > b && b != 0) add('${a ~/ b}'); // 나머지를 버림
    return out;
  }
  // coordinates (3, −2) — swap or sign error
  final pt = RegExp(r'^\(\s*(-?\d+)\s*,\s*(-?\d+)\s*\)$').firstMatch(norm.replaceAll(' ', ''));
  if (pt != null) {
    final x = int.parse(pt[1]!), y = int.parse(pt[2]!);
    add('(${_midSigned(y)}, ${_midSigned(x)})');
    add('(${_midSigned(-x)}, ${_midSigned(y)})');
    add('(${_midSigned(x)}, ${_midSigned(-y)})');
    add('(${_midSigned(x + 1)}, ${_midSigned(y)})');
    add('(${_midSigned(x)}, ${_midSigned(y + 1)})');
  }
  // sign flip on a leading minus (식 전체의 부호를 빼먹음)
  if (norm.startsWith('-') && norm.length > 1) add(norm.substring(1));
  if (!norm.startsWith('-')) add('$kMinus$norm');
  // exponent mistakes: a^{m}의 지수를 하나 더하거나 곱함
  final exp = RegExp(r'^(.*)\^\{(\d+)\}(.*)$').firstMatch(correct);
  if (exp != null) {
    final e = int.parse(exp[2]!);
    add('${exp[1]}^{${e + 1}}${exp[3]}');
    if (e > 1) add('${exp[1]}^{${e - 1}}${exp[3]}');
    add('${exp[1]}^{${2 * e}}${exp[3]}');
  }
  // y = ax + b (일차함수 · 관계식): 기울기·절편 부호나 자리를 바꿈
  final ylin = RegExp(r'^y\s*=\s*(-?\d*)([A-Za-z])\s*([+\-])\s*(-?\d+)$').firstMatch(norm);
  if (ylin != null) {
    final coef = ylin[1]!.isEmpty ? '' : (ylin[1] == '-' ? kMinus : ylin[1]!);
    final x = ylin[2]!, op = ylin[3]!, b = ylin[4]!;
    final bAbs = b.replaceAll('-', '');
    add('y = $b$x $op ${coef.isEmpty ? x : coef}');
    add('y = $coef$x${op == '+' ? ' $kMinus ' : ' + '}$bAbs');
    add('y = $coef$x');
    final ci = int.tryParse(ylin[1]!.isEmpty ? '1' : ylin[1]!);
    if (ci != null && ci != 0) add('y = ${_midSigned(-ci)}$x $op $bAbs');
  }
  // linear ax+b : 절편 부호를 바꾸거나 계수를 빼먹음
  final lin = RegExp(r'^(-?\d*)([A-Za-z])\s*([+\-])\s*(\d+)$').firstMatch(norm);
  if (lin != null) {
    final coef = lin[1]!.isEmpty ? '' : (lin[1] == '-' ? kMinus : lin[1]!);
    final x = lin[2]!, op = lin[3]!, b = lin[4]!;
    add('$coef$x${op == '+' ? ' $kMinus ' : ' + '}$b');
    add('$x $op $b');
    add('$coef$x');
  }
  // inequality x op k: flip, off-by-one, drop equals
  final ineq = RegExp(r'^x\s*(≤|≥|<|>)\s*(-?\d+)$').firstMatch(norm);
  if (ineq != null) {
    const flip = {'<': '>', '>': '<', '≤': '≥', '≥': '≤'};
    const loosen = {'<': '≤', '>': '≥', '≤': '<', '≥': '>'};
    final op = ineq[1]!, k = int.parse(ineq[2]!);
    add('x ${flip[op]} ${_midSigned(k)}');
    add('x ${loosen[op]} ${_midSigned(k)}');
    add('x $op ${_midSigned(-k == k ? k + 1 : -k)}');
    add('x $op ${_midSigned(k + 1)}');
    add('x $op ${_midSigned(k - 1)}');
  }
  // 식 안의 첫 정수를 바꿔 만든 오답(90°, 8πcm² 처럼 단위가 붙은 답)
  final src = correct.trim();
  final firstNum = RegExp(r'(-|−)?\d+').firstMatch(src);
  if (firstNum != null && out.length < 8) {
    final n = int.parse(firstNum[0]!.replaceAll('−', '-'));
    final vs = <int>[n + 1, n - 1, n + 2, 2 * n, n == 0 ? 1 : -n];
    if (n != 0 && n.abs() % 2 == 0) vs.add(n ~/ 2);
    for (final v in vs) {
      if (v == n) continue;
      add(src.substring(0, firstNum.start) + _midSigned(v) + src.substring(firstNum.end));
    }
  }
  return out;
}



/// 수 정답의 보기(가까운 수 2~3개).
List<String> numberChoices(Random r, int answer,
    {int min = 0, int max = 99, int count = 3}) {
  final near = <int>[];
  for (final d in [1, -1, 2, -2, 10, -10, 3]) {
    final v = answer + d;
    if (v >= min && v <= max && v != answer) near.add(v);
  }
  near.shuffle(r);
  return choicesWith(r, '$answer', near.map((e) => '$e'), count: count);
}

/// 식 고르기 보기. 오답은 연산 방향 바뀜, 뺄셈 수 순서 바뀜, 수가 다른 식.
/// 덧셈에서는 a+b 와 b+a 를 함께 두지 않는다.
List<String> exprChoices(Random r, int a, int b, {required bool add}) {
  if (add) {
    final hi = max(a, b);
    final lo = min(a, b);
    final others = <String>[
      minus(hi, lo),
      minus(lo, hi),
      minus(a + b, b),
      plus(a, b + 1),
    ];
    return choicesWith(r, plus(a, b), others, count: 4);
  }
  final others = <String>[plus(a, b), minus(b, a), plus(b, a)];
  return choicesWith(r, minus(a, b), others, count: 4);
}

/// 덧셈 장면(모으기·더 오기).
class AddScene {
  const AddScene(this.thing, this.full, this.short);

  final ElemThing thing;

  /// 문장 전문(2·3단계).
  final String Function(int a, int b) full;

  /// 짧은 지시(1단계, 그림과 함께).
  final String Function(int a, int b) short;
}

/// 뺄셈 장면(덜어 내기·비교).
class SubScene {
  const SubScene(this.thing, this.full, this.short, {this.compare = false});

  final ElemThing thing;
  final String Function(int a, int b) full;
  final String Function(int a, int b) short;

  /// 두 양을 비교하는 장면이면 true.
  final bool compare;
}

final List<AddScene> kAddScenes = [
  AddScene(
    ElemThing.person,
    (a, b) => '버스에 $a명이 타고 있었어요. $b명이 더 탔어요. 모두 몇 명일까요?',
    (a, b) => '버스에 $a명, 더 탄 사람 $b명. 모두 몇 명일까요?',
  ),
  AddScene(
    ElemThing.milk,
    (a, b) => '급식 우유가 $a개 있어요. 선생님이 $b개를 더 주셨어요. 우유는 모두 몇 개일까요?',
    (a, b) => '우유 $a개와 $b개. 모두 몇 개일까요?',
  ),
  AddScene(
    ElemThing.shoe,
    (a, b) => '신발장에 신발 $a켤레가 있어요. $b켤레를 더 넣었어요. 신발은 모두 몇 켤레일까요?',
    (a, b) => '신발 $a켤레와 $b켤레. 모두 몇 켤레일까요?',
  ),
  AddScene(
    ElemThing.car,
    (a, b) => '장난감 상자에 자동차 $a대가 있어요. $b대를 더 담았어요. 자동차는 모두 몇 대일까요?',
    (a, b) => '자동차 $a대와 $b대. 모두 몇 대일까요?',
  ),
  AddScene(
    ElemThing.coin,
    (a, b) => '저금통에 동전 $a개가 있어요. 동전 $b개를 더 넣었어요. 동전은 모두 몇 개일까요?',
    (a, b) => '동전 $a개와 $b개. 모두 몇 개일까요?',
  ),
  AddScene(
    ElemThing.cookie,
    (a, b) => '간식 과자 $a개와 $b개를 한 접시에 모았어요. 과자는 모두 몇 개일까요?',
    (a, b) => '과자 $a개와 $b개를 모으면 몇 개일까요?',
  ),
  AddScene(
    ElemThing.book,
    (a, b) => '책꽂이에 동화책 $a권이 있어요. $b권을 더 꽂았어요. 동화책은 모두 몇 권일까요?',
    (a, b) => '동화책 $a권과 $b권. 모두 몇 권일까요?',
  ),
  AddScene(
    ElemThing.crayon,
    (a, b) => '필통에 크레용 $a자루가 있어요. $b자루를 더 넣었어요. 크레용은 모두 몇 자루일까요?',
    (a, b) => '크레용 $a자루와 $b자루. 모두 몇 자루일까요?',
  ),
];

final List<SubScene> kSubScenes = [
  SubScene(
    ElemThing.person,
    (a, b) => '버스에 $a명이 타고 있었어요. $b명이 내렸어요. 버스에 남은 사람은 몇 명일까요?',
    (a, b) => '버스에 $a명, 내린 사람 $b명. 남은 사람은 몇 명일까요?',
  ),
  SubScene(
    ElemThing.tangerine,
    (a, b) => '급식 귤 $a개 가운데 $b개를 먹었어요. 남은 귤은 몇 개일까요?',
    (a, b) => '귤 $a개 가운데 $b개를 먹었어요. 남은 귤은요?',
  ),
  SubScene(
    ElemThing.cookie,
    (a, b) => '과자 $a개 가운데 $b개를 친구에게 주었어요. 남은 과자는 몇 개일까요?',
    (a, b) => '과자 $a개 가운데 $b개를 주었어요. 남은 과자는요?',
  ),
  SubScene(
    ElemThing.coin,
    (a, b) => '저금통에 동전 $a개가 있어요. $b개를 꺼냈어요. 남은 동전은 몇 개일까요?',
    (a, b) => '동전 $a개에서 $b개를 꺼냈어요. 남은 동전은요?',
  ),
  SubScene(
    ElemThing.balloon,
    (a, b) => '풍선 $a개 가운데 $b개가 날아갔어요. 남은 풍선은 몇 개일까요?',
    (a, b) => '풍선 $a개 가운데 $b개가 날아갔어요. 남은 풍선은요?',
  ),
  SubScene(
    ElemThing.apple,
    (a, b) => '사과는 $a개, 귤은 $b개 있어요. 사과는 귤보다 몇 개 더 많을까요?',
    (a, b) => '사과 $a개와 귤 $b개. 사과가 몇 개 더 많을까요?',
    compare: true,
  ),
  SubScene(
    ElemThing.book,
    (a, b) => '도서관에서 동화책 $a권을 빌렸어요. $b권을 읽었어요. 아직 안 읽은 책은 몇 권일까요?',
    (a, b) => '동화책 $a권 가운데 $b권을 읽었어요. 남은 책은요?',
  ),
];

/// 문장제 한 문항(덧셈). [picture] 는 1단계 그림, [hint] 는 2단계 힌트 그림.
/// 2·3단계는 짝수 번째 문항을 식 고르기로 낸다.
ElemProblem addWordProblem(
  Random r,
  int index,
  ElemStageKind kind,
  int a,
  int b, {
  ElemFigure Function(AddScene s, int a, int b)? picture,
  ElemFigure Function(int a, int b)? hint,
  String? how,
}) {
  final s = pick(r, kAddScenes);
  final total = a + b;
  final unit = s.thing.counter;
  final explain = how ?? '${plus(a, b)} = $total이므로 ${yeyo('$total$unit')}.';
  final chooseExpr = kind != ElemStageKind.wordPicture && index.isEven;
  if (kind == ElemStageKind.wordPicture) {
    return ElemProblem(
      prompt: s.short(a, b),
      answer: '$total',
      explanation: explain,
      figure: picture?.call(s, a, b) ??
          ElemGroupsFigure([ElemGroup(s.thing, a), ElemGroup(s.thing, b)],
              joiner: '+'),
    );
  }
  final fig = kind == ElemStageKind.wordHint
      ? (hint?.call(a, b) ?? ElemDotsFigure([a, b]))
      : null;
  if (chooseExpr) {
    return ElemProblem(
      prompt: '${s.full(a, b)}\n알맞은 식을 고르세요.',
      answer: plus(a, b),
      choices: exprChoices(r, a, b, add: true),
      explanation: '모두 몇인지 구하니까 더하는 식 ${plus(a, b)}예요.',
      figure: fig,
    );
  }
  return ElemProblem(
    prompt: s.full(a, b),
    answer: '$total',
    explanation: explain,
    figure: fig,
  );
}

/// 문장제 한 문항(뺄셈).
ElemProblem subWordProblem(
  Random r,
  int index,
  ElemStageKind kind,
  int a,
  int b, {
  ElemFigure Function(SubScene s, int a, int b)? picture,
  ElemFigure Function(int a, int b)? hint,
  String? how,
}) {
  final s = pick(r, kSubScenes);
  final rest = a - b;
  final unit = s.thing.counter;
  final explain = how ?? '${minus(a, b)} = $rest이므로 ${yeyo('$rest$unit')}.';
  final chooseExpr = kind != ElemStageKind.wordPicture && index.isEven;
  if (kind == ElemStageKind.wordPicture) {
    return ElemProblem(
      prompt: s.short(a, b),
      answer: '$rest',
      explanation: explain,
      figure: picture?.call(s, a, b) ??
          (s.compare
              ? ElemGroupsFigure([
                  ElemGroup(s.thing, a),
                  ElemGroup(ElemThing.tangerine, b),
                ])
              : ElemGroupsFigure([ElemGroup(s.thing, a, faded: b)])),
    );
  }
  final fig = kind == ElemStageKind.wordHint
      ? (hint?.call(a, b) ?? ElemDotsFigure([a], op: kMinus, fadedLast: b))
      : null;
  if (chooseExpr) {
    return ElemProblem(
      prompt: '${s.full(a, b)}\n알맞은 식을 고르세요.',
      answer: minus(a, b),
      choices: exprChoices(r, a, b, add: false),
      explanation: s.compare
          ? '몇 개 더 많은지 비교하니까 큰 수에서 작은 수를 빼는 ${minus(a, b)}예요.'
          : '$a에서 $b를 덜어 내니까 ${minus(a, b)}예요.',
      figure: fig,
    );
  }
  return ElemProblem(
    prompt: s.full(a, b),
    answer: '$rest',
    explanation: explain,
    figure: fig,
  );
}

/// 덧셈·뺄셈 문장제 세 단계(그림 → 힌트 → 문장만)를 한꺼번에 만든다.
List<ElemStage> wordStages({
  required String treeId,
  required String typePrefix,
  required ElemProblem Function(Random r, int index, ElemStageKind kind) make,
}) =>
    [
      ElemStage(
        id: '$treeId/word1',
        kind: ElemStageKind.wordPicture,
        title: ElemStageKind.wordPicture.labelKo,
        seconds: 8,
        typeId: '$typePrefix-W1',
        gen: (r, i) => make(r, i, ElemStageKind.wordPicture),
      ),
      ElemStage(
        id: '$treeId/word2',
        kind: ElemStageKind.wordHint,
        title: ElemStageKind.wordHint.labelKo,
        seconds: 10,
        typeId: '$typePrefix-W2',
        gen: (r, i) => make(r, i, ElemStageKind.wordHint),
      ),
      ElemStage(
        id: '$treeId/word3',
        kind: ElemStageKind.wordText,
        title: ElemStageKind.wordText.labelKo,
        seconds: 12,
        typeId: '$typePrefix-W3',
        gen: (r, i) => make(r, i, ElemStageKind.wordText),
      ),
    ];

/// 받침이 있으면 '이에요', 없으면 '예요'. 숫자로 끝나면 읽는 소리로 본다.
String yeyo(String word) => '$word${hasBatchim(word) ? '이에요' : '예요'}';

/// 마지막 글자에 받침이 있는지. 숫자는 한국어 읽기(영·일·이·삼…)로 판단한다.
bool hasBatchim(String word) {
  if (word.isEmpty) return false;
  // 분수 3/4 는 「4분의 3」으로 읽으니 분자의 끝소리로 본다.
  final frac = RegExp(r'(\d+)/\d+$').firstMatch(word);
  if (frac != null) return hasBatchim(frac.group(1)!);
  // g, kg 은 「그램」으로 읽는다.
  if (word.endsWith('g')) return true;
  final last = word.codeUnitAt(word.length - 1);
  if (last >= 0x30 && last <= 0x39) {
    // 0 영, 1 일, 3 삼, 6 육, 7 칠, 8 팔 → 받침 있음. 2 이, 4 사, 5 오, 9 구 → 없음.
    // 10의 배수는 '십'(받침 있음).
    final d = last - 0x30;
    if (d == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(d);
  }
  if (last < 0xAC00 || last > 0xD7A3) return false;
  return (last - 0xAC00) % 28 != 0;
}

/// 은/는.
String eunNeun(Object w) => '$w${hasBatchim('$w') ? '은' : '는'}';

/// 이/가.
String iGa(Object w) => '$w${hasBatchim('$w') ? '이' : '가'}';

/// 과/와.
String waGwa(Object w) => '$w${hasBatchim('$w') ? '과' : '와'}';

/// 을/를.
String eulReul(Object w) => '$w${hasBatchim('$w') ? '을' : '를'}';

/// 으로/로 (ㄹ 받침은 '로').
String euro(Object w) {
  final s = '$w';
  if (s.isEmpty) return s;
  final last = s.codeUnitAt(s.length - 1);
  final isRieul = (last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 == 8) ||
      (last >= 0x30 && last <= 0x39 && const {1, 7, 8}.contains(last - 0x30));
  return '$s${hasBatchim(s) && !isRieul ? '으로' : '로'}';
}

/// 숫자 입력 문항.
ElemProblem numQ(String prompt, int answer, String explanation,
        {ElemFigure? figure}) =>
    ElemProblem(
      prompt: prompt,
      answer: '$answer',
      explanation: explanation,
      figure: figure,
    );

/// 보기 고르기 문항.
ElemProblem choiceQ(Random r, String prompt, String answer,
        Iterable<String> wrong, String explanation,
        {ElemFigure? figure, int count = 3, bool padComputed = false}) =>
    ElemProblem(
      prompt: prompt,
      answer: answer,
      explanation: explanation,
      choices: choicesWith(r, answer, wrong, count: count, padComputed: padComputed),
      figure: figure,
    );

/// O/X 3지 문항: 보기는 늘 「O · X · 잘 모르겠다」 순서(섞지 않음).
/// 「잘 모르겠다」는 오답으로 세고 고른 즉시 오답노트에 남는다([ElemProblem.isUnsure]).
/// [explanation]에는 왜 참/거짓인지(거짓이면 반례)를 쓴다.
ElemProblem oxQ(String prompt, bool truth, String explanation, {ElemFigure? figure}) => ElemProblem(
      prompt: prompt,
      answer: truth ? ElemProblem.oxO : ElemProblem.oxX,
      explanation: explanation,
      choices: ElemProblem.oxChoices,
      figure: figure,
      ox: true,
    );

/// 그림 객관식: 보기마다 [figureOf] 로 그린 그림을 단추에 보여 준다([answer] · [wrong] 글은 정답 비교용).
ElemProblem figureChoiceQ(Random r, String prompt, String answer,
    Iterable<String> wrong, ElemFigure Function(String choice) figureOf, String explanation,
    {ElemFigure? figure, int count = 3, bool padComputed = false}) {
  final choices = choicesWith(r, answer, wrong, count: count, padComputed: padComputed);
  return ElemProblem(
    prompt: prompt,
    answer: answer,
    explanation: explanation,
    choices: choices,
    choiceFigures: [for (final c in choices) figureOf(c)],
    figure: figure,
  );
}

/// 연습 단계 하나를 짧게 만든다.
ElemStage stage(
  String treeId,
  String key,
  ElemStageKind kind,
  String title,
  double seconds,
  String typeId,
  ElemGen gen,
) =>
    ElemStage(
      id: '$treeId/$key',
      kind: kind,
      title: title,
      seconds: seconds,
      typeId: typeId,
      gen: gen,
    );

/// 두 자리 수 (십, 일).
(int, int) tensOnes(int n) => (n ~/ 10, n % 10);

// ───────────────────────── 곱셈(2학년) ─────────────────────────

/// 화면에 쓰는 곱하기 기호.
const String kTimes = '×';

String times(int a, int b) => '$a $kTimes $b';

/// 곱셈 식 고르기 보기. 「a씩 b묶음」 = a × b.
/// b × a 는 값이 같아 오답으로 둘 수 없으므로 보기에 넣지 않는다.
List<String> mulExprChoices(Random r, int a, int b) {
  final others = <String>[
    plus(a, b),
    times(a, b + 1),
    times(a + 1, b),
    if (b > 2) times(a, b - 1),
  ].where((e) => e != times(b, a)).toList();
  return choicesWith(r, times(a, b), others, count: 4);
}

/// 곱셈 장면. [a] 씩 [b] 묶음.
class MulScene {
  const MulScene(this.thing, this.full, this.short);

  final ElemThing thing;
  final String Function(int a, int b) full;
  final String Function(int a, int b) short;
}

final List<MulScene> kMulScenes = [
  MulScene(
    ElemThing.cookie,
    (a, b) => '접시 $b개에 과자를 $a개씩 담았어요. 과자는 모두 몇 개일까요?',
    (a, b) => '과자 $a개씩 $b접시. 모두 몇 개일까요?',
  ),
  MulScene(
    ElemThing.candy,
    (a, b) => '사탕이 한 봉지에 $a개씩 들어 있어요. $b봉지에 든 사탕은 모두 몇 개일까요?',
    (a, b) => '사탕 $a개씩 $b봉지. 모두 몇 개일까요?',
  ),
  MulScene(
    ElemThing.flower,
    (a, b) => '꽃병 $b개에 꽃을 $a송이씩 꽂았어요. 꽃은 모두 몇 송이일까요?',
    (a, b) => '꽃 $a송이씩 꽃병 $b개. 모두 몇 송이일까요?',
  ),
  MulScene(
    ElemThing.person,
    (a, b) => '운동장에 한 줄에 $a명씩 $b줄로 섰어요. 모두 몇 명일까요?',
    (a, b) => '한 줄에 $a명씩 $b줄. 모두 몇 명일까요?',
  ),
  MulScene(
    ElemThing.apple,
    (a, b) => '바구니 $b개에 사과가 $a개씩 들어 있어요. 사과는 모두 몇 개일까요?',
    (a, b) => '사과 $a개씩 바구니 $b개. 모두 몇 개일까요?',
  ),
  MulScene(
    ElemThing.book,
    (a, b) => '책꽂이 한 칸에 동화책을 $a권씩 꽂았어요. $b칸에 꽂은 책은 모두 몇 권일까요?',
    (a, b) => '동화책 $a권씩 $b칸. 모두 몇 권일까요?',
  ),
];

/// 곱셈 문장제 한 문항. 1단계는 묶음 그림, 2단계는 배열 힌트, 2·3단계 짝수 번은 식 고르기.
ElemProblem mulWordProblem(Random r, int index, ElemStageKind kind, int a, int b) {
  final s = pick(r, kMulScenes);
  final total = a * b;
  final unit = s.thing.counter;
  final explain = '$a씩 $b묶음이니까 ${times(a, b)} = $total, ${yeyo('$total$unit')}.';
  if (kind == ElemStageKind.wordPicture) {
    return ElemProblem(
      prompt: s.short(a, b),
      answer: '$total',
      explanation: explain,
      figure: ElemGroupsFigure([for (var i = 0; i < b; i++) ElemGroup(s.thing, a)]),
    );
  }
  final fig = kind == ElemStageKind.wordHint ? ElemArrayFigure(b, a) : null;
  if (index.isEven) {
    return ElemProblem(
      prompt: '${s.full(a, b)}\n알맞은 식을 고르세요.',
      answer: times(a, b),
      choices: mulExprChoices(r, a, b),
      explanation: '$a씩 $b묶음은 ${euro(times(a, b))} 나타내요.',
      figure: fig,
    );
  }
  return ElemProblem(prompt: s.full(a, b), answer: '$total', explanation: explain, figure: fig);
}

/// 이라서/라서.
String raseo(Object w) => '$w${hasBatchim('$w') ? '이라서' : '라서'}';

/// □가 들어간 수에서 [div]의 배수가 되는 한 자리 수. 실제로 나누어 확인한다.
int elemBlankDigit(String template, int div, {bool largest = false}) {
  final ds = [for (var d = 0; d <= 9; d++) d];
  final order = largest ? ds.reversed : ds;
  for (final d in order) {
    if (template.startsWith('□') && d == 0) continue;
    final n = int.parse(template.replaceAll('□', '$d'));
    if (n % div == 0) return d;
  }
  throw StateError('no digit for $template / $div');
}

bool elemHasBlankDigit(String template, int div) {
  try {
    elemBlankDigit(template, div);
    return true;
  } catch (_) {
    return false;
  }
}

/// 배수 판정 연습. [middle]이면 12의 배수(3과 4) 문항을 더 섞는다.
ElemProblem elemDivisibilityPractice(Random r, int index, {bool middle = false}) {
  final kind = middle ? index % 5 : index % 4;
  if (kind == 0) {
    final d = (middle ? const [2, 3, 4, 5, 9, 10, 6, 8, 12] : const [2, 3, 4, 5, 9, 10, 6])[r.nextInt(middle ? 9 : 7)];
    final yes = r.nextBool();
    var n = d * rnd(r, 40, 250);
    if (!yes) n += rnd(r, 1, d - 1);
    if (n < 100) n += d * 20;
    final ok = n % d == 0;
    final why = _divWhy(n, d);
    return choiceQ(r, '$n은 $d의 배수일까요? (O/X)', ok ? 'O' : 'X', [ok ? 'X' : 'O'],
        '$why 실제로 $n ÷ $d = ${n ~/ d}${n % d == 0 ? '이에요.' : ' … ${n % d}로 나누어떨어지지 않아요.'}', count: 2);
  }
  if (kind == 1) {
    final d = (middle ? const [3, 4, 6, 9, 12] : const [2, 3, 4, 5, 9])[r.nextInt(middle ? 5 : 5)];
    final yes = d * rnd(r, 25, 180);
    var a = yes + rnd(r, 1, d - 1);
    var b = yes + d + rnd(r, 1, d - 1);
    while (a % d == 0) {
      a += 1;
    }
    while (b % d == 0 || b == a) {
      b += 1;
    }
    if (middle) {
      var c = yes + 2 * d + rnd(r, 1, d - 1);
      var e = (yes > 3 * d ? yes - 2 * d : yes + 3 * d) + rnd(r, 1, d - 1);
      while (c % d == 0 || c == a || c == b) {
        c += 1;
      }
      while (e <= 0 || e % d == 0 || e == a || e == b || e == c) {
        e += 1;
      }
      return choiceQ(r, '다음 중 $d의 배수인 것은?', '$yes', ['$a', '$b', '$c', '$e'],
          '${_divWhy(yes, d)} 실제로 $yes ÷ $d = ${yes ~/ d}이에요.', count: 5, padComputed: true);
    }
    final digitSum = yes.toString().split('').map(int.parse).reduce((a, b) => a + b);
    final check = d == 3
        ? '$yes ÷ 3 = ${yes ~/ 3}이므로 3의 배수예요. 각 자리 숫자의 합인 $digitSum도 3의 배수예요.'
        : '${_divWhy(yes, d)} 실제로 $yes ÷ $d = ${yes ~/ d}이에요.';
    return choiceQ(r, '다음 중 $d의 배수인 것은?', '$yes', ['$a', '$b'], check);
  }
  if (kind == 2 || (middle && kind == 3)) {
    final d = middle && kind == 3 ? 12 : const [3, 4, 6, 9][r.nextInt(4)];
    final d2 = kind == 3 && middle ? 12 : d;
    late String t0;
    for (var tries = 0; tries < 40; tries++) {
      final head = rnd(r, 2, 9);
      final mid = rnd(r, 0, 9);
      final tail = rnd(r, 0, 9);
      t0 = index.isEven ? '$head$mid□$tail' : '$head□$mid$tail';
      if (elemHasBlankDigit(t0, d2)) break;
    }
    if (!elemHasBlankDigit(t0, d2)) {
      t0 = switch (d2) { 3 => '52□4', 9 => '5□2', 12 => '3□6', 4 => '13□2', 6 => '12□0', _ => '52□4' };
    }
    final ans = elemBlankDigit(t0, d2);
    final n = int.parse(t0.replaceAll('□', '$ans'));
    return numQ('$t0이 $d2의 배수가 되도록 □에 알맞은 가장 작은 한 자리 수는?', ans,
        '□에 $ans를 넣으면 $n이고, $n ÷ $d2 = ${n ~/ d2}이에요.');
  }
  // 6 = 2 and 3, or 가장 큰 수
  if (index.isOdd) {
    final even = r.nextBool();
    final sum3 = r.nextBool();
    var n = rnd(r, 100, 900);
    if (even && n.isOdd) n += 1;
    if (!even && n.isEven) n += 1;
    var s = n.toString().split('').map(int.parse).reduce((a, b) => a + b);
    while ((s % 3 == 0) != sum3) {
      n += 2;
      s = n.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }
    final ok = n.isEven && s % 3 == 0;
    assert((n % 6 == 0) == ok);
    return choiceQ(r, '$n은 6의 배수일까요? (O/X)', ok ? 'O' : 'X', [ok ? 'X' : 'O'],
        '6의 배수는 2의 배수이면서 3의 배수여야 해요. ${n.isEven ? "끝자리가 짝수라 2의 배수이고" : "홀수라 2의 배수가 아니고"}, 자리 합 $s는 ${s % 3 == 0 ? "3의 배수예요." : "3의 배수가 아니에요."} 실제로 $n ÷ 6${n % 6 == 0 ? " = ${n ~/ 6}이에요." : "은 나누어떨어지지 않아요."}',
        count: 2);
  }
  final d = const [3, 4, 9][r.nextInt(3)];
  late String t0;
  for (var tries = 0; tries < 40; tries++) {
    t0 = '${rnd(r, 2, 9)}${rnd(r, 0, 9)}□${rnd(r, 0, 9)}';
    if (elemHasBlankDigit(t0, d)) break;
  }
  if (!elemHasBlankDigit(t0, d)) t0 = '52□4';
  final ans = elemBlankDigit(t0, d, largest: true);
  final n = int.parse(t0.replaceAll('□', '$ans'));
  return numQ('$t0이 $d의 배수가 되도록 □에 알맞은 가장 큰 한 자리 수는?', ans,
      '□에 $ans를 넣으면 $n이고, $n ÷ $d = ${n ~/ d}이에요.');
}

String _divWhy(int n, int d) {
  final s = n.toString();
  final last = s.substring(s.length - 1);
  final last2 = s.length >= 2 ? s.substring(s.length - 2) : s;
  final last3 = s.length >= 3 ? s.substring(s.length - 3) : s;
  final sum = s.split('').map(int.parse).reduce((a, b) => a + b);
  return switch (d) {
    2 => '끝자리 $last가 ${int.parse(last).isEven ? "짝수라서" : "홀수라서"}',
    5 => '끝자리 $last가 ${(last == "0" || last == "5") ? "0 또는 5라서" : "0도 5도 아니라서"}',
    10 => '끝자리 $last가 ${last == "0" ? "0이라서" : "0이 아니라서"}',
    4 => '끝 두 자리 $last2가 4의 배수${int.parse(last2) % 4 == 0 ? "라서" : "가 아니라서"}',
    8 => '끝 세 자리 $last3가 8의 배수${int.parse(last3) % 8 == 0 ? "라서" : "가 아니라서"}',
    3 => '자리 숫자의 합 $sum이 3의 배수${sum % 3 == 0 ? "라서" : "가 아니라서"}',
    9 => '자리 숫자의 합 $sum이 9의 배수${sum % 9 == 0 ? "라서" : "가 아니라서"}',
    6 => '2의 배수${n.isEven ? "이고" : "가 아니고"} 자리 합 $sum이 3의 배수${sum % 3 == 0 ? "라서" : "가 아니라서"}',
    12 => '3의 배수${n % 3 == 0 ? "이고" : "가 아니고"} 끝 두 자리 $last2가 4의 배수${int.parse(last2) % 4 == 0 ? "라서" : "가 아니라서"}',
    25 => '끝 두 자리 $last2가 ${int.parse(last2) % 25 == 0 ? "25의 배수라서" : "00, 25, 50, 75가 아니라서"}',
    _ => '$d로 나누어 보면',
  };
}
