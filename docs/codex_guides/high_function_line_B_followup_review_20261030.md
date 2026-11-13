# 고등 함수 B 지침 재검토 후 보수 결과

## 이번 수정
- H-FN-30 역함숫값에서 계수를 구하는 문항: f⁻¹(8+3v)=3으로 조건을 맞춰 a=2+v가 성립하도록 수정.
- H-FN-30 함수와 역함수 교점: 기울기가 2+v일 때 절편을 −(1+v)(4+2v)로 맞춰 x=4+2v가 성립하도록 수정. 증가하는 일차함수라는 설명도 명시.
- 위 계수 문제와 두 함숫값에서 계수를 찾는 문제의 오답 후보를 수정. 정답과 같은 오답 때문에 수치 변형이 출제에서 제외되던 현상 해소.
- H-FN-23~30 유형별 예제 66개를 지침의 서로 다른 문제·보기·계산 풀이로 교체. 유형 제목만 바뀌던 동일 문항 제거.
- 예제 개수: 23=9, 24=6, 25=6, 26=13, 27=11, 28=6, 29=6, 30=9.
- H-FN-26~30 OX를 설명 사이에 2개·1개·2개로 배치.
- 상수함수 계수, 항등함수 합성, 합성 조건과 반복, 역함수 계산 순서, 종합 판정 순서 설명 페이지 추가.
- B3 문구·오답 보기 보수. 함수모형 예제의 >를 →로 수정하고 정의역·공역의 모호한 조건을 명시.
- 예제 교체로 어미 중복과 길이를 채우는 상투적 부연도 제거. 다른 영역의 읽기에 지장 없는 길이 조정 문구는 일괄 수정하지 않음.

## 검증
- flutter test: 8개 파일, 총 27개 검사 통과.
  - high_function_b_revision_regression_test.dart (2)
  - high_function_examples_test.dart (1)
  - high_function_theory_test.dart (15)
  - high_function_theory_tone_test.dart (1)
  - high_function_general_review_test.dart (2)
  - high_function_quality_balance_test.dart (1)
  - high_function_application_types_test.dart (4)
  - high_function_generator_tone_test.dart (1)
- 신규 회귀 검사는 생성된 문제에서 수치를 추출해 계수와 교점 정답을 독립 계산한다. 세 수치 변형의 출제 여부도 확인한다.
- 예제 개수·문항 중복·보기 중복·정답 길이 편향 40% 이하 및 OX 배치를 검사했다.
- 수정한 4개 Dart 파일 flutter analyze: 오류 0, 경고 3(미사용 함수), info 24(문자열 보간 중괄호). 분석 명령 종료 코드는 경고로 1이다.
- 실제 디바이스의 글자 잘림·오버플로우·그래프 배치는 이번 검사에서 직접 확인하지 않았다.

## 전체 지침에서 아직 남은 차이
- B6 종합 생성기는 9개 분기를 가지지만 분류 종합 대신 함수 아닌 대응 찾기, 정의역·치역이 주어진 일대일대응 대신 단순 계수 계산 등이 남아 있다. 이번에 교체한 종합 예제와 모든 생성기 분기가 의미상 완전히 일치한다고 볼 수 없다.
- 따라서 이번 수정 항목의 테스트 통과를 B0~B6 전체 완료로 해석하면 안 된다. B6 복합형 문제 구성 및 실제 화면 검수가 후속 확인 대상이다.

## 백업
- high_function_theory_pages.dart.bak_20261030d
- high_function_problem_generator.dart.bak_20261030i
- high_function_examples_test.dart.bak_20261030a

기존 백업과 다른 작업의 수정은 덮어쓰지 않았다.
