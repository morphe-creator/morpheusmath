import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_training_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_unit_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('어휘 이용권: 종이색과 배포 안내, 잔액 부족 상태를 표시한다', (tester) async {
    final prefs = await _walletPrefs(red: 0, blue: 10);
    await _pumpTree(tester, prefs);
    await tester.tap(find.byKey(const ValueKey('korean-vocab-tree-pass')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    final dialog = tester.widget<AlertDialog>(find.byKey(const ValueKey('learningPassConfirmation')));
    expect(dialog.backgroundColor, const Color(0xFFFFFBF4));
    final confirm = tester.widget<FilledButton>(find.byKey(const ValueKey('korean-vocab-tree-pass-confirm')));
    expect(confirm.onPressed, isNull);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(prefs.getInt(StorageKeys.redStars), 0);
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test('초성 트리 총괄평가는 가지 전체를 쓰고 5개 미만이면 다음 가지와 합친다', () {
    final assessments = KoreanVocabularyTrainingRepository.treeAssessments(
      _sampleEntries(),
    );
    final giyeok = assessments.firstWhere((item) => item.initial == 'ㄱ');
    expect(giyeok.sourceInitials, ['ㄱ', 'ㄴ']);
    expect(giyeok.entries, hasLength(8));
    expect(
      giyeok.entries.map((entry) => entry.word).toSet(),
      _sampleEntries().map((entry) => entry.word).toSet(),
    );

    final nieun = assessments.firstWhere((item) => item.initial == 'ㄴ');
    expect(nieun.sourceInitials, ['ㄴ', 'ㄱ']);
    expect(nieun.entries, hasLength(8));
  });

  testWidgets('초성 가지를 누르면 사전 예문이 열린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final entries = _sampleEntries();

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: entries,
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('korean-vocab-initial-ㄱ')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-node-kv:elementary5to6:ㄱ:1')),
      findsOneWidget,
    );
    expect(find.text('가건물'), findsNothing);
    expect(find.textContaining('묶음'), findsNothing);
    expect(find.byKey(const ValueKey('korean-vocab-review')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-vocab-wrong-note')),
      findsOneWidget,
    );

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.byKey(const ValueKey('korean-vocab-start-practice')),
      findsOneWidget,
    );
    expect(find.text('연습 시작'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('초등 고학년 · 가건물 · 가구')).style?.color,
      SocialStudyChrome.ink,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('korean-vocab-concept-word')),
        matching: find.text('가건물'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('korean-vocab-concept-note')),
        matching: find.text('가건물은 임시로 지은 건물이다.'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-concept-next')));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('korean-vocab-concept-word')),
        matching: find.text('가게'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-start-practice')));
    await tester.pump();
    final prompt = find.text('다음 낱말의 뜻으로 알맞은 것을 골라 보자.');
    final opened = DateTime.now().add(const Duration(seconds: 20));
    while (prompt.evaluate().isEmpty && DateTime.now().isBefore(opened)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump();
    }
    expect(prompt, findsOneWidget);

    final navigator = Navigator.of(
      tester.element(find.byType(KoreanVocabularyUnitScreen)),
    );
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('korean-vocab-initial-ㄴ')));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('korean-vocab-node-kv:elementary5to6:ㄴ:1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-node-kv:elementary5to6:ㄱ:1')),
      findsNothing,
    );
    expect(find.text('가건물'), findsNothing);
  });

  testWidgets('마지막 묶음을 통과하면 같은 UI의 트리 총괄평가가 열린다', (tester) async {
    const lastUnit = 'kv:elementary5to6:ㄱ:1';
    const assessmentId = 'kv:elementary5to6:ㄱ:assessment';
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({lastUnit: 2}),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _sampleEntries(),
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final node = find.byKey(
      const ValueKey('korean-vocab-assessment-$assessmentId'),
    );
    expect(node, findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('korean-vocab-assessment-lock-$assessmentId'),
      ),
      findsNothing,
    );
    expect(find.text('총괄평가'), findsOneWidget);
    expect(find.text('ㄱ·ㄴ 통합 · 8개 범위'), findsOneWidget);

    await tester.tap(node);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('초등 고학년 · ㄱ·ㄴ 총괄평가'), findsOneWidget);
    expect(find.text('1/8'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-vocab-practice-question')),
      findsOneWidget,
    );
  });

  test('낮은 점수는 높은 별을 덮지 않는다', () async {
    SharedPreferences.setMockInitialValues({});
    const played = 'kv:elementary5to6:ㄱ:1';
    final first = await KoreanVocabularyStars.recordPractice(
      stageId: played,
      correct: 10,
      total: 10,
    );
    expect(first, 3);
    final second = await KoreanVocabularyStars.recordPractice(
      stageId: played,
      correct: 1,
      total: 10,
    );
    expect(second, 0);
    expect((await KoreanVocabularyStars.readAll())[played], 3);

    const fresh = 'kv:elementary5to6:ㄴ:1';
    final missed = await KoreanVocabularyStars.recordPractice(
      stageId: fresh,
      correct: 0,
      total: 4,
    );
    expect(missed, 0);
    expect((await KoreanVocabularyStars.readAll())[fresh], 0);
  });

  testWidgets('푼 묶음에는 랭크와 별이 있고 안 푼 묶음에는 빈 별만 있다', (tester) async {
    const played = 'kv:elementary5to6:ㄱ:1';
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({played: 3}),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _sampleEntries(),
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(ValueKey('korean-vocab-grade-$played')), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('korean-vocab-stars-$played')),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsNWidgets(3),
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-initial-ㄴ')));
    await tester.pump();

    const fresh = 'kv:elementary5to6:ㄴ:1';
    expect(find.byKey(ValueKey('korean-vocab-grade-$fresh')), findsNothing);
    expect(find.text('S'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('korean-vocab-stars-$fresh')),
        matching: find.byIcon(Icons.star_border_rounded),
      ),
      findsNWidgets(3),
    );
  });

  testWidgets('상단에 만능별과 파란별이 있고 처음 묶음은 파란별이 들지 않아', (tester) async {
    final prefs = await _walletPrefs(red: 4, blue: 3);
    await _pumpTree(tester, prefs);

    expect(find.text('만능별 4'), findsOneWidget);
    expect(find.text('파란별 3'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 3, reason: '처음 2개 묶음은 무료');
    expect(prefs.getInt(StorageKeys.redStars), 4);

    Navigator.of(tester.element(find.byType(KoreanVocabularyUnitScreen))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('파란별 3'), findsOneWidget);
  });

  testWidgets('복습을 열면 파란별이 하나 줄어', (tester) async {
    final prefs = await _walletPrefs(red: 4, blue: 3);
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-review')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(prefs.getInt(StorageKeys.redStars), 4);
  });

  testWidgets('처음 묶음은 파란별이 없어도 열리고 복습은 파란별이 없으면 열리지 않아', (tester) async {
    final prefs = await _walletPrefs(red: 2, blue: 0);
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-review')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanVocabularyUnitScreen), findsNothing);
    expect(find.text('파란별이 부족해.'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
    expect(find.text('파란별 0'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
  });

  testWidgets('즐겨찾기에서 문제 수를 정하면 즐겨찾기 단어만 무작위 출제한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabFavorites: jsonEncode([
        'tree-가건물',
        'tree-가게',
        'tree-가격',
        'tree-가구',
      ]),
    });
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _sampleEntries(),
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('korean-vocab-favorites')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-vocab-favorites-start')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-favorites-start')),
    );
    await tester.pump();
    expect(find.text('출제 문제 수'), findsOneWidget);
    expect(find.text('즐겨찾기한 단어 4개 중 몇 문제를 출제할까?'), findsOneWidget);

    await tester.tap(find.text('4문제'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('즐겨찾기 출제'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('korean-vocab-review-pick-choice')),
    );
    await tester.pump();
    expect(find.text('줄기가 있는 식물.'), findsNothing);
  });

  testWidgets('연습문제는 좁은 화면에서도 문제 왼쪽, 보기 오른쪽으로 높이를 채운다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> pump(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: KoreanVocabularyQuizScreen(
            band: KoreanVocabularyTrainingBand.elementary5to6,
            entries: _sampleEntries().take(4).toList(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    await pump(const Size(1280, 800));
    expect(tester.takeException(), isNull);
    final question = tester.getRect(
      find.byKey(const ValueKey('korean-vocab-practice-question')),
    );
    final choices = tester.getRect(
      find.byKey(const ValueKey('korean-vocab-practice-choices')),
    );
    expect(choices.left, greaterThan(question.right - 1));
    expect((question.top - choices.top).abs(), lessThan(4));
    expect((question.height - choices.height).abs(), lessThan(4));
    expect(question.height, greaterThan(360));
    final first = tester.getRect(find.text('①'));
    final second = tester.getRect(find.text('②'));
    final third = tester.getRect(find.text('③'));
    expect((first.top - second.top).abs(), lessThan(8));
    expect(second.left, greaterThan(first.left));
    expect(third.top, greaterThan(first.top + 40));

    final choiceHeight = choices.height;
    await tester.tap(find.text('①'));
    await tester.pump();
    expect(find.text('예문'), findsOneWidget);
    final example = tester.getRect(find.text('예문'));
    expect(example.left, greaterThanOrEqualTo(question.left - 1));
    expect(example.right, lessThanOrEqualTo(question.right + 1));
    expect(
      tester
          .getRect(find.byKey(const ValueKey('korean-vocab-practice-choices')))
          .height,
      closeTo(choiceHeight, 1),
    );

    await pump(const Size(400, 800));
    expect(tester.takeException(), isNull);
    final phoneQuestion = tester.getRect(
      find.byKey(const ValueKey('korean-vocab-practice-question')),
    );
    final phoneChoices = tester.getRect(
      find.byKey(const ValueKey('korean-vocab-practice-choices')),
    );
    expect(phoneChoices.left, greaterThan(phoneQuestion.right - 1));
    expect((phoneQuestion.top - phoneChoices.top).abs(), lessThan(4));
    expect((phoneQuestion.height - phoneChoices.height).abs(), lessThan(4));
    expect(phoneQuestion.height, greaterThan(360));
  });

  testWidgets('초성 필기는 좁은 화면에서도 문제 왼쪽, 필기판 오른쪽으로 둔다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> openAt(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: KoreanVocabularyQuizScreen(
            band: KoreanVocabularyTrainingBand.elementary5to6,
            entries: _sampleEntries(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      for (var step = 0; step < 5; step++) {
        await tester.tap(find.text('①'));
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey('korean-vocab-practice-next')),
        );
        await tester.pump();
      }
    }

    Future<void> expectWritingSideBySide() async {
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('korean-vocab-practice-writing')),
        findsOneWidget,
      );
      final question = tester.getRect(
        find.byKey(const ValueKey('korean-vocab-practice-question')),
      );
      final writing = tester.getRect(
        find.byKey(const ValueKey('korean-vocab-practice-writing')),
      );
      expect(writing.left, greaterThan(question.right - 1));
      expect(writing.top, lessThan(question.bottom));
      expect(question.top, lessThan(writing.bottom));
      expect(find.text('초성 :'), findsOneWidget);
    }

    await openAt(const Size(400, 800));
    await expectWritingSideBySide();

    tester.view.physicalSize = const Size(768, 1024);
    await tester.pump();
    await expectWritingSideBySide();
  });
}

Future<SharedPreferences> _walletPrefs({
  required int red,
  required int blue,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.yellowStars: 0,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpTree(WidgetTester tester, SharedPreferences prefs) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: _sampleEntries(),
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

List<KoreanVocabularyTrainingEntry> _sampleEntries() {
  return [
    _entry('가건물', '임시로 지은 건물.', '가건물은 임시로 지은 건물이다.'),
    _entry('가게', '물건을 파는 집.', '가게는 물건을 파는 집이다.'),
    _entry('가격', '물건의 값.', '가격은 물건의 값이다.'),
    _entry('가구', '집 안에서 쓰는 기구.', '가구는 집 안에서 쓰는 기구이다.'),
    _entry('나무', '줄기가 있는 식물.', '나무는 줄기가 있는 식물이다.'),
    _entry('나라', '일정한 영토와 사람을 가진 사회.', '나라는 일정한 영토와 사람을 가진 사회이다.'),
    _entry('나이', '살아 온 햇수.', '나이는 살아 온 햇수이다.'),
    _entry('나침', '방향을 재는 기구.', '나침은 방향을 재는 기구이다.'),
  ];
}

KoreanVocabularyTrainingEntry _entry(
  String word,
  String meaning,
  String example,
) {
  return KoreanVocabularyTrainingEntry(
    id: 'tree-$word',
    band: KoreanVocabularyTrainingBand.elementary5to6,
    word: word,
    meaning: meaning,
    partOfSpeech: '명사',
    source: '시험',
    example: example,
  );
}
