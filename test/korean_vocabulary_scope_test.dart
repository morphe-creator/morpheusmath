import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('범위 경로와 해석', () {
    expect(KoreanVocabularyScope.all.location, AppRoutes.koreanVocabulary);
    expect(
      KoreanVocabularyScope.elementary.location,
      '${AppRoutes.koreanVocabulary}?scope=elementary',
    );
    expect(
      KoreanVocabularyScope.secondary.location,
      '${AppRoutes.koreanVocabulary}?scope=secondary',
    );
    for (final scope in KoreanVocabularyScope.values) {
      expect(KoreanVocabularyScope.parse(scope.name), scope);
    }
    expect(KoreanVocabularyScope.parse(null), KoreanVocabularyScope.all);
    expect(KoreanVocabularyScope.parse('x'), KoreanVocabularyScope.all);
  });

  test('학년 띠 나누기: 초등 고학년만 초등, 중1~고3은 중·고등', () {
    for (final band in KoreanVocabularyTrainingBand.values) {
      final isElem = band == KoreanVocabularyTrainingBand.elementary5to6;
      expect(KoreanVocabularyScope.elementary.includesBand(band), isElem);
      expect(KoreanVocabularyScope.secondary.includesBand(band), !isElem);
      expect(KoreanVocabularyScope.all.includesBand(band), isTrue);
    }
  });

  Future<void> pumpScope(
    WidgetTester tester,
    KoreanVocabularyScope scope, {
    bool grade34 = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _entries(),
          scope: scope,
          initialGrade34: grade34,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('중·고등 범위: 3·4학년 · 초등 고학년 칩이 없고 중1부터 시작한다', (tester) async {
    await pumpScope(tester, KoreanVocabularyScope.secondary);

    expect(find.text('중·고등 어휘훈련소'), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-vocab-grade34')), findsNothing);
    expect(find.text('초등 고학년'), findsNothing);
    expect(find.text('중1학년'), findsWidgets);
    expect(find.text('고3학년'), findsWidgets);
    expect(find.byKey(const ValueKey('korean-vocab-expressions')), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-vocab-nonfiction')), findsOneWidget);
    expect(find.textContaining('중1학년 ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('초등 범위: 3·4학년 어휘로 시작하고 초등 고학년만 함께 있다', (tester) async {
    await pumpScope(tester, KoreanVocabularyScope.elementary, grade34: true);

    expect(find.text('초등 어휘훈련소'), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-vocab-grade34')), findsOneWidget);
    expect(find.text('3·4학년 어휘', skipOffstage: false), findsWidgets);
    expect(find.text('초등 고학년'), findsOneWidget);
    expect(find.text('중1학년'), findsNothing);
    expect(find.byKey(const ValueKey('korean-vocab-expressions')), findsNothing);
    expect(find.byKey(const ValueKey('korean-vocab-nonfiction')), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('초등 고학년'));
    await tester.pumpAndSettle();
    expect(find.textContaining('초등 고학년 ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('범위를 주지 않으면 예전처럼 전부 보인다', (tester) async {
    await pumpScope(tester, KoreanVocabularyScope.all);
    expect(find.text('국어 어휘훈련소'), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-vocab-grade34')), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-vocab-nonfiction')), findsOneWidget);
  });
}

List<KoreanVocabularyTrainingEntry> _entries() => [
  for (final band in KoreanVocabularyTrainingBand.values)
    for (final word in ['가게', '가격', '나무', '나라'])
      KoreanVocabularyTrainingEntry(
        id: 'scope-${band.name}-$word',
        band: band,
        word: word,
        meaning: '$word 뜻.',
        partOfSpeech: '명사',
        source: '시험',
        example: '$word 예문이다.',
      ),
];
