# IQ측정실 문항 구성 조사 (2026-11-25, Asia/Seoul)

공개 웹페이지만 보았다. 어떤 사이트의 문항·선지·그림도 베끼지 않는다. 모페스쿨 문항은 기존 생성기와 새로 쓴 원래 문항만 쓴다. 이 방은 유형 연습실이며, 표준화 자료가 없어 IQ 숫자를 내지 않는다.

## 본 출처

1. Mensa International, *Mensa IQ Challenge*  
   https://www.mensa.org/mensa-iq-challenge/  
   35문항, 25분, 뒤로 갈수록 어려워진다. 오락용이며 가입 자격이 되지 않는다고 명시한다.

2. Mensa in Deutschland, *Online-IQ-Rätsel*  
   https://www.mensa.de/about/membership/online-iq-test/  
   33문항, 최대 20분. 과제 1은 글자 수열, 2–8은 수 수열, 9–26은 도형 열 완성(일부는 빈칸이 둘), 27–33은 행렬. 페이지 스스로 정식 IQ 검사가 아니라고 밝힌다. (과제 개수 가름은 같은 날 페이지 구조를 센 2차 정리와 같다: https://www.iqmog.com/blog/iq-test-questions , https://acisiq.com/mensa-germany-iq-test)

3. IQtonics, *How Our IQ Test Works* (2026-10-15 검토)  
   https://iqtonics.com/en/methodology  
   40문항, 20분, 난이도 1→9로 올라간다. 채점 문항 37개의 영역 비는 패턴 14(행렬·그림 유추·완성이 포함, 약 38%), 공간 7(약 19%), 작업기억 7(약 19%), 수 추론 6(약 16%), 논리 3(약 8%).

4. LMU TDB2Online, *Raven Standard Progressive Matrices*  
   https://psytest.psy.med.uni-muenchen.de/tdb2online/en:dokumentation:raven_standard_progressive_matrices  
   SPM은 5개 세트(A–E)×12문항=60문항. 세트 안에서는 어려워지고, 다음 세트 처음은 다시 쉽다(순환 학습 설계). 매뉴얼은 시간 제한 없는 power test를 권한다. 시간 제한을 두면 앞 세트의 어려운 문항에 매달리는 사람과 뒤로 건너뛰는 사람의 점수가 어긋난다고 적혀 있다.

5. Pearson Assessments, Raven's SPM / SPM Plus 제품 안내  
   https://www.pearsonassessments.com/en-us/Store/Professional-Assessments/Cognition-%26-Neuro/Raven%27s-Standard-Progressive-Matrices-%28SPM%29-and-Raven%27s-Standard-Progressive-Matrices-Plus-%28SPM-Plus%29/p/100000504  
   완료 시간: Untimed, 개인·집단 약 20–45분.

6. brainScreener IQ test  
   https://brainonbnb.com/brainscreener/iq  
   40문항, 안내 시간 약 25–30분. 행렬, 수 수열, 언어 유추, 논리의 네 영역. 뒤로 갈수록 어려워진다.

7. Cortextest 메인 검사 소개  
   https://cortextest.com/  
   40문항, 45분. 행렬·수열·수 계열·유추·회전·집합 논리·라틴 제곱 등. 난이도가 크게 올라간다.

8. 참고(형식 정리, 문항 미복제)  
   https://www.iqmog.com/blog/iq-test-questions  
   Mensa Norway 온라인(test.mensa.no)도 35문항·25분·3×3 시각 행렬·보기 6개로 자주 정리된다. 본 조사는 그 공식 문항을 열거나 베끼지 않았다.

## 유형과 난이도에서 본 것

- 시각 행렬(Raven 스타일, Mensa 온라인 연습)이 가장 흔하다.
- 그다음이 수열(수·도형 열), 그림 유추, 공간(회전·뒤집기·접기·맞추기), 규칙/논리, 다른 것 찾기이다.
- 온라인 혼합 검사는 언어 유추·작업기억을 넣기도 한다. 모페스쿨은 언어 능력·짧게 보여 주는 기억이 아니라 비언어 도형·규칙 연습이므로, 기존 8유형(행렬/수열/유추/다른 것 찾기/회전/접기/규칙/대칭)을 유지하고 유형을 늘리지 않는다. 「규칙」은 숫자 기호 수열이며 어휘 문제는 넣지 않는다.
- 난이도 신호: 앞부분은 규칙이 하나(회전만, 개수만), 중간은 규칙이 둘, 뒷부분은 규칙이 셋 이상이거나 겹침·대각·예외가 섞인다. Mensa Challenge·APM·여러 40문항 사이트는 **통째로 오름차순**이다. SPM의 세트마다 다시 쉬워지는 순환은 쓰지 않는다.
- 시간: 공개 온라인 연습은 20–25분(또는 40문항 기준 20–45분)이 흔하다. 다만 대표적인 비언어 검사인 SPM은 원래 시간 제한이 없다. 그래서 시간 제한은 켤 수 있게만 두고, 기본값은 끈다(기본 끄면 25분).

## 모페스쿨 40문항 구성

검사 길이는 흔한 온라인 40문항을 따른다. 난이도는 **5단계 × 단계당 8문항**, 1→5단계로만 올라간다. 단계 안에서도 뒤 4문항이 앞 4문항보다 조금 더 어렵게 놓는다.

유형 비는 IQtonics의 채점 문항에서 작업기억·말 문제를 빼고, 그 자리를 행렬·공간(회전·접기·대칭)·수열에 나눈 값이다. Mensa 독일 퀴즈와 Raven에서 행렬·수열이 큰 몫을 차지하는 점도 반영했다.

| 유형 | 1단계 | 2단계 | 3단계 | 4단계 | 5단계 | 합계 | 비율 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 행렬 | 2 | 2 | 2 | 2 | 2 | 10 | 25% |
| 수열 | 1 | 1 | 2 | 1 | 1 | 6 | 15% |
| 유추 | 1 | 1 | 1 | 1 | 1 | 5 | 12.5% |
| 다른 것 찾기 | 1 | 1 | 1 | 1 | 0 | 4 | 10% |
| 회전 | 1 | 1 | 1 | 1 | 1 | 5 | 12.5% |
| 접기 | 1 | 0 | 1 | 1 | 1 | 4 | 10% |
| 규칙 | 1 | 1 | 0 | 0 | 1 | 3 | 7.5% |
| 대칭 | 0 | 1 | 0 | 1 | 1 | 3 | 7.5% |
| 합계 | 8 | 8 | 8 | 8 | 8 | 40 | 100% |

문항 은행은 유형×5단계 칸마다 생성기+고정 문항으로 서로 다른 문항을 30개 이상 둔다. 한 세션에서는 같은 줄기(내용 지문)를 반복하지 않고, 시드가 다르면 은행에서 다른 문항을 고르도록 한다.

결과에는 맞힌 수, **도달 단계**(1단계부터 8문항 중 4문항 이상을 연속으로 맞힌 가장 높은 단계), 단계별·유형별 맞힌 수만 보여 준다. IQ 점수·백분위는 내지 않는다.
