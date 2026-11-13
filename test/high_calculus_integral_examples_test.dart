import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

const generatorTypes=<String,List<String>>{
  'H-INT-09':['x축 위 곡선의 넓이','포물선 아래 넓이','x축 아래 곡선의 넓이','부호가 바뀌는 넓이','일차함수 위쪽 넓이','정적분값과 실제 넓이','영점에서 분할한 넓이','넓이 분할점인 영점','상쇄되는 정적분과 넓이','홀함수 그래프의 넓이','|∫f(x)|와 ∫|f(x)|의 차이'],
  'H-INT-10':['위 함수에서 아래 함수 빼기','두 곡선 사이 기본 넓이','교점과 위아래 확인','음수로 나온 곡선 사이 적분','포물선과 x축의 교점','두 직선 사이 넓이','포물선과 직선의 교점','x축은 두 번째 곡선 0'],
  'H-INT-11':['속도의 적분과 변위','속력의 적분과 이동거리','양의 속도에서 변위 계산','위치와 속도의 적분 관계','속도 부호 변화에서 거리','상수 속도의 변위','왕복 운동의 변위','왕복 운동의 이동거리'],
  'H-INT-12':['부정적분과 정적분 종합','거듭제곱 부정적분 종합','기본정리 종합','정의된 함수 미분 종합','두 곡선 넓이 종합','속도와 거리 종합','끝값 차 오류 종합','구간 분할 종합','절댓값 원점 대칭 종합','축을 가로지르는 넓이 종합','짝함수 대칭 종합','짝·홀 혼합 종합','이동한 절댓값 종합','상수배 절댓값 종합','상쇄와 실제 넓이 종합','|∫f(x)|와 ∫|f(x)| 종합','홀함수 대칭 종합'],
  'H-INT-05':['대괄호 끝값 표기','단항식 정적분','일차식 정적분','분수 정적분','상수 정적분','길이 0인 구간','이차 단항식 정적분','다항식 정적분','짝함수 대칭 적분','홀함수 대칭 적분','짝함수와 홀함수 분해','추가 다항 정적분'],
  'H-INT-06':['기본정리 제2형','기본정리 제1형','미분과 적분의 연결','기본정리 수치 계산','적분으로 정의된 함수의 도함수','끝값 차의 대상 구별','주어진 원시함수로 정적분','적분 변수와 위끝 변수','일차 피적분함수에서 F′(k)','이차 피적분함수에서 G′(k)','아래끝과 무관한 도함수'],
  'H-INT-07':['구간 방향 반전','인접 구간의 덧셈','정적분의 상수배','구간 분할값 계산','역방향 상수 적분','정적분의 합 선형성','함수 대소와 정적분','정적분 곱 공식의 오류','절댓값 |x| 대칭 적분','이동한 절댓값 분할','상수배 절댓값 적분','짝함수 대칭 공식','홀함수 대칭 공식','짝·홀함수 혼합'],
  'H-INT-08':['위끝 x인 적분의 도함수','정적분으로 정의된 함수 계산','정의된 함수의 도함숫값','같은 끝점에서 함수값','정적분 정의 함수의 핵심','일차 피적분함수의 적분값','아래끝 x인 적분의 도함수','일차 함수 FTC 값','이차 함수 FTC 값','아래끝이 달라도 같은 FTC','양쪽 끝이 변수인 적분 [심화]'],
  'H-INT-01':['부정적분의 뜻과 표기','적분상수가 필요한 이유','부정적분의 미분 검산','기본 부정적분 계산'],
  'H-INT-02':['거듭제곱 부정적분 공식','계수가 있는 거듭제곱','일차식 항별 적분','상수함수 부정적분','삼차식과 일차항 적분','적분 후 미분 왕복','다항식 항별 부정적분','∫x 기본형'],
  'H-INT-03':['상수배의 선형성','합의 선형성','미분으로 부정적분 검산','도함수의 부정적분','차와 상수배의 선형성','선형성 수치 적용','곱의 적분 오류','부정적분 후 미분'],
  'H-INT-04':['원시함수로 정적분 계산','같은 끝점의 정적분','정적분과 부정적분 구별','부호 있는 넓이','상수함수 정적분','일차함수 정적분','끝점 순서 바꾸기','기본정리 직접 적용'],
};
void main(){
  for(final e in generatorTypes.entries){
    // 신판 Word로 이식한 단원은 integral_p1_port_test에서 검증한다.
    test('${e.key} 유형마다 예제가 끝에 한 개씩 있다',skip: IntegralTheoryP1.handles(e.key) ? '신판 Word 이식 단원' : false,(){
      final pages=HighCalculusIntegralTheoryPages.pagesFor(e.key);
      final h=pages.indexWhere((p)=>p.contains('【유형별 예제】'));
      expect(h,greaterThanOrEqualTo(0));
      expect(HighCalculusIntegralTheoryPages.exampleTypes[e.key],e.value);
      final tail=pages.sublist(h+1);expect(tail.length,e.value.length);
      for(var i=0;i<tail.length;i++){
        final mc=TheoryMcPage.tryParse(tail[i]);expect(mc,isNotNull);
        expect(mc!.badge,'유형별 예제 · ${e.value[i]}');
        expect(mc.options.length,5);expect(mc.options.toSet().length,5);
        expect(mc.correctIndex,inInclusiveRange(0,4));
        expect(mc.explanation,contains('①'));expect(mc.explanation,contains('②'));expect(mc.explanation,contains('③'));
        expect(tail[i],isNot(matches(RegExp(r'습니다|입니다|해요|예요|한다\.|이다\.|½|\+−|1x'))));
      }
    });
  }
}
