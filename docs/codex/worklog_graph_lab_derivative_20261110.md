# 그래프 연구소 — 삼차·사차 도함수 겹쳐 보기 + 계수 직접 입력 (2026-11-10)

요청(사용자 t1543u): 삼차·사차함수 그래프 연구소에 (1) '도함수 추가' 버튼으로 도함수 y=f′(x)를 기존 그래프 위에 겹쳐 그리기, (2) 0.5씩 바꾸는 방식에 더해 계수 a,b,c,d(사차는 e까지)를 직접 입력하는 칸.

## 원래 구조 (작업 전)
- 화면: `lib/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart` (`FunctionGraphLabScreen.<kind>`), 허브 `graph_lab_hub_screen.dart`
- 모델: `lib/features/math_training/domain/graph_lab_models.dart` (`GraphLabKind` 10종: linear/quadratic/cubic/absolute/rational/radical/exponential/log/trig/circle, `GraphLabParams` a,b,c,d,p,q…, 예측 문제 은행)
- 그리기: `presentation/graph_lab/widgets/function_curve_painter.dart` (CustomPainter, 좌표면 ±8)
- 삼차(cubic)만 있었고 사차는 없었음. 계수 조절은 ＋/− 버튼(0.5 단위, a는 −3~3 칸, d는 1 단위)뿐이었고 직접 입력은 없었음.
- 삼차 계수 표기는 `graphNum`을 써서 0.5 단위 밖의 값(예: 1/3)을 소수 첫째 자리로 잘라 보여 줌 → 직접 입력용으로 새 표기 함수 사용.

## 바꾼 파일 (백업 .bak_20261110z, 같은 폴더)
- `lib/features/math_training/domain/graph_lab_models.dart` — `GraphLabKind.quartic` 추가, `GraphLabParams.e`(상수항) 추가(copyWith·==·hashCode 포함), 사차 eval/식/설명/예측 6문제(F1~F6), `polyCoeffs(kind)`, 삼차 식·설명을 정확 표기(`graphLabExactNum`)로 교체, 연구소 목록(polynomials)에 사차 추가
- `lib/features/math_training/presentation/graph_lab/function_graph_lab_screen.dart` — `.quartic` 생성자, 삼차·사차 조작판에 계수 입력칸 + '도함수 추가/숨기기' 버튼 + 도함수 설명 상자, 범례(도함수 y = f′(x), 극대·극소 점), 삼차·사차 ＋/− 버튼을 직접 입력한 값(1/3 등)에서도 가까운 칸으로 가도록 보정, 스테퍼 표기 정확화
- `lib/features/math_training/presentation/graph_lab/widgets/function_curve_painter.dart` — `showDerivative` 추가: 도함수 곡선(주황), 극대·극소 점(빨강 점 + '극대/극소' 글자), f′의 x축 통과점(속 빈 원) 및 연결 점선
- `lib/features/math_training/presentation/graph_lab/graph_lab_chrome.dart` — 도함수·극값 색 2개 추가
- `lib/features/math_training/presentation/graph_lab/graph_lab_hub_screen.dart` — 사차 카드 경로, 부제 '일차 · 이차 · 삼차 · 사차', 4장이라 가로 배치 기준 폭 720→960
- `lib/core/router/app_router.dart` — `/math-graph-lab/quartic` 경로 (CRLF 유지)
- `lib/features/math_training/domain/graph_practice_layout.dart` — switch에 quartic 추가
- 새 파일: `lib/features/math_training/domain/polynomial_graph_lab.dart`(입력 해석·다항식 표기·도함수·실근·극값·변곡점·설명 줄, Flutter 비의존), `lib/features/math_training/presentation/graph_lab/widgets/polynomial_coefficient_inputs.dart`(입력칸 위젯)
- 새 테스트: `test/polynomial_graph_lab_test.dart`(22개), `test/graph_lab_polynomial_ui_test.dart`(9개)
- 임시 확인용 `test/_tmp_shot_test.dart`(그림 파일로 곡선·점 확인용)는 확인 뒤 바탕 화면\모페스쿨\보관\docs_창고_20261110\_tmp_shot_test.dart_graphlab 로 옮김(삭제 아님)

## 새 기능 동작
- 삼차·사차 연구소 탐구 모드: ＋/− 버튼 아래에 '계수를 직접 입력해 보세요' 칸(a,b,c,d / 사차는 e까지). 정수·소수·분수(-1/2, 3/4, .25, 유니코드 − 포함) 허용. 범위 −20~20.
  - 숫자 아님/분수 분모 비어 있음/분모 0/범위 밖 → 빨간 안내 문구, 그래프는 직전 값 유지.
  - 최고차항 a=0 → '최고차항의 계수 a는 0이 될 수 없어요…' 안내, 적용 안 함.
  - 버튼과 입력칸 양방향 동기화(버튼을 누르면 칸 글자가 바뀌고 오류도 사라짐, 초기화도 반영). 1/3 처럼 칸 사이 값에서 ＋/−는 가장 가까운 0.5 칸으로.
- '도함수 추가' 버튼: 누르면 도함수 y=f′(x)가 주황색으로 겹쳐 그려지고, 범례에 '도함수 y = f′(x)'·'극대·극소 점'이 뜨며, 아래에 f′(x) 식·극대/극소 좌표·변곡점(교과서 용어는 아니지만 읽기 편해서 쓴다는 설명) 안내가 나옴. 버튼은 '도함수 숨기기'로 바뀌고 다시 누르면 숨김. 예측 모드에서는 그려지지 않음.
- 극대·극소는 f′(x)=0 이면서 f′ 부호가 바뀌는 점만 표시(예: x³은 f′(0)=0이어도 극값 없음, 사차 4x⁴−x³의 중근 x=0도 제외).
- 사차함수 연구소 신설: 시작식 y = x⁴ − 2x²(극소 둘·극대 하나가 바로 보임), 기준 y=x⁴, 예측 문제 6개.
- 식은 실제 위첨자(x³, x⁴)로 표기, 캐럿(^) 텍스트 없음.

## 테스트 기록 (flutter test만 사용, dart test 미사용)
1. `flutter test test/polynomial_graph_lab_test.dart test/graph_lab_polynomial_ui_test.dart` → 새 로직 22개 통과, 화면 6개 통과 / **2개 실패**
   - 원인: 테스트 코드의 문제(앱 오류 아님). 조작판(ListView)이 길어 아래 입력칸을 만지면 위쪽 ＋/− 버튼이 화면 밖으로 밀려 만질 수 없었고, 화면에 없는 위젯은 만들어지지 않아 찾지 못함.
   - 고침: 테스트에서 아래→위로 굴려 찾는 도우미(_reveal) 추가, 버튼·입력칸 동기화 테스트는 조작판이 한 화면에 다 보이는 큰 가로 화면(3000×2400)으로 실행.
2. 새 테스트 + 기존 그래프 연구소 테스트(layout, params, plot_size, graph_practice_layout) 함께 실행 → 68개 중 1개 실패(위 동기화 테스트, 같은 원인) 나머지(기존 테스트 전부 포함) 통과
3. 수정 후 같은 6개 파일 재실행 → **69개 전부 통과** (All tests passed)
- 예측 은행 규칙 테스트(정답이 혼자 가장 긴 보기 30% 이하, 모든 종류 순회)도 사차 포함해 통과.

## flutter analyze (1회, 전체)
- 결과: error 0, warning 0, info 1014(기존 프로젝트 전체의 오래된 info). 이번에 건드린 파일에서 나온 항목 없음.

## 남은 문제 / 확인할 점
- 실제 기기·에뮬레이터 화면은 보지 못함(테스트 환경 글꼴은 네모로 나옴). 곡선·점 그림은 임시 렌더로만 확인. `q` 후 `flutter run`으로 앱을 다시 켜서 그래프 연구소 > 삼차/사차 화면 확인 필요(핫리로드 불충분).
- 도함수 표시는 삼차·사차에만 넣음. 이차 등은 입력 구조가 달라 이번에는 제외.
- 사차는 y축 ±11 밖으로 치솟는 부분을 그리지 않아 가파른 곡선은 위아래에서 끊겨 보일 수 있음(삼차와 같은 방식).
- 허브 '다항함수 연구동'에 카드가 4장이 되어 폭 960 미만에서는 세로로 쌓임.
- git commit 하지 않음(사용자 확인 전).
