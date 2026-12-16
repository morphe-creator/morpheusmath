// 보기 논리 검사 도우미 (all_units_test · option_logic_test 공용)
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';

/// 선택형 보기 정렬 기준: 고른 가짓수 → 사전 순
int choiceOrder(String a, String b) {
  final ca = a.split(', ').length, cb = b.split(', ').length;
  return ca != cb ? ca - cb : a.compareTo(b);
}

/// 보기 문자열 앞의 숫자 (예: '7.5 mL' → 7.5)
double? leadingNumber(String s) {
  final m = RegExp(r'^-?\d+(\.\d+)?').firstMatch(s.replaceAll(',', ''));
  return m == null ? null : double.parse(m.group(0)!);
}

void checkNumericLogic(PracticeInstance inst, String ctx) {
  final opts = buildOptions(inst);
  final lo = inst.optMin, hi = inst.optMax;
  expect(inst.correct >= lo && (hi == null || inst.correct <= hi), isTrue, reason: '$ctx 정답 ${inst.correct} 이 허용 범위 [$lo, $hi] 밖');
  for (final o in opts) {
    expect(o >= lo && (hi == null || o <= hi), isTrue, reason: '$ctx 보기 $o 가 허용 범위 [$lo, $hi] 밖');
  }
  if (inst.unit.trim() == '%') {
    expect(hi != null && hi <= 100, isTrue, reason: '$ctx 비율(%) 문항은 상한 100 필요');
    expect(opts.every((o) => o <= 100), isTrue, reason: '$ctx 100 % 초과 보기');
  }
  if (inst.stem.contains('몇 가지') || inst.unit.trim() == '가지') {
    expect(hi, isNotNull, reason: '$ctx "몇 가지" 문항은 고를 수 있는 최대 가짓수(optMax)가 필요');
  }
}

void checkChoiceLogic(PracticeInstance inst, String ctx) {
  final ch = inst.choices!;
  expect(ch.length, 5, reason: '$ctx 선택형 보기 5개');
  expect(ch.toSet().length, 5, reason: '$ctx 선택형 보기 중복');
  expect(inst.correct, inInclusiveRange(0, 4), reason: '$ctx 정답 위치');
  expect([...ch]..sort(choiceOrder), ch, reason: '$ctx 선택형 보기 고정 순서(가짓수 → 사전 순)');
  for (final c in ch) {
    final parts = c.split(', ');
    expect(parts.toSet().length, parts.length, reason: '$ctx 보기 "$c" 안에 같은 문자 반복');
  }
}

void checkMockLogic(MockItem it, String ctx) {
  expect(it.materials.every((m) => m.isCleanForQuestion), isTrue, reason: '$ctx 문제 자료 단서 금지');
  final (opts, idx) = mockOptions(it);
  expect(opts.length, 5, reason: '$ctx 보기 5개');
  expect(opts.toSet().length, 5, reason: '$ctx 보기 중복');
  expect(idx, inInclusiveRange(0, 4), reason: '$ctx 정답 위치');
  expect(it.stem.replaceAll(RegExp(r'\$[^$]*\$'), '').contains('^'), isFalse, reason: '$ctx 발문 수식 밖 날 ^ 금지');
  expect(it.trap, isNotEmpty);
  expect(it.bubble, isNotEmpty);
  if (it.form == MockForm.combo) {
    expect(it.boxes.length, 3, reason: '$ctx <보기> ㄱ·ㄴ·ㄷ 3개');
    expect(it.boxes.any((b) => b.truth), isTrue, reason: '$ctx 옳은 진술이 하나 이상');
    expect(it.boxes.every((b) => b.reason.isNotEmpty && b.text.isNotEmpty), isTrue, reason: '$ctx 진술·해설 필수');
    expect(it.stem.contains('<보기>') && it.stem.contains('있는 대로'), isTrue, reason: '$ctx 합답형 발문');
    expect(opts[idx], comboAnswer([for (final b in it.boxes) b.truth]), reason: '$ctx 정답 = 참 진술 조합');
    final s = comboCanon.indexOf(opts.first);
    expect(opts, comboCanon.sublist(s, s + 5), reason: '$ctx 고정 순서 연속 5개');
    final solBogi = mockScreen(it, solution: true).materials.whereType<BogiSpec>();
    expect(solBogi.single.truths, [for (final b in it.boxes) b.truth], reason: '$ctx 해설 O/X 표시');
  } else {
    final data = it.materials.where((m) => m is! BogiSpec).toList();
    expect(data.length, greaterThanOrEqualTo(2), reason: '$ctx 자료 결합 = 자료 2개 이상');
    expect(data.map((m) => m.runtimeType).toSet().length, greaterThanOrEqualTo(2), reason: '$ctx 서로 다른 종류의 자료 결합');
    expect(it.solutionMaterials.any((m) => !m.isCleanForQuestion), isTrue, reason: '$ctx 해설 자료 표시');
    final nums = [for (final c in opts) leadingNumber(c)];
    if (nums.every((e) => e != null)) {
      final v = nums.cast<double>();
      expect([...v]..sort(), v, reason: '$ctx 수치 보기 오름차순');
      final unitOf = {for (final c in opts) c.replaceFirst(RegExp(r'^-?[\d.,]+\s*'), '')};
      expect(unitOf.length, 1, reason: '$ctx 보기 단위 통일');
      final ans = opts[idx].split(' ').first;
      expect(it.steps.last.contains(ans), isTrue, reason: '$ctx 마지막 풀이 단계에 정답 값 $ans');
    }
    expect(it.steps, isNotEmpty);
  }
}
