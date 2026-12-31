import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadeq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_pyth_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_ineq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_linfn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_prob_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_similar_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_conic_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_trig_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

void main() {
  test('positive consecutive even integers determine a unique sum', () {
    var checked=0;
    for (var seed=0; seed<512; seed++) {
      final p=m3QuadeqLv3(Random(seed),1).problem;
      final m=RegExp(r'연속하는 두 양의 짝수의 곱이 (\d+)').firstMatch(p.prompt);
      if(m==null) {expect(p.prompt,contains('자연수')); continue;}
      final product=int.parse(m.group(1)!);
      final sums=[for(var x=2;x<=product;x+=2) if(x*(x+2)==product) 2*x+2];
      expect(sums,hasLength(1));
      expect(p.answer,sums.single.toString(),reason:p.prompt);
      checked++;
    }
    expect(checked,greaterThan(100));
  });
  test('acute or obtuse triangle uses a strictly longest variable side', () {
    for(var seed=0;seed<512;seed++){
      final p=m2PythLv2(Random(seed),1).problem;
      expect(p.prompt,contains('다른 두 변의 길이보다 각각 클 때'));
      final m=RegExp(r'길이가 (\d+) cm, (\d+) cm, x cm').firstMatch(p.prompt)!;
      final a=int.parse(m.group(1)!); final b=int.parse(m.group(2)!);
      final obtuse=p.prompt.contains('둔각삼각형');
      final n=[for(var x=max(a,b)+1;x<a+b;x++) if(obtuse?x*x>a*a+b*b:x*x<a*a+b*b) x].length;
      expect(p.answer,n.toString(),reason:p.prompt);
      expect(m2PythLv2(Random(seed),4).problem.prompt,contains('다른 두 변의 길이보다 각각 클 때'));
    }
  });
  test('range, equal slope, independence, endpoints, similar triangles and parabola explicitly state conditions', (){
    final cases=< (ElemAdvancedGen,int,String) >[
      (m2IneqLv3,3,'정확한 값의 범위'),
      (m2LinfnLv3,3,'기울기가 같고'),
      (m2ProbLv3,3,'두 사격 결과가 서로 독립'),
      (m2ProbLv4,3,'왼쪽 아래 꼭짓점 A에서 오른쪽 위 꼭짓점 B'),
      (m2SimilarLv3,3,'변 AB, AC 위의 점 D, E'),
      (h3ConicLv2,2,'y좌표가 양수'),
    ];
    for(final (gen,index,condition) in cases){
      for(var seed=0;seed<512;seed++){
        final p=gen(Random(seed),index).problem;
        expect(p.prompt,contains(condition),reason:'seed=$seed');
        final choices=p.choices; if(choices!=null && choices.isNotEmpty) {
          expect(choices.toSet().length,choices.length,reason:p.prompt);
          expect(choices.where((v)=>v==p.answer).length,1,reason:p.prompt);
        }
      }
    }
  });
  test('trig hap has three distinct statements across 512 seeds',(){
    for(var seed=0;seed<512;seed++){
      final p=h2TrigLv3(Random(seed),0).problem;
      final stmts=RegExp(r'^[ㄱㄴㄷ]\.\s*(.*)$',multiLine:true).allMatches(p.prompt).map((m)=>m.group(1)!.trim()).toList();
      expect(stmts,hasLength(3),reason:p.prompt);
      expect(stmts.toSet(),hasLength(3),reason:p.prompt);
      expect(p.choices!.where((v)=>v==p.answer).length,1);
    }
  });
}
