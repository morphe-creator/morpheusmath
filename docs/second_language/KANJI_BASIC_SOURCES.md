# 기초 한자 확장 — 획순·읽기 검증 및 출처

- 대상: 기존 시범 1단원(5자)은 그대로 유지. `kanji_basic_part1.json`은 2~16단원 75자, `kanji_basic_part2.json`과 `kanji_basic_part3.json`은 17~32단원 80자. 누적 32단원, 160자.
- 획순 좌표 출처: [KanjiVG r20250816](https://github.com/KanjiVG/kanjivg/releases/tag/r20250816), Ulrich Apel 및 KanjiVG 기여자, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). 일본어 기본자 SVG의 획 경로를 순서대로 추출해 곡선을 점으로 샘플링하고, 좌표를 학습 캔버스에 맞게 비례 정규화·반올림했다. 동일 조건 배포 의무는 그 파생 획 좌표에 적용하며, 독립 작성한 한국어 해설·예시 선정이나 앱 코드 전체에 적용한다는 의미가 아니다. 각 데이터 파일에도 출처·라이선스·변경 내용을 보존했다.
- [EDRDG KANJIDIC2](https://www.edrdg.org/wiki/KANJIDIC_Project.html)의 첫 획수 필드, 강희 부수 및 대표 읽기를 교차 검증했다. 155자 1,126획의 좌표 범위·유일 ID·5자 단원 구성을 검사했고, 대표 일본어 예시 155개의 표기-읽기 쌍을 [EDRDG JMdict](https://www.edrdg.org/wiki/Main_Page.html)에서 모두 확인했다. (실제 뜻·쓰임의 한국어 설명은 독립 작성했다.)
- [JLPT 공식 안내](https://www.jlpt.jp/e/faq/index.html)에 따라 급수 배지는 앱 내부 학습 순서의 안내이며, 시험기관이 공개한 확정 한자 목록이 아니다.
