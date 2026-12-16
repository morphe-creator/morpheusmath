/// 중3 제곱근 · 근호 계산 단원이 함께 쓰는 도구: 근호 표기, 근호 안을 간단히 하기, 수 뒤 조사.
///
/// 화면 표기는 `√{12}` · `2√{3}` · `{√{3}/2}`(근호 위 가로 막대 · 쌓은 분수)이고,
/// 숫자판으로 치는 답은 `±a√{b}` 꼴만 쓴다(근호가 든 분수 · `p + q√{r}` 꼴 답은 고르기로 낸다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

T pick3<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

bool isSq(int n) {
  if (n < 0) return false;
  final s = sqrt(n).round();
  return s * s == n;
}

/// n 이하인 가장 큰 제곱수의 제곱근(⌊√n⌋).
int isqrt(int n) {
  var s = sqrt(n).floor();
  while (s * s > n) {
    s--;
  }
  while ((s + 1) * (s + 1) <= n) {
    s++;
  }
  return s;
}

/// n = k^2 × s (s 는 제곱인수가 없는 수) 의 (k, s).
(int, int) sqParts(int n) {
  var k = 1, s = n;
  for (var p = 2; p * p <= s; p++) {
    while (s % (p * p) == 0) {
      s ~/= p * p;
      k *= p;
    }
  }
  return (k, s);
}

/// 제곱인수가 없는 수(1 은 빼고).
bool isSqFree(int n) => n > 1 && sqParts(n).$1 == 1;

/// 제곱인수가 없는 2 이상의 수들.
List<int> sqFreeUpTo(int hi) => [for (var n = 2; n <= hi; n++) if (isSqFree(n)) n];

/// 근호 표기 k√{s}(k = 1 이면 √{s}, 음수면 앞에 −, s = 1 이면 자연수 k).
String rad(int k, int s) {
  if (s == 1) return k < 0 ? '−${-k}' : '$k';
  final sign = k < 0 ? '−' : '';
  final a = k.abs();
  return '$sign${a == 1 ? '' : '$a'}√{$s}';
}

/// 정수 표기(음수는 −).
String sgn(int n) => n < 0 ? '−${-n}' : '$n';

/// 식 [e] 뒤에 붙는 조사: 읽어 줄 때의 끝소리로 고른다(√{5} 는 「루트 5」, {√{3}/2} 는 「2분의 루트 3」).
/// 수식 괄호로 끝나면(교과서식) 괄호 안 마지막 글자를 따른다.
String jo(String e, String withBatchim, String without) =>
    '$e${hasBatchim(elemSpeechText(e).trim().replaceFirst(RegExp(r'\s*괄호 닫고$'), '')) ? withBatchim : without}';
String eul(String e) => jo(e, '을', '를');
String eun(String e) => jo(e, '은', '는');
String ig(String e) => jo(e, '이', '가');
String gwa(String e) => jo(e, '과', '와');
String yo(String e) => jo(e, '이에요', '예요');
