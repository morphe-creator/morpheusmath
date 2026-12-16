import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_unlock.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _band = KoreanVocabularyTrainingBand.elementary5to6;

String _id(String initial, int index) => 'kv:${_band.name}:$initial:$index';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('마지막 칸이 5개보다 적으면 앞 칸에 합친다', () {
    List<int> sizes(int count) => KoreanVocabularyTrainingRepository.treeUnits(
      _words(count),
    ).map((unit) => unit.entries.length).toList();

    test('12개는 10+2 대신 한 칸(12개)이 된다', () {
      expect(sizes(12), [12]);
      final units = KoreanVocabularyTrainingRepository.treeUnits(_words(12));
      expect(units.single.index, 1);
      expect(units.single.entries.first.word, _words(12).first.word);
      expect(units.single.entries.last.word, _words(12).last.word);
    });

    test('마지막 칸이 정확히 5개면 나눈 채로 둔다', () {
      expect(sizes(15), [10, 5]);
      expect(sizes(25), [10, 10, 5]);
    });

    test('마지막 칸이 4개 이하이면 앞 칸이 최대 14개가 된다', () {
      expect(sizes(14), [14]);
      expect(sizes(24), [10, 14]);
      expect(sizes(31), [10, 10, 11]);
    });

    test('칸이 하나뿐이면 5개보다 적어도 그대로다', () {
      expect(sizes(3), [3]);
      expect(sizes(10), [10]);
    });

    test('앞 칸들의 번호와 묶음은 그대로다', () {
      final merged = KoreanVocabularyTrainingRepository.treeUnits(_words(24));
      final plain = KoreanVocabularyTrainingRepository.treeUnits(
        _words(24),
        minTailSize: 0,
      );
      expect(plain.map((u) => u.entries.length), [10, 10, 4]);
      expect(merged.map((u) => u.index), [1, 2]);
      expect(
        merged.first.entries.map((e) => e.id),
        plain.first.entries.map((e) => e.id),
      );
    });

    test('mergedTails는 없어진 칸 번호와 합쳐 담은 칸 번호를 돌려준다', () {
      final tails = KoreanVocabularyTrainingRepository.mergedTails(_words(24));
      expect(tails, hasLength(1));
      expect(tails.single.initial, 'ㄱ');
      expect(tails.single.removedIndex, 3);
      expect(tails.single.targetIndex, 2);
      expect(
        KoreanVocabularyTrainingRepository.mergedTails(_words(25)),
        isEmpty,
      );
      expect(
        KoreanVocabularyTrainingRepository.mergedTails(_words(3)),
        isEmpty,
      );
    });

    test('숙제 단원 찾기는 없어진 칸 번호를 앞 칸으로 이어 준다', () {
      final entries = _words(12);
      final removedAlias = KoreanVocabularyHomework.findUnit(
        entries,
        _id('ㄱ', 2),
      );
      expect(removedAlias, isNotNull);
      expect(removedAlias!.unit.index, 1);
      expect(removedAlias.unit.entries, hasLength(12));
      expect(KoreanVocabularyHomework.findUnit(entries, _id('ㄱ', 3)), isNull);
    });

    test('실제 어휘 데이터도 모든 낱말이 한 번씩 들어가고 꼬리가 5개 미만이 아니다', () async {
      final entries = await KoreanVocabularyTrainingRepository.load();
      for (final band in KoreanVocabularyTrainingBand.values) {
        final bandEntries = entries.where((e) => e.band == band).toList();
        final units = KoreanVocabularyTrainingRepository.treeUnits(bandEntries);
        final assessments = KoreanVocabularyTrainingRepository.treeAssessments(
          bandEntries,
        );
        expect(
          units.expand((u) => u.entries).map((e) => e.id).toSet(),
          bandEntries.map((e) => e.id).toSet(),
        );
        final byInitial = <String, List<KoreanVocabularyTreeUnit>>{};
        for (final unit in units) {
          byInitial.putIfAbsent(unit.initial, () => []).add(unit);
        }
        for (final branch in byInitial.values) {
          if (branch.length > 1) {
            expect(branch.last.entries.length, greaterThanOrEqualTo(5));
          }
        }
        expect(
          assessments.map((assessment) => assessment.initial).toSet(),
          byInitial.keys.toSet(),
        );
        for (final assessment in assessments) {
          final primaryWords = byInitial[assessment.initial]!
              .expand((unit) => unit.entries)
              .map((entry) => entry.word)
              .toSet();
          expect(
            assessment.entries.map((entry) => entry.word).toSet(),
            containsAll(primaryWords),
          );
          expect(assessment.entries.length, greaterThanOrEqualTo(5));
        }
      }
    });
  });

  group('순차 해금', () {
    final units = KoreanVocabularyTrainingRepository.treeUnits(_words(30));

    bool open(
      int index, {
      Map<String, int> stars = const {},
      Set<String> direct = const {},
      bool unlockAll = false,
      bool pass = false,
    }) => KoreanVocabularyUnlock.isUnitOpen(
      band: _band,
      unit: units[index - 1],
      stars: stars,
      directUnlocks: direct,
      unlockAll: unlockAll,
      passOwned: pass,
    );

    test('처음 두 묶음은 풀지 않아도 열려 있고 세 번째는 잠겨 있다', () {
      expect(StarEconomy.freeLessonChapterCount, 2);
      expect(open(1), isTrue);
      expect(open(2), isTrue);
      expect(open(3), isFalse);
    });

    test('앞 묶음에서 별 2개 이상을 얻어야 다음 묶음이 열린다', () {
      expect(open(3, stars: {_id('ㄱ', 2): 0}), isFalse);
      expect(open(3, stars: {_id('ㄱ', 2): 1}), isFalse);
      expect(open(3, stars: {_id('ㄱ', 2): 2}), isTrue);
      expect(open(3, stars: {_id('ㄱ', 2): 3}), isTrue);
      expect(open(3, stars: {_id('ㄱ', 1): 3}), isFalse);
    });

    test('이미 풀어 본 묶음은 별이 적어도 계속 열려 있다', () {
      expect(open(3, stars: {_id('ㄱ', 3): 0}), isTrue);
    });

    test('이미 푼 묶음·만능별로 직접 연 묶음·관리자는 열려 있다', () {
      expect(open(3, stars: {_id('ㄱ', 3): 1}), isTrue);
      expect(open(3, direct: {_id('ㄱ', 3)}), isTrue);
      expect(open(3, unlockAll: true), isTrue);
    });

    test('다른 초성의 기록은 이 초성의 잠금을 풀지 않는다', () {
      expect(open(3, stars: {_id('ㄴ', 2): 3}), isFalse);
    });

    test('학습 자유이용권이 있으면 기록이 없어도 모든 묶음이 열린다', () {
      for (var i = 1; i <= units.length; i++) {
        expect(open(i), i <= 2, reason: '이용권 없이 $i번 묶음');
        expect(open(i, pass: true), isTrue, reason: '이용권으로 $i번 묶음');
      }
    });

    test('직접 해금 값은 학년 이용권 가격을 기준으로 한 만능별이다', () {
      expect(_band.treePassRedCost, 150);
      expect(KoreanVocabularyUnlock.directUnlockCost(_band, 3), 100);
      expect(
        KoreanVocabularyUnlock.directUnlockCost(
          KoreanVocabularyTrainingBand.high3,
          20,
        ),
        35,
      );
      expect(
        ContentProgression.directUnlockCost(
          wholeTreeCost: StarEconomy.socialTreePassRedCost,
          activeContentCount: 100,
        ),
        10,
      );
    });

    test('학년별 이용권 가격', () {
      expect(
        KoreanVocabularyTrainingBand.values.map((b) => b.treePassRedCost),
        [150, 200, 230, 260, 300, 330, 350],
      );
      expect(
        KoreanVocabularyTrainingBand.values.map((b) => b.treePassStorageKey),
        hasLength(7),
      );
      expect(
        KoreanVocabularyTrainingBand.values
            .map((b) => b.treePassStorageKey)
            .toSet(),
        hasLength(7),
      );
    });
  });

  group('기존 진행 이전', () {
    test('합쳐져 없어진 칸의 별·직접 해금 기록이 앞 칸으로 옮겨 간다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.koreanVocabStars: jsonEncode({
          _id('ㄱ', 3): 3,
          _id('ㄱ', 2): 1,
          _id('ㄴ', 1): 2,
        }),
        StorageKeys.directContentUnlocksV1: [_id('ㄱ', 3), 'other-stage'],
      });
      final prefs = await SharedPreferences.getInstance();
      final entries = [..._words(24), ..._words(4, initialSyllable: '나')];

      await KoreanVocabularyUnlock.migrate(prefs, entries);

      final stars =
          (jsonDecode(prefs.getString(StorageKeys.koreanVocabStars)!) as Map)
              .cast<String, Object?>();
      expect(stars.containsKey(_id('ㄱ', 3)), isFalse);
      expect(stars[_id('ㄱ', 2)], 3);
      expect(stars[_id('ㄴ', 1)], 2);
      final direct = ContentProgression.directUnlockIds(prefs);
      expect(direct.contains(_id('ㄱ', 3)), isFalse);
      expect(direct.contains(_id('ㄱ', 2)), isTrue);
      expect(direct.contains('other-stage'), isTrue);

      final before = prefs.getString(StorageKeys.koreanVocabStars);
      await KoreanVocabularyUnlock.migrate(prefs, entries);
      expect(prefs.getString(StorageKeys.koreanVocabStars), before);
    });

    test('순차 해금 전에 공부한 묶음은 그 앞 묶음까지 열린 채로 남는다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.koreanVocabStars: jsonEncode({_id('ㄱ', 4): 1}),
      });
      final prefs = await SharedPreferences.getInstance();
      final entries = _words(45);

      await KoreanVocabularyUnlock.migrate(prefs, entries);

      final direct = ContentProgression.directUnlockIds(prefs);
      expect(direct, containsAll([_id('ㄱ', 3), _id('ㄱ', 4)]));
      expect(direct.contains(_id('ㄱ', 5)), isFalse);
      expect(prefs.getBool(StorageKeys.koreanVocabSequentialMigratedV1), isTrue);

      final units = KoreanVocabularyTrainingRepository.treeUnits(entries);
      final stars = <String, int>{_id('ㄱ', 4): 1};
      bool isOpen(int i) => KoreanVocabularyUnlock.isUnitOpen(
        band: _band,
        unit: units[i - 1],
        stars: stars,
        directUnlocks: direct,
      );
      expect(isOpen(3), isTrue);
      expect(isOpen(4), isTrue);
      expect(isOpen(5), isFalse, reason: '4번이 별 1개라 5번은 아직 잠겨 있다');
      stars[_id('ㄱ', 4)] = 2;
      expect(isOpen(5), isTrue, reason: '4번에서 별 2개를 얻으면 5번이 열린다');
      expect(units, hasLength(5));
    });

    test('이전은 한 번만 한다: 이후에 새로 푼 묶음은 건너뛰어 열리지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final entries = _words(45);
      await KoreanVocabularyUnlock.migrate(prefs, entries);
      expect(ContentProgression.directUnlockIds(prefs), isEmpty);
      await prefs.setString(
        StorageKeys.koreanVocabStars,
        jsonEncode({_id('ㄱ', 4): 1}),
      );
      await KoreanVocabularyUnlock.migrate(prefs, entries);
      expect(ContentProgression.directUnlockIds(prefs), isEmpty);
    });
  });

  group('트리 화면', () {
    testWidgets('세 번째 묶음에는 자물쇠가 있고 앞의 두 묶음에는 없다', (tester) async {
      final prefs = await _walletPrefs(red: 300, blue: 3);
      await _pumpTree(tester, prefs);

      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsOneWidget);
      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 1)}')), findsNothing);
      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 2)}')), findsNothing);
    });

    testWidgets('잠긴 묶음을 누르면 만능별 해금 안내가 뜨고 파란별은 빠지지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 300, blue: 3);
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('묶음 바로 열기'), findsOneWidget);
      expect(find.text('만능별 100개로 열기'), findsOneWidget);
      expect(find.byType(KoreanVocabularyUnitScreen), findsNothing);
      expect(prefs.getInt(StorageKeys.blueStars), 3);
      expect(prefs.getInt(StorageKeys.redStars), 300);
    });

    testWidgets('만능별이 모자라면 해금 버튼이 눌리지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 99, blue: 3);
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final button = tester.widget<FilledButton>(
        find.byKey(const ValueKey('korean-vocab-unlock-confirm')),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('만능별로 열면 만능별만 빠지고 묶음이 열린다', (tester) async {
      final prefs = await _walletPrefs(red: 300, blue: 3);
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('korean-vocab-unlock-confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(prefs.getInt(StorageKeys.redStars), 200);
      expect(prefs.getInt(StorageKeys.blueStars), 3);
      expect(ContentProgression.directUnlockIds(prefs), contains(_id('ㄱ', 3)));
      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsNothing);
    });

    testWidgets('앞 묶음 별이 1개면 잠긴 채이고 2개면 자물쇠가 사라진다', (tester) async {
      final one = await _walletPrefs(red: 0, blue: 3, extra: _starsOn2(1));
      await _pumpTree(tester, one);
      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsOneWidget);
    });

    testWidgets('앞 묶음에서 별 2개를 얻으면 다음 묶음이 열린다', (tester) async {
      final prefs = await _walletPrefs(red: 0, blue: 3, extra: _starsOn2(2));
      await _pumpTree(tester, prefs);
      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsNothing);
    });

    testWidgets('처음 2개 묶음은 이용권 없이도 파란별이 들지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 0, blue: 3);
      await _pumpTree(tester, prefs);
      expect(find.byKey(const ValueKey('korean-vocab-tree-pass')), findsOneWidget);
      expect(find.text('학습 자유이용권 · 만능별 150'), findsOneWidget);

      for (final index in [1, 2]) {
        await tester.tap(
          find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', index)}')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
        expect(prefs.getInt(StorageKeys.blueStars), 3);
        Navigator.of(
          tester.element(find.byType(KoreanVocabularyUnitScreen)),
        ).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
    });

    testWidgets('이용권이 없으면 세 번째 묶음부터 파란별이 1개 든다', (tester) async {
      final prefs = await _walletPrefs(red: 0, blue: 3, extra: _starsOn2(2));
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 2);
    });

    testWidgets('이용권을 만능별로 사면 세 번째 묶음 이후에도 파란별이 들지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 200, blue: 3, extra: _starsOn2(2));
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(const ValueKey('korean-vocab-tree-pass')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('만능별 150개로 열기'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('korean-vocab-tree-pass-confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(prefs.getInt(StorageKeys.redStars), 50);
      expect(prefs.getInt(StorageKeys.blueStars), 3);
      expect(prefs.getBool(_band.treePassStorageKey), isTrue);
      expect(find.byKey(const ValueKey('korean-vocab-tree-pass-owned')), findsOneWidget);
      expect(find.byKey(const ValueKey('korean-vocab-tree-pass')), findsNothing);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 3, reason: '이용권이 있으면 파란별을 빼지 않는다');
      expect(prefs.getInt(StorageKeys.redStars), 50);
    });

    testWidgets('이용권이 있으면 앞 묶음을 풀지 않아도 모든 묶음이 열린다', (tester) async {
      final prefs = await _walletPrefs(
        red: 300,
        blue: 3,
        extra: {_band.treePassStorageKey: true},
      );
      await _pumpTree(tester, prefs);

      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsNothing);
      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('묶음 바로 열기'), findsNothing);
      expect(find.byType(KoreanVocabularyUnitScreen), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 3);
      expect(prefs.getInt(StorageKeys.redStars), 300);
    });

    testWidgets('이용권이 없으면 순서 잠금이 그대로다', (tester) async {
      final prefs = await _walletPrefs(red: 300, blue: 3);
      await _pumpTree(tester, prefs);

      expect(find.byKey(ValueKey('korean-vocab-lock-${_id('ㄱ', 3)}')), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('묶음 바로 열기'), findsOneWidget);
      expect(find.byType(KoreanVocabularyUnitScreen), findsNothing);
    });

    testWidgets('다른 학년 이용권은 이 학년의 파란별을 면제하지 않는다', (tester) async {
      final prefs = await _walletPrefs(
        red: 0,
        blue: 3,
        extra: {
          KoreanVocabularyTrainingBand.middle1.treePassStorageKey: true,
          ..._starsOn2(2),
        },
      );
      await _pumpTree(tester, prefs);

      await tester.tap(find.byKey(ValueKey('korean-vocab-node-${_id('ㄱ', 3)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(prefs.getInt(StorageKeys.blueStars), 2);
    });
  });
}

/// 가 + 서로 다른 글자로 만든 ㄱ 초성 낱말 [count]개(정렬하면 만든 차례 그대로).
List<KoreanVocabularyTrainingEntry> _words(
  int count, {
  String initialSyllable = '가',
}) {
  return [
    for (var i = 0; i < count; i++)
      KoreanVocabularyTrainingEntry(
        id: 'lock-$initialSyllable-${i.toString().padLeft(3, '0')}',
        band: _band,
        word: '$initialSyllable${String.fromCharCode(0xB098 + i)}',
        meaning: '뜻 $i.',
        partOfSpeech: '명사',
        source: '시험',
        example: '예문 $i.',
      ),
  ];
}

/// ㄱ 가지의 2번 묶음에서 얻은 별 [stars]개 기록.
Map<String, Object> _starsOn2(int stars) => {
  StorageKeys.koreanVocabStars: jsonEncode({_id('ㄱ', 2): stars}),
};

Future<SharedPreferences> _walletPrefs({
  required int red,
  required int blue,
  Map<String, Object> extra = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.yellowStars: 0,
    ...extra,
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
          entries: _words(25),
          initialBand: _band,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
