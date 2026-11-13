중1 과학 v5 (심화 단계 추가) 소스
- sci_build.py : 빌더 v5 (src_v4 의 sci_build.py 에 심화 단계 지원을 이식. 개념 > 연습 > 실전 > 심화, 문항별 commentary(핵심 개념, 풀이 전략, 함정, 풀이), ADVANCED 배열, JSON advanced)
- v5common.py  : 실전→심화 분리(split_exam), 난이도 표기 정리, 정답 위치 균형(rebalance), 심화 문항 생성기(make_adv)
- u01_data.py ... u07_data.py : 단원별 데이터(원본 v3/v4 데이터 + 하단 v5 블록의 ADVANCED)
실행: python u0N_data.py <출력폴더>   (환경변수 FIG_DIR 로 인포그래픽 PNG 폴더 지정, 기본값은 박스 경로)
인포그래픽 94개는 기존 파일(infographics\*.png)을 그대로 연결한다.
