import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/derivative_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

// _der1At: every fifth item has six concept branches; other items use four
// difference quotient forms. No branches are merged for this level.
const generatorTypes = <String, List<String>>{
  'H-DER-08': [
    '곡선 위 점에서 접선 공식',
    '두 곡선이 접할 조건',
    '삼차곡선 접선 기울기',
    '포물선 접선의 절편',
    '삼차곡선 접선 계수의 합',
    '삼차곡선과 직선의 접촉 판정',
    '포물선과 직선의 접점',
  ],
  // Only concept branches 0/1 and tangency decision branch 2 are reachable.
  'H-DER-09': [
    '롤의 정리 가설',
    '평균값 정리 결론',
    '롤의 정리 적용 불가 반례',
    '롤과 평균값 정리 구별',
    '롤 적용과 내부점 확인',
    '롤의 정리 가설을 만족하는 함수 선택',
    '롤의 정리 역의 반례',
    '롤의 정리 이차함수 c 계산',
    '평균값 정리 이차함수 c 계산',
  ],
  // The function named RolleCubic reaches only its quadratic MVT fallback.
  'H-DER-10': [
    '도함수 양에서 음으로 극대 판정',
    '도함수 음에서 양으로 극소 판정',
    '삼차함수 극점의 x좌표',
    '이차함수 극솟값',
    '삼차함수 극댓값',
    '도함수 양수와 증가',
    '도함수 0이지만 극값 없음',
    '극값 후보인 임계점',
  ],
  'H-DER-11': [
    '도함수로 그래프 개형 읽기',
    '함수의 영점과 도함수의 영점',
    '닫힌 구간 최댓값 후보',
    '극대가 되는 x좌표',
    '극대에서 함숫값 계산',
    '증감으로 부등식 판단',
    '수평 직선과 평행한 접선',
    '닫힌 구간 최댓값과 최솟값',
  ],
  'H-DER-12': [
    '위치와 속도의 관계',
    '속도와 가속도의 관계',
    '위치식에서 속도 계산',
    '위치식에서 가속도 계산',
    '속도 0과 방향 전환',
    '이차함수 극솟값 종합',
    '순간변화율과 유한 구간 평균의 구별',
    '미분과 적분 주제 구별',
  ],
  'H-DER-13': [
    '곡선 밖 점과 미지 접점',
    '곡선 밖 점을 지나는 접선 조건',
    '포물선 밖 점의 접선 개수',
    '양의 기울기인 접선 선택',
    '주어진 점이 곡선 위인 경우',
    '곡선 밖인지 함숫값으로 확인',
    '접점 해와 서로 다른 직선 확인',
    '삼차곡선 밖 점의 조건식',
    '밖의 점을 접점으로 착각하는 오류',
    '포물선 밖 점의 수치 조건식',
  ],
  'H-DER-14': [
    '삼차곡선 접선 계수 계산',
    '주어진 기울기의 포물선 접선 절편',
    '수평 접선 두 개',
    '극값 없는 수평 접선',
    '접선 문제의 공통 조건식',
    '접선 개수가 바뀌는 중근 상황',
    '밖의 점 접선 개수의 방정식',
    '주어진 기울기의 접선 개수 조건',
  ],
  'H-DER-15': [
    '삼차함수 유형 분석의 초점',
    '삼차함수 극댓값과 극솟값',
    '삼차함수의 수평 변곡점',
    '도함수 판별식 양수',
    '극점 좌표에서 얻는 조건',
    '삼차함수 정지점 계산',
    '도함수 판별식 음수와 증가',
    '삼차함수 두 극값의 크기',
    '삼차함수 증가 구간',
    '계수가 주어진 삼차함수 극점',
  ],
  'H-DER-16': [
    '실근 개수의 기하적 의미',
    '두 극값 사이 높이의 실근 수',
    '극댓값보다 높은 수평선',
    '극댓값 높이에서 중근',
    '수평선으로 실근 수 분석',
    '삼중근의 서로 다른 실근 수',
    '실근 개수 분석 순서',
    '극값 없는 증가 삼차함수',
    '극솟값 높이에서 중근',
  ],
  'H-DER-17': [
    '극한 존재 개수',
    '연속 개수',
    '불연속 개수',
    '미분 가능 개수',
    '극한과 연속 개수의 합',
    '연속과 미분 가능 개수의 합',
    '불연속과 미분 가능 개수의 합',
    '극한과 미분 가능 개수의 합',
    '극한과 불연속 개수의 합',
    '연속과 불연속 개수의 합',
  ],
  'H-DER-04': [
    '거듭제곱 미분 공식',
    '상수배 미분 공식',
    '합과 차의 미분 공식',
    '상수항의 미분',
    '삼차 다항식 항별 미분',
    '사차 다항식 항별 미분',
    '오차 다항식 항별 미분',
    '전개 후 항별 미분',
    '다항식 미분계수 계산',
    '주어진 도함수로 함수 선택',
  ],
  'H-DER-05': [
    '두 함수 곱의 미분',
    '다항식 곱의 다른 풀이',
    '세 함수 곱의 미분',
    '곱의 미분 오류 찾기',
    '일차식 두 개의 곱',
    '거듭제곱과 일차식의 곱',
    '곱의 미분계수 계산',
  ],
  'H-DER-06-H3': [
    '몫의 미분 공식',
    '몫의 미분 부호 오류',
    '역수 함수 미분 공식',
    '일차식의 몫 미분',
    '거듭제곱의 역수 미분',
    '유리함수 미분계수 계산',
  ],
  'H-DER-07': [
    '합성함수 미분 공식',
    '치환한 연쇄법칙',
    '안쪽 미분 누락 오류',
    '일차식의 거듭제곱 미분',
    '이차식의 거듭제곱 미분',
    '합성함수 미분계수 계산',
  ],
  'H-DER-07-H3': ['일차식 거듭제곱의 역수 미분', '일차식 제곱근의 미분'],
  // Bank c1/c7, c2/c5, c6/constant computations are semantic duplicates.
  // Polynomial coefficient/degree changes within each family are parameters.
  'H-DER-02': [
    '도함수의 뜻',
    '도함수와 미분계수의 관계',
    '미분계수의 존재',
    '도함수를 구하는 방법',
    '상수함수의 도함수',
    '일차함수의 도함수',
    '거듭제곱의 도함수',
    '상수배 거듭제곱의 도함수',
    '이차 다항함수의 도함수',
    '삼차 다항함수의 도함수',
    '도함수의 값 계산',
    '도함수로 원래 함수 선택',
  ],
  'H-DER-18': [
    '원점과 두 점을 잇는 기울기',
    '평균변화율과 기준선',
    '기준선 위아래 위치',
    '두 순간변화율 비교',
    '접선과 할선 기울기 순서',
    '순간변화율의 극한 표현',
    '상수배와 평행이동의 변화율 비',
    '음수 좌표의 곱과 비 비교',
  ],
  // Five truth patterns vary answers, not the three comparisons being tested.
  'H-DER-19': ['변화율 비교 ㄱㄴㄷ 조합'],
  // _der3At: 0/7 and 1/6 share the same meaning; other branches stay separate.
  'H-DER-03': [
    '미분 가능이면 연속',
    '연속이지만 미분 불가능',
    '좌우 미분계수 판정',
    '다항함수의 미분 가능',
    '불연속이면 미분 불가능',
    '구간함수의 이음 조건',
  ],
  // _buildDer06: c1 and symbolic1..48 differ only in symbol names.
  'H-DER-06': ['몫의 미분 공식', '몫의 미분 분모', '역수의 미분 공식'],
  'H-DER-01': [
    '미분계수의 정의',
    '접선 기울기의 의미',
    '평균변화율과 순간변화율',
    '정의 형태의 극한 읽기',
    '뾰족점의 미분 불가능',
    '일차함수의 미분계수',
    '이차함수의 h 차분',
    '삼차함수의 h 차분',
    '이차함수의 중앙차분',
    '이차함수의 x→a 차분',
  ],
};

void main() {
  test('미분 01–19와 고3 확장 두 레벨을 모두 덮는다', () {
    expect(generatorTypes.keys.toSet(), {
      for (var n = 1; n <= 19; n++) 'H-DER-${n.toString().padLeft(2, '0')}',
      'H-DER-06-H3',
      'H-DER-07-H3',
    });
    expect(
      HighCalculusDerivativeTheoryPages.exampleTypes.keys.toSet(),
      generatorTypes.keys.toSet(),
    );
  });
  for (final entry in generatorTypes.entries) {
    if ({
      'H-DER-01',
      'H-DER-02',
      'H-DER-03',
      'H-DER-17',
      'H-DER-18',
      'H-DER-04',
      'H-DER-05',
      'H-DER-06',
      'H-DER-07',
      'H-DER-08',
      'H-DER-09',
      'H-DER-10',
      'H-DER-11',
      'H-DER-12',
      'H-DER-13',
      'H-DER-14',
      'H-DER-15',
      'H-DER-16',
      'H-DER-19',
    }.contains(entry.key)) {
      continue;
    }
    test('${entry.key} 출제 분기마다 예제가 끝에 한 개씩 있다', () {
      final pages = HighCalculusDerivativeTheoryPages.pagesFor(entry.key);
      final header = pages.indexWhere((p) => p.contains('【유형별 예제】'));
      expect(header, greaterThanOrEqualTo(0));
      expect(
        HighCalculusDerivativeTheoryPages.exampleTypes[entry.key],
        entry.value,
      );
      final tail = pages.sublist(header + 1);
      expect(tail.length, entry.value.length);
      for (var i = 0; i < tail.length; i++) {
        final mc = TheoryMcPage.tryParse(tail[i]);
        expect(mc, isNotNull);
        expect(mc!.badge, '유형별 예제 · ${entry.value[i]}');
        expect(mc.options.length, 5);
        expect(mc.options.toSet().length, 5);
        expect(mc.correctIndex, inInclusiveRange(0, 4));
        for (final step in ['①', '②', '③']) {
          expect(mc.explanation, contains(step));
        }
        expect(
          tail[i],
          isNot(matches(RegExp(r'습니다|입니다|해요|예요|한다\.|이다\.|½|\+−|1x'))),
        );
      }
    });
  }
  test('H-DER-01 신판 Word 고정 문항 18개가 모두 이식되었다', () {
    final problems = DerivativeFixedP1.forLevel('H-DER-01');
    expect(problems, hasLength(18));
    for (final problem in problems) {
      final options = <String>[
        for (final line in problem.question.split('\n'))
          if (RegExp(r'^\d+\.\s*(.+)$').firstMatch(line) case final match?)
            match.group(1)!,
      ];
      expect(options, hasLength(5));
      expect(options.toSet(), hasLength(5));
      expect(int.parse(problem.answer), inInclusiveRange(1, 5));
      expect(problem.explanation.trim(), isNotEmpty);
    }
  });

  test('H-DER-02 신판 Word 고정 문항 10개가 모두 이식되었다', () {
    final problems = DerivativeFixedP1.forLevel('H-DER-02');
    expect(problems, hasLength(10));
    for (final problem in problems) {
      final options = <String>[
        for (final line in problem.question.split('\n'))
          if (RegExp(r'^\d+\.\s*(.+)$').firstMatch(line) case final match?)
            match.group(1)!,
      ];
      expect(options, hasLength(5));
      expect(options.toSet(), hasLength(5));
      expect(int.parse(problem.answer), inInclusiveRange(1, 5));
      expect(problem.explanation.trim(), isNotEmpty);
    }
  });
}
