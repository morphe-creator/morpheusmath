import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_progress_title.dart';

void main() {
  test('M-ST 개념 제목은 진도별 학년·단원·칸 번호를 쓴다', () {
    const expected = {
      'M-ST-01': '중1 자료의 정리와 해석 Lv1 — 자료 읽기',
      'M-ST-11': '중1 자료의 정리와 해석 Lv2 — 줄기와 잎 그림',
      'M-ST-02': '중1 자료의 정리와 해석 Lv3 — 도수분포표',
      'M-ST-03': '중1 자료의 정리와 해석 Lv4 — 히스토그램',
      'M-ST-12': '중1 자료의 정리와 해석 Lv5 — 도수분포다각형',
      'M-ST-04': '중1 자료의 정리와 해석 Lv6 — 상대도수',
      'M-ST-05': '중3 통계 Lv1 — 평균',
      'M-ST-06': '중3 통계 Lv2 — 중앙값과 최빈값',
      'M-ST-07': '중3 통계 Lv3 — 분산',
      'M-ST-08': '중3 통계 Lv4 — 표준편차',
      'M-ST-09': '중3 통계 Lv5 — 분산·표준편차 비교',
      'M-ST-10': '중3 통계 Lv6 — 산점도와 상관관계',
    };
    for (final entry in expected.entries) {
      expect(
        MiddleStatisticsTheoryPages.headerTitle(entry.key),
        entry.value,
        reason: entry.key,
      );
      expect(theoryTitleFromProgressLane(entry.key), entry.value);
    }
  });
}
