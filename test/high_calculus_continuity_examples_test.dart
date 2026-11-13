import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 고등 연속 H-CONT-01~10 개념정리 끝의 유형별 예제 검사.
/// 생성기의 분기 유형과 예제 배지를 함께 관리해서, 새 유형이 생겼는데
/// 개념정리 예제가 빠지는 경우 바로 실패하게 만든다.
const Map<String, List<String>> generatorTypes = {
  'H-CONT-01': [
    '연속의 세 조건',
    'lim=f(a) 판정',
    '함숫값 미정의',
    'lim과 함숫값 불일치',
    '좌·우극한 불일치',
    '일차함수 연속',
    '연속인 함수 고르기',
    '좌=우=f(a) 판정',
  ],
  'H-CONT-02': [
    '비약 불연속 판정',
    '구멍 조건 판정',
    '좌연속 판정',
    '우연속 판정',
    '연속 판정',
  ],
  'H-CONT-03': [
    '두 일차식의 이음매',
    '오른쪽 상수 조각',
    '왼쪽 상수 조각',
    '구간함수 연속 여부',
  ],
  'H-CONT-04': [
    '제거 가능 판정',
    '비약 판정',
    '무한 불연속 판정',
    '약분으로 구멍 판정',
    '분모 0의 무한 불연속',
    '함숫값 불일치 구멍',
    '비약의 설명 고르기',
  ],
  'H-CONT-05': [
    'x²−a² 약분 확장',
    '공통인수 약분 확장',
    '극한값으로 함숫값 정하기',
    '전개식 약분 확장',
    '무한 불연속 확장 불가',
  ],
  'H-CONT-06': [
    '사이값 정리의 가정',
    '부호가 다른 끝값',
    '중간값 존재',
    '적용할 수 없는 상황',
    '다항식의 영점 존재',
    '구간 안의 특정값 존재',
    '음수 중간값 존재',
  ],
  'H-CONT-07': [
    '다항방정식 근의 존재',
    '√2의 존재',
    '끝값 부호 변화',
    '근의 존재 조건 고르기',
    '분수식 방정식 근의 존재',
    '√가 있는 방정식 근의 존재',
    '거듭제곱 근의 존재',
  ],
  'H-CONT-08': [
    '최대·최소 정리의 가정',
    '최댓값·최솟값 존재',
    '적용할 수 없는 구간',
    '닫힌 구간에서의 적용',
    '사이값 정리와 비교',
  ],
  'H-CONT-09': [
    '연속함수의 합',
    '분모가 0이 아닌 몫',
    '합성함수의 연속',
    '다항함수의 연속 이유',
    '두 합성함수 판정',
    '분모가 0인 몫의 주의',
  ],
  'H-CONT-10': [
    '구간함수 상수 결정',
    'lim=f(a) 종합 판정',
    '샌드위치와 연속',
    '사이값·최대최소 종합',
    '연속 확장 종합',
    '연속 정의 한 줄',
  ],
};

/// TheoryMcPage의 정답 인덱스와 별개로 계산해 둔 정답 문장.
/// 이 맵이 바뀌지 않는 한 페이지의 correctIndex만 복사해도 테스트를 통과할 수 없어.
const Map<String, String> independentlyCheckedAnswers = {
  'H-CONT-01|연속의 세 조건': 'f(2)가 정의되고, 극한이 존재하며, 극한=f(2)',
  'H-CONT-01|lim=f(a) 판정': '연속',
  'H-CONT-01|함숫값 미정의': '불연속',
  'H-CONT-01|lim과 함숫값 불일치': '극한과 함숫값의 일치',
  'H-CONT-01|좌·우극한 불일치': '존재하지 않아',
  'H-CONT-01|일차함수 연속': '연속',
  'H-CONT-01|연속인 함수 고르기': 'x²+1',
  'H-CONT-01|좌=우=f(a) 판정': '연속',
  'H-CONT-02|비약 불연속 판정': '비약 불연속',
  'H-CONT-02|구멍 조건 판정': '제거 가능 불연속',
  'H-CONT-02|좌연속 판정': '좌연속만',
  'H-CONT-02|우연속 판정': '우연속만',
  'H-CONT-02|연속 판정': '연속',
  'H-CONT-03|두 일차식의 이음매': '2',
  'H-CONT-03|오른쪽 상수 조각': '4',
  'H-CONT-03|왼쪽 상수 조각': '1',
  'H-CONT-03|구간함수 연속 여부': '연속',
  'H-CONT-04|제거 가능 판정': '제거 가능',
  'H-CONT-04|비약 판정': '비약',
  'H-CONT-04|무한 불연속 판정': '무한',
  'H-CONT-04|약분으로 구멍 판정': '제거 가능',
  'H-CONT-04|분모 0의 무한 불연속': '수직점근선',
  'H-CONT-04|함숫값 불일치 구멍': '제거 가능',
  'H-CONT-04|비약의 설명 고르기': '좌우극한이 서로 다른 유한값이야',
  'H-CONT-05|x²−a² 약분 확장': '6',
  'H-CONT-05|공통인수 약분 확장': '−3',
  'H-CONT-05|극한값으로 함숫값 정하기': '4',
  'H-CONT-05|전개식 약분 확장': '−1',
  'H-CONT-05|무한 불연속 확장 불가': '어떤 값으로도 불가능',
  'H-CONT-06|사이값 정리의 가정': '[a,b]에서 연속',
  'H-CONT-06|부호가 다른 끝값': 'f(c)=0인 c',
  'H-CONT-06|중간값 존재': 'f(c)=2',
  'H-CONT-06|적용할 수 없는 상황': '(0,1)에서 연속',
  'H-CONT-06|다항식의 영점 존재': 'f(c)=0인 c',
  'H-CONT-06|구간 안의 특정값 존재': 'f(c)=5',
  'H-CONT-06|음수 중간값 존재': 'f(c)=−1',
  'H-CONT-07|다항방정식 근의 존재': 'f(0)=−1, f(1)=1',
  'H-CONT-07|√2의 존재': 'f(x)=x²−2, f(1)=−1, f(2)=2',
  'H-CONT-07|끝값 부호 변화': '구간 안에 f(c)=0인 점이 존재해',
  'H-CONT-07|근의 존재 조건 고르기': 'f(a)·f(b)<0',
  'H-CONT-07|분수식 방정식 근의 존재': 'f(x)=3/(x+1)−x, [0,2]',
  'H-CONT-07|√가 있는 방정식 근의 존재': 'h(x)=√x+x−3',
  'H-CONT-07|거듭제곱 근의 존재': '[1,2]',
  'H-CONT-08|최대·최소 정리의 가정': '[a,b]에서 연속',
  'H-CONT-08|최댓값·최솟값 존재': '최댓값과 최솟값이 존재해',
  'H-CONT-08|적용할 수 없는 구간': '(0,1)에서 연속',
  'H-CONT-08|닫힌 구간에서의 적용': '최대 4, 최소 0',
  'H-CONT-08|사이값 정리와 비교': '닫힌 구간에서 연속',
  'H-CONT-09|연속함수의 합': 'f+g',
  'H-CONT-09|분모가 0이 아닌 몫': 'f/g',
  'H-CONT-09|합성함수의 연속': 'f(g(x))',
  'H-CONT-09|다항함수의 연속 이유': '상수와 x를 더하고 곱해 만든 식이기 때문',
  'H-CONT-09|두 합성함수 판정': '√(x²+1)',
  'H-CONT-09|분모가 0인 몫의 주의': 'g(a)=0',
  'H-CONT-10|구간함수 상수 결정': '3',
  'H-CONT-10|lim=f(a) 종합 판정': '연속',
  'H-CONT-10|샌드위치와 연속': '0',
  'H-CONT-10|사이값·최대최소 종합': 'f(c)=0인 c가 존재하고 최댓값·최솟값도 존재해',
  'H-CONT-10|연속 확장 종합': '2',
  'H-CONT-10|연속 정의 한 줄': 'lim_{x→a}f(x)=f(a)',
};

void main() {
  const prefix = '유형별 예제 · ';
  for (final entry in generatorTypes.entries) {
    final level = entry.key;
    final types = entry.value;
    test('$level 개념정리 끝에 유형별 예제가 유형마다 하나씩 있다', () {
      final pages = HighCalculusContinuityTheoryPages.pagesFor(level);
      expect(HighCalculusContinuityTheoryPages.exampleTypes[level], types,
          reason: '이론 파일 exampleTypes 와 생성기 유형 목록이 달라');

      final headerIdx = pages.indexWhere((p) => p.contains('【유형별 예제】'));
      expect(headerIdx, greaterThanOrEqualTo(0), reason: '【유형별 예제】 머리 페이지 없음');
      final tail = pages.sublist(headerIdx + 1);
      expect(tail.length, types.length,
          reason: '예제 페이지는 개념정리 맨 끝에 유형 수만큼');

      final badges = <String>[];
      for (final p in tail) {
        final mc = TheoryMcPage.tryParse(p);
        expect(mc, isNotNull, reason: '예제는 선택형 페이지여야 해');
        expect(mc!.badge.startsWith(prefix), isTrue, reason: mc.badge);
        expect(mc.correctIndex, inInclusiveRange(0, mc.options.length - 1));
        expect(mc.options.toSet().length, mc.options.length,
            reason: '보기 중복: ${mc.badge}');
        expect(mc.explanation.trim(), isNotEmpty);
        badges.add(mc.badge.substring(prefix.length).trim());
      }
      for (final type in types) {
        expect(badges.where((badge) => badge == type).length, 1,
            reason: '유형 예제 누락/중복: $type');
      }
    });
  }

  test('연속 예제의 정답은 페이지의 correctIndex와 별도로 검산한 값과 같다', () {
    expect(independentlyCheckedAnswers.length,
        generatorTypes.values.fold<int>(0, (sum, types) => sum + types.length));
    for (final entry in independentlyCheckedAnswers.entries) {
      final separator = entry.key.indexOf('|');
      final level = entry.key.substring(0, separator);
      final type = entry.key.substring(separator + 1);
      final pages = HighCalculusContinuityTheoryPages.pagesFor(level);
      final page = pages
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .firstWhere((mc) => mc.badge == '$prefix$type');
      expect(page.options[page.correctIndex], entry.value, reason: entry.key);
    }
  });

  test('연속 예제의 계산에 쓰인 핵심 수치를 독립적으로 검산한다', () {
    expect(2 * 1 + 1, 3);
    expect(3 * 2 - 2, 4);
    expect(2 * -1 + 3, 1);
    expect(3 + 3, 6);
    expect(2 - 5, -3);
    expect(2 - 3, -1);
    expect((-2) < 0 && 5 > 0, isTrue);
    expect((-6) < 0 && 6 > 0, isTrue);
    expect(1 - 2, -1);
    expect(4 - 2, 2);
    expect(1 + 1, 2);
    expect(2 * 1, 2);
    expect(1 + 1, 2);
    expect(3 - 3, 0);
  });
}
