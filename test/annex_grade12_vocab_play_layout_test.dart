import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const phone = Size(360, 800);
  const landscape = Size(1280, 720);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('낱말 뒤집기 카드', () {
    testWidgets('360x800에서는 2열로 크게 나오고 넘치지 않는다', (tester) async {
      await _show(tester, phone, _matchSession());
      _expectCardColumns(tester, 2);
      for (var i = 0; i < 8; i++) {
        final rect = tester.getRect(find.byKey(Key('annex-vocab-card-$i')));
        expect(rect.width, greaterThanOrEqualTo(110), reason: 'card $i');
        expect(rect.height, greaterThanOrEqualTo(110), reason: 'card $i');
        _expectOnScreen(tester, find.byKey(Key('annex-vocab-card-$i')), phone);
      }
      final label = tester.widget<Text>(
        find.byKey(const Key('annex-vocab-card-text-0')),
      );
      expect(label.style!.fontSize, greaterThanOrEqualTo(20));
      expect(tester.takeException(), isNull);
    });

    testWidgets('1280x720에서는 4열로 크게 나오고 넘치지 않는다', (tester) async {
      await _show(tester, landscape, _matchSession());
      _expectCardColumns(tester, 4);
      for (var i = 0; i < 8; i++) {
        final rect = tester.getRect(find.byKey(Key('annex-vocab-card-$i')));
        expect(rect.width, greaterThanOrEqualTo(110), reason: 'card $i');
        expect(rect.height, greaterThanOrEqualTo(110), reason: 'card $i');
        _expectOnScreen(
          tester,
          find.byKey(Key('annex-vocab-card-$i')),
          landscape,
        );
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('글자 카드 맞추기 보기 배치', () {
    testWidgets('360x800 4보기는 위아래 배치와 2행 2열이고 넘치지 않는다', (tester) async {
      await _show(tester, phone, _syllableSession(optionCount: 4));
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-stack')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-side')),
        findsNothing,
      );
      _expectQuestionAboveOptions(tester);
      _expectTwoRowGrid(tester, optionCount: 4, columns: 2);
      _expectSyllableOnScreen(tester, phone, optionCount: 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('360x800 6보기는 위아래 배치와 2행 3열이고 넘치지 않는다', (tester) async {
      await _show(tester, phone, _syllableSession(optionCount: 6));
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-stack')),
        findsOneWidget,
      );
      _expectQuestionAboveOptions(tester);
      _expectTwoRowGrid(tester, optionCount: 6, columns: 3);
      _expectSyllableOnScreen(tester, phone, optionCount: 6);
      expect(tester.takeException(), isNull);
    });

    testWidgets('1280x720 4보기는 좌우 배치와 2행 2열이고 넘치지 않는다', (tester) async {
      await _show(tester, landscape, _syllableSession(optionCount: 4));
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-side')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-stack')),
        findsNothing,
      );
      _expectQuestionLeftOfOptions(tester);
      _expectTwoRowGrid(tester, optionCount: 4, columns: 2);
      _expectSyllableOnScreen(tester, landscape, optionCount: 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('1280x720 6보기는 좌우 배치와 2행 3열이고 넘치지 않는다', (tester) async {
      await _show(tester, landscape, _syllableSession(optionCount: 6));
      expect(
        find.byKey(const Key('annex-vocab-syllable-layout-side')),
        findsOneWidget,
      );
      _expectQuestionLeftOfOptions(tester);
      _expectTwoRowGrid(tester, optionCount: 6, columns: 3);
      _expectSyllableOnScreen(tester, landscape, optionCount: 6);
      expect(tester.takeException(), isNull);
    });
  });
}

AnnexVocabSession _matchSession() {
  final pool = AnnexGrade12Vocab.questionEntries(3);
  final fallback = AnnexGrade12Vocab.questionEntries(2);
  final target = pool.firstWhere((entry) => entry.word == '떡국');
  final question = AnnexVocabActivities.buildOne(
    target: target,
    kind: AnnexVocabActivityKind.cardMatch,
    pool: pool,
    fallback: fallback,
  );
  expect(question, isNotNull);
  expect(question!.pairs, hasLength(4));
  return AnnexVocabSession([question]);
}

AnnexVocabSession _syllableSession({required int optionCount}) {
  final pool = AnnexGrade12Vocab.questionEntries(3);
  final target = pool.firstWhere((entry) => entry.word == '떡국');
  final slots = annexSyllableBlocks(target.word);
  const extras = ['떡', '국', '설', '날', '만', '두', '밥'];
  final blocks = <String>[...slots];
  for (final block in extras) {
    if (blocks.length >= optionCount) break;
    if (!blocks.contains(block)) blocks.add(block);
  }
  return AnnexVocabSession([
    AnnexVocabQuestion(
      id: '${target.id}-syllable',
      kind: AnnexVocabActivityKind.syllableBlocks,
      target: target,
      choices: const [],
      answer: slots.join(' '),
      prompt: target.childMeaning,
      syllableSlots: slots,
      syllablePool: blocks.take(optionCount).toList(growable: false),
    ),
  ]);
}

Future<void> _show(
  WidgetTester tester,
  Size size,
  AnnexVocabSession session,
) async {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: AnnexGrade12VocabPlayScreen(levelNumber: 3, session: session),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void _expectCardColumns(WidgetTester tester, int columns) {
  final first = tester.getRect(find.byKey(const Key('annex-vocab-card-0')));
  final nextRow = tester.getRect(find.byKey(Key('annex-vocab-card-$columns')));
  expect((first.top - nextRow.top).abs(), greaterThan(8));
  for (var i = 1; i < columns; i++) {
    final rect = tester.getRect(find.byKey(Key('annex-vocab-card-$i')));
    expect((rect.top - first.top).abs(), lessThan(2), reason: 'card $i');
    expect(rect.left, greaterThan(first.left + 8));
  }
}

void _expectQuestionAboveOptions(WidgetTester tester) {
  final slot = tester.getRect(find.byKey(const Key('annex-vocab-slot-0')));
  final options = tester.getRect(
    find.byKey(const Key('annex-vocab-syllable-options')),
  );
  expect(slot.bottom, lessThanOrEqualTo(options.top + 1));
}

void _expectQuestionLeftOfOptions(WidgetTester tester) {
  final slot = tester.getRect(find.byKey(const Key('annex-vocab-slot-0')));
  final options = tester.getRect(
    find.byKey(const Key('annex-vocab-syllable-options')),
  );
  expect(slot.right, lessThanOrEqualTo(options.left + 1));
}

void _expectTwoRowGrid(
  WidgetTester tester, {
  required int optionCount,
  required int columns,
}) {
  final rects = [
    for (var i = 0; i < optionCount; i++)
      tester.getRect(find.byKey(Key('annex-vocab-block-$i'))),
  ];
  final tops = _unique(rects.map((rect) => rect.top));
  final lefts = _unique(rects.map((rect) => rect.left));
  expect(tops, hasLength(2));
  expect(lefts, hasLength(columns));
  final firstRow = rects
      .where((rect) => (rect.top - tops.first).abs() <= 2)
      .length;
  expect(firstRow, columns);
}

void _expectSyllableOnScreen(
  WidgetTester tester,
  Size size, {
  required int optionCount,
}) {
  _expectOnScreen(tester, find.byKey(const Key('annex-vocab-slot-0')), size);
  _expectOnScreen(
    tester,
    find.byKey(const Key('annex-vocab-syllable-options')),
    size,
  );
  for (var i = 0; i < optionCount; i++) {
    _expectOnScreen(tester, find.byKey(Key('annex-vocab-block-$i')), size);
  }
}

void _expectOnScreen(WidgetTester tester, Finder finder, Size size) {
  final matches = finder.evaluate();
  expect(matches, isNotEmpty, reason: '$finder');
  for (final element in matches) {
    final box = element.renderObject! as RenderBox;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    expect(rect.width, greaterThan(0));
    expect(rect.height, greaterThan(0));
    expect(rect.left, greaterThanOrEqualTo(-0.5));
    expect(rect.top, greaterThanOrEqualTo(-0.5));
    expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
    expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
  }
}

List<double> _unique(Iterable<double> values) {
  final unique = <double>[];
  for (final value in values) {
    if (unique.every((item) => (item - value).abs() > 2)) {
      unique.add(value);
    }
  }
  unique.sort();
  return unique;
}
