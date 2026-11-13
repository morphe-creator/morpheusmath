import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

List<String> choices(String text) => RegExp(r'^\d+\. (.+)$', multiLine: true).allMatches(text).map((m)=>m[1]!).toList();
String plain(String text) {
  const digits='⁰¹²³⁴⁵⁶⁷⁸⁹';
  return text.replaceAll(RegExp(r'\s+'),'').replaceAllMapped(RegExp('[$digits]+'),(m)=>'^${m[0]!.split('').map(digits.indexOf).join()}');
}
void main() {
  test('적분 분수의 분자·분모를 세로 분수 렌더러가 구분한다', () {
    for (final sample in ['x³/3+C', 'x⁴/2+C', 'x⁵/5+C', 'x¹²/12+C', '3x²/2+C']) {
      final fraction = MathExpressionDisplay.debugSplitFirstFraction(sample);
      expect(fraction, isNotNull, reason: sample);
      expect(fraction!.num, sample.split('/').first);
      expect(fraction.den, sample.split('/').last.split('+').first);
      expect(fraction.suffix, '+C');
    }
  });
  test('적분 12레벨의 구간·보기·잔여 표기 검사', () {
    for(var seed=0;seed<3;seed++) {
      final gen=HighCalculusProblemGenerator(random:Random(seed));
      for(var n=1;n<=12;n++) {
        for(final p in gen.generate('H-INT-${n.toString().padLeft(2,'0')}',120)) {
          final all='${p.question}\n${p.explanation}';
          for(final bad in ['∫₀ⁿ','∫₋ₙⁿ','2n³',' on ']) { expect(all,isNot(contains(bad)),reason:p.question); }
          expect(RegExp(r'[²³⁴⁵⁶] ?야').hasMatch(all),isFalse,reason:all);
          expect(p.question,isNot(contains('(대칭 구간 공식)')));
          expect(p.question,isNot(contains('(우·기 분해)')));
          expect(RegExp(r'x[²³⁴⁵⁶]?/1(?!\d)').hasMatch(all),isFalse,reason:all);
          final opts=choices(p.question).map(plain).toList();
          expect(opts,hasLength(5));
          expect(opts.toSet(),hasLength(5),reason:p.question);
        }
      }
    }
  });
  test('단항식 적분 모든 보기를 미분해 정답 유일성을 독립 검산', () {
    var count=0; var regression=0;
    final gen=HighCalculusProblemGenerator(random:Random(20261030));
    for(final id in ['H-INT-02','H-INT-12']) {
      for(final p in gen.generate(id,480)) {
        final m=RegExp(r'^∫(\d*)x\^(\d+)dx=\?$').firstMatch(plain(p.question.split('\n').first));
        if(m==null) continue;
        final a=m[1]!.isEmpty?1:int.parse(m[1]!);
        final n=int.parse(m[2]!);
        final opts=choices(p.question);
        final valid=<int>[];
        for(var i=0;i<opts.length;i++) {
          final v=RegExp(r'^(\d*)x(?:\^(\d+))?(?:/(\d+))?\+C$').firstMatch(plain(opts[i]));
          if(v==null) continue;
          final c=v[1]!.isEmpty?1:int.parse(v[1]!);
          final e=v[2]==null?1:int.parse(v[2]!);
          final d=v[3]==null?1:int.parse(v[3]!);
          if(e==n+1 && c*e==a*d) valid.add(i+1);
        }
        expect(valid,[int.parse(p.answer)],reason:p.question);
        count++; if(a==2&&n==3) regression++;
      }
    }
    expect(count,greaterThan(100)); expect(regression,greaterThan(0));
  });
  test('개념 원문의 미분 오류 및 무관한 접선 그림 제거', () {
    final text=HighCalculusIntegralTheoryPages.pagesFor('H-INT-02').join();
    expect(text,isNot(contains('3x²는 x²을 미분한 결과')));
    // 신판 Word로 이식한 단원은 Word 원문을 그대로 쓴다.
    if(!IntegralTheoryP1.handles('H-INT-02')) expect(text,contains('x²을 미분하면 2x'));
    for(final id in ['H-INT-02','H-INT-03']) {
      expect(HighCalculusIntegralTheoryPages.pagesFor(id).join(),isNot(contains('calc_tangent')));
    }
  });
}
