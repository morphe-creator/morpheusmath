import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_timeline.dart';

void main() {
  test('한국사 연표는 선사부터 대한민국까지 이어진다', () {
    final ids = HistoryTimeline.eras.map((e) => e.id).toList();
    expect(ids.first, 'prehistory');
    expect(ids.last, 'republic');
    expect(HistoryTimeline.eras.length, greaterThanOrEqualTo(8));
    for (final era in HistoryTimeline.eras) {
      expect(era.events, isNotEmpty);
      expect(era.backdrop, startsWith('assets/image/history/'));
    }
    expect(
      HistoryTimeline.eras
          .expand((e) => e.events)
          .any((e) => e.titleKo.contains('훈민정음')),
      isTrue,
    );
    expect(
      HistoryTimeline.eras
          .expand((e) => e.events)
          .any((e) => e.titleKo.contains('3·1')),
      isTrue,
    );
    expect(HistoryTimeline.sourceUrl, contains('contents.history.go.kr'));
  });

  test('고등학교 추가 사건은 수준값으로 구분되고 마크다운 표기가 없다', () {
    final events = HistoryTimeline.eras.expand((era) => era.events).toList();
    final highSchoolEvents = events
        .where((event) => event.isHighSchool)
        .toList();

    // 고등학교 연표는 콘텐츠 확장에 따라 늘어날 수 있다.
    expect(highSchoolEvents.length, greaterThanOrEqualTo(145));
    expect(
      highSchoolEvents.any((event) => event.titleKo.contains('묘청')),
      isTrue,
    );
    expect(
      highSchoolEvents.any((event) => event.titleKo.contains('임오군란')),
      isTrue,
    );
    expect(
      highSchoolEvents.any((event) => event.titleKo.contains('정전 협정')),
      isTrue,
    );
    for (final event in events) {
      expect(event.titleKo, isNot(contains('**')));
      expect(event.noteKo, isNot(contains('**')));
    }
  });

  test('기존 연대순 오류가 바로잡혀 있다', () {
    final earlyJoseon = HistoryTimeline.eras
        .firstWhere((era) => era.id == 'joseon-early')
        .events;
    final lateJoseon = HistoryTimeline.eras
        .firstWhere((era) => era.id == 'joseon-war')
        .events;

    expect(
      earlyJoseon.indexWhere((event) => event.yearKo == '1441'),
      lessThan(earlyJoseon.indexWhere((event) => event.yearKo == '1443')),
    );
    expect(
      lateJoseon.indexWhere((event) => event.yearKo == '1610'),
      lessThan(lateJoseon.indexWhere((event) => event.yearKo == '1636')),
    );
  });
}
