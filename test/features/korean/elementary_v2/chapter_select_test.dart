// 챕터 고르기 화면: 학년·학기 탭, 단원 카드 상태(다 했어요/놀러 가기/잠김), 8해상도 × 1.0/1.3 오버플로 0,
// 코스 흐름(고르기 → 챕터 → 돌아오기 → 완료 표시).
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';
import 'responsive_overflow_test.dart' show walkChapter;

void _clean(WidgetTester t, String where) {
  final e = t.takeException();
  expect(e, isNull, reason: '오버플로/예외: $where');
}

void main() {
  setUpAll(loadFonts);

  final someDone = {kSchoolHelloChapter.id, kJamoChapter.id, kSignpostChapter.id};

  for (final size in sizes) {
    for (final scale in scales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @${scale}x';
      testWidgets('챕터 고르기 오버플로 0: $label', (tester) async {
        ElemKoChapter? opened;
        await pumpAt(tester, ChapterSelectScreen(completed: someDone, onOpen: (c) => opened = c), size, scale: scale);
        _clean(tester, '$label 시작');
        expectKeyVisible(tester, 'select-title', where: label);
        expectKeyVisible(tester, 'select-progress', where: label);
        expect(find.byKey(const ValueKey('unit-state-1-1-01-done')), findsOneWidget);
        expect(find.byKey(const ValueKey('unit-state-1-1-03-open')), findsOneWidget);
        expect(find.byKey(const ValueKey('unit-state-1-1-04-locked')), findsOneWidget);
        expectKeyVisible(tester, 'unit-card-1-1-01', where: '$label 첫 카드');
        final landscape = size.width > size.height;
        if (landscape) {
          // 가로 화면은 학기 6단원이 스크롤 없이 한 화면에 보인다.
          for (var u = 1; u <= 6; u++) {
            expectKeyVisible(tester, 'unit-card-1-1-0$u', where: '$label 카드 $u');
          }
        }
        for (final t in kElemKoTerms) {
          await tapKey(tester, 'term-tab-${t.code}');
          _clean(tester, '$label 탭 ${t.code}');
          expect(find.byKey(ValueKey('unit-card-${t.code}-01')), findsOneWidget);
          expectKeyVisible(tester, 'unit-title-${t.code}-01', where: '$label ${t.code} 제목');
        }
        await tapKey(tester, 'term-tab-2-1');
        await tapKey(tester, 'unit-card-2-1-02');
        expect(opened, isNull, reason: '잠긴 단원은 열리지 않는다');
        expectKeyVisible(tester, 'select-locked-hint', where: '$label 잠김 안내');
        _clean(tester, '$label 잠김 안내');
        await tapKey(tester, 'unit-card-2-1-01');
        expect(opened, same(kStoryOrderChapter));
        _clean(tester, '$label 열기');
      });
    }
  }

  testWidgets('모두 열기(unlockAll)면 잠긴 카드가 없다', (tester) async {
    await pumpAt(tester, const ChapterSelectScreen(unlockAll: true), previewTablet);
    expect(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.endsWith('-locked')), findsNothing);
  });

  testWidgets('코스: 고르기 → 챕터 → 돌아오기 → 끝까지 하면 다 했어요', (tester) async {
    final finished = <String>[];
    await pumpAt(tester, ElemKoCourse(onChapterCompleted: (c, r) => finished.add(c.unitCode)), previewPhone);
    expect(find.byKey(const ValueKey('unit-state-1-1-02-locked')), findsOneWidget);
    await tapKey(tester, 'unit-card-1-1-01');
    expect(find.byKey(const ValueKey('chapter-header')), findsOneWidget);
    expectKeyVisible(tester, 'chapter-close');
    await tapKey(tester, 'chapter-close');
    expect(find.byKey(const ValueKey('chapter-select')), findsOneWidget);
    await tapKey(tester, 'unit-card-1-1-01');
    await walkChapter(tester, kSchoolHelloChapter, 'course 1-1-01');
    expect(finished, ['1-1-01']);
    await tapKey(tester, 'chapter-close');
    expect(find.byKey(const ValueKey('unit-state-1-1-01-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('unit-state-1-1-02-open')), findsOneWidget);
    _clean(tester, 'course');
  });
}
