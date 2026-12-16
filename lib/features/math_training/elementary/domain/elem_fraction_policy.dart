/// 분수 답 채점 · 안내 (2026-11-30 사용자 결정).
///
/// - 약분을 배우기 전 학년(초1~4)은 값이 같으면 약분하지 않은 분수도 정답으로 받고,
///   기약분수를 함께 보여 줘 약분 습관을 들인다. 약분은 5학년 1학기 「크기가 같은 분수와 약분」에서 처음 배운다.
/// - 초5 이상 · 중등은 지금처럼 정답 꼴(기약분수)만 정답이다. 값은 같은데 약분하지 않았으면 풀이에 안내한다.
/// - 중등 문제 화면은 분수 답 문항 끝에 「(기약분수로)」를 붙여 보여 준다(문제 글에 이미 있으면 붙이지 않는다).
///   문항 데이터(문제 글 · 중복 키)는 바꾸지 않는다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

abstract final class ElemFractionPolicy {
  /// 약분하지 않은 분수도 값이 같으면 정답으로 받는 마지막 학년(초4).
  static const int lenientMaxGrade = 4;

  static const String reduceNote = '(기약분수로)';

  static bool lenient(int? grade) => grade != null && grade <= lenientMaxGrade;

  static final _re = RegExp(r'^(-)?(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$');

  static int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

  static String _clean(String s) => s.trim().replaceAll('−', '-');

  /// `3/4` · `-3/4` · `1 1/2` · 정수 → 가분수 값 (분자, 분모). 읽을 수 없거나 분모가 0이면 null.
  static (int, int)? value(String s) {
    final t = _clean(s);
    final m = _re.firstMatch(t);
    if (m != null) {
      final w = int.parse(m[2] ?? '0'), n = int.parse(m[3]!), d = int.parse(m[4]!);
      if (d == 0) return null;
      return ((m[1] == null ? 1 : -1) * (w * d + n), d);
    }
    final i = int.tryParse(t);
    return i == null ? null : (i, 1);
  }

  /// 분수로 쓴 입력인데 약분이 덜 됐는지(분자 · 분모의 공약수가 1보다 크거나 분모가 1).
  static bool unreduced(String input) {
    final m = _re.firstMatch(_clean(input));
    if (m == null) return false;
    final n = int.parse(m[3]!), d = int.parse(m[4]!);
    return d != 0 && (_gcd(n, d) > 1 || d == 1);
  }

  /// 정답과 값이 같은지.
  static bool sameValue(ElemProblem problem, String input) {
    final a = value(problem.answer), b = value(input);
    return a != null && b != null && a.$1 * b.$2 == b.$1 * a.$2;
  }

  /// 채점. 정답 꼴 그대로면 정답이다.
  /// 약분 전 학년(초1~4)은 값이 같은 분수(약분한 꼴 · 안 한 꼴)를 모두 정답으로 받는다.
  /// 그 밖의 학년은 기약분수만 받되, 저장된 정답이 약분 전 꼴이면 값이 같은 기약분수도 정답으로 받는다.
  static bool accepts({required int? grade, required ElemProblem problem, required String input}) {
    if (problem.isCorrect(input)) return true;
    if (!problem.isFraction || value(input) == null || !sameValue(problem, input)) return false;
    return lenient(grade) || (unreduced(problem.answer) && !unreduced(input));
  }

  /// 화면용 분수 글: {6/8}, −{6/8}, 1{2/4}.
  static String _show(String input) {
    final m = _re.firstMatch(_clean(input));
    if (m == null) return input;
    return '${m[1] == null ? '' : '−'}${m[2] ?? ''}{${m[3]}/${m[4]}}';
  }

  /// 약분한 꼴(화면용): {3/4}, −{3/4}, 2.
  static String reducedText(String input) {
    final v = value(input);
    if (v == null) return input;
    final g = _gcd(v.$1, v.$2);
    final n = v.$1 ~/ g, d = v.$2 ~/ g;
    if (d == 1) return n < 0 ? '−${-n}' : '$n';
    return n < 0 ? '−{${-n}/$d}' : '{$n/$d}';
  }

  /// 채점 뒤 풀이 위에 띄우는 약분 안내. 해당 없으면 null.
  static String? feedbackHint({required int? grade, required ElemProblem problem, required String input, required bool correct}) {
    if (!problem.isFraction || !unreduced(input)) return null;
    final ex = '${_show(input)} → ${reducedText(input)}';
    if (correct && lenient(grade)) return '약분하면 더 좋아요 ($ex)';
    if (!correct && !lenient(grade) && sameValue(problem, input)) return '값은 같아요. 약분해서 기약분수로 써야 해요 ($ex)';
    return null;
  }

  /// 분수 답 문항이면 문제 끝에 「(기약분수로)」를 붙인다. 이미 「기약분수」가 있으면 그대로.
  static String notedPrompt(ElemProblem problem) {
    if (!problem.isFraction || problem.prompt.contains('기약분수')) return problem.prompt;
    return '${problem.prompt} $reduceNote';
  }
}
