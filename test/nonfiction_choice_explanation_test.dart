import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_choice_text.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_wrong_note_screen.dart';

/// 보기별 해설 구조: 자리표 번호 바꿈·조사, 총괄 나누기, 대체 해설, 오답노트 번호.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final token = RegExp(r'\{([①②③④⑤]+)(?:\|([^}]*))?\}');

  Iterable<NonfictionQuestion> allQuestions() sync* {
    for (final unit in kNonfictionUnits) {
      yield* unit.checkQuestions;
      yield* unit.passageQuestions;
    }
  }

  List<String> textsOf(NonfictionQuestion q) => [
        q.explanation,
        q.wrongExplanation,
        ...q.choiceExplanations,
      ];

  group('자리표 번호 바꿈과 조사', () {
    test('원고 순서면 번호와 조사가 그대로다', () {
      const id = [0, 1, 2, 3, 4];
      expect(nonfictionRenderChoiceRefs('{④|는} 틀려요.', id), '④는 틀려요.');
      expect(nonfictionRenderChoiceRefs('{①③|은} 예', id), '①③은 예');
      expect(nonfictionRenderChoiceRefs('{①}의 결핍', id), '①의 결핍');
    });

    test('섞이면 화면 번호로 바뀌고 받침에 맞는 조사를 고른다', () {
      // 화면 ①=원고④, ②=원고①, ③=원고②, ④=원고③, ⑤=원고⑤
      const order = [3, 0, 1, 2, 4];
      expect(nonfictionRenderChoiceRefs('{④|는}', order), '①은');
      expect(nonfictionRenderChoiceRefs('{①|은}', order), '②는');
      expect(nonfictionRenderChoiceRefs('{②|가}', order), '③이');
      expect(nonfictionRenderChoiceRefs('{③|을}', order), '④를');
      expect(nonfictionRenderChoiceRefs('{④|와}', order), '①과');
      expect(nonfictionRenderChoiceRefs('{②|로}', order), '③으로');
      expect(nonfictionRenderChoiceRefs('{④|으로}', order), '①로');
      expect(nonfictionRenderChoiceRefs('{⑤|는}', order), '⑤는');
      // 여러 번호는 화면 번호 순으로 모으고 마지막 번호에 조사를 맞춘다.
      expect(nonfictionRenderChoiceRefs('{①③|은}', order), '②④는');
      expect(nonfictionRenderChoiceRefs('{④②|는}', order), '①③은');
    });

    test('자리표가 없는 예전 글은 그대로 둔다', () {
      expect(nonfictionRenderChoiceRefs('④는 틀려요.', const [4, 3, 2, 1, 0]),
          '④는 틀려요.');
    });

    test('304문항 모든 해설: 섞어도 자리표가 남지 않고 각 번호가 그 보기의 화면 번호다', () {
      final random = Random(20261116);
      final failures = <String>[];
      for (final q in allQuestions()) {
        for (var round = 0; round < 20; round++) {
          final order = nonfictionChoiceOrder(q, random);
          for (final text in textsOf(q)) {
            final rendered = nonfictionRenderChoiceRefs(text, order);
            if (token.hasMatch(rendered) || rendered.contains('{')) {
              failures.add('${q.no} 자리표가 남음: $rendered');
            }
            for (final m in token.allMatches(text)) {
              final want = [
                for (final c in m.group(1)!.split(''))
                  order.indexOf(kNonfictionChoiceMarks.indexOf(c)),
              ]..sort();
              final alone = nonfictionRenderChoiceRefs(m.group(0)!, order);
              final marks = want.map(nonfictionChoiceMark).join();
              if (!alone.startsWith(marks)) {
                failures.add('${q.no} ${m.group(0)} → $alone (기대 $marks)');
              }
            }
          }
        }
      }
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });

    test('해설 속 ①~⑤는 모두 자리표로 바뀌어 있다', () {
      final failures = <String>[];
      for (final unit in kNonfictionUnits) {
        for (final q in [...unit.checkQuestions, ...unit.passageQuestions]) {
          for (final text in textsOf(q)) {
            final plain = text.replaceAll(token, '');
            if (RegExp('[①②③④⑤]').hasMatch(plain)) {
              failures.add('${unit.id} ${q.no}번: $text');
            }
          }
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  });

  test('총괄 38문항: 오답 풀이가 보기별로 나뉘고 정답 보기는 정답 근거를 쓴다', () {
    var count = 0;
    final failures = <String>[];
    for (final unit in kNonfictionUnits) {
      if (unit.kind != NonfictionUnitKind.overview) continue;
      for (final q in [...unit.checkQuestions, ...unit.passageQuestions]) {
        count++;
        final tag = '${unit.id} ${q.no}번';
        if (q.choiceExplanations.length != 5) {
          failures.add('$tag 보기별 해설 ${q.choiceExplanations.length}개');
          continue;
        }
        for (var i = 0; i < 5; i++) {
          final text = q.choiceExplanations[i].trim();
          if (text.isEmpty) failures.add('$tag ${i + 1}번 보기 해설 없음');
          if (text.startsWith('{')) failures.add('$tag ${i + 1}번 앞 번호가 남음');
        }
        if (q.choiceExplanation(q.answerIndex) != q.explanation) {
          failures.add('$tag 정답 보기 해설이 정답 근거와 다름');
        }
      }
    }
    expect(count, 38);
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('보기별 해설이 없는 266문항은 전체 해설만 쓴다', () {
    var count = 0;
    for (final unit in kNonfictionUnits) {
      if (unit.kind == NonfictionUnitKind.overview) continue;
      for (final q in [...unit.checkQuestions, ...unit.passageQuestions]) {
        count++;
        expect(q.hasChoiceExplanations, isFalse, reason: '${unit.id} ${q.no}');
        expect(q.explanation.trim(), isNotEmpty, reason: '${unit.id} ${q.no}');
        for (final c in q.choiceItems) {
          expect(c.explanation, isEmpty);
        }
      }
    }
    expect(count, 266);
  });

  test('보기 순서는 풀 때마다 새로 섞인다', () {
    final q = kNonfictionUnits.first.passageQuestions.first;
    final seen = <String>{
      for (var i = 0; i < 30; i++) nonfictionChoiceOrder(q, Random()).join(),
    };
    expect(seen.length, greaterThan(1));
  });

  Future<SharedPreferences> pumpWith(
    WidgetTester tester,
    Widget child, {
    Map<String, Object> prefsValues = const {},
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(prefsValues);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(key: UniqueKey(), home: child),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return prefs;
  }

  String tileLabel(WidgetTester tester, int display) {
    final texts = find.descendant(
      of: find.byKey(ValueKey('nonfiction-choice-$display')),
      matching: find.byType(Text),
    );
    return tester.widget<Text>(texts.first).data!;
  }

  List<int> displayedOrder(WidgetTester tester, NonfictionQuestion q) => [
        for (var d = 0; d < q.choices.length; d++)
          q.choices.indexOf(tileLabel(tester, d).substring(3)),
      ];

  testWidgets('총괄 비문학: 고른 오답과 정답 아래에 보기별 해설이 화면 번호로 열린다',
      (tester) async {
    await pumpWith(
      tester,
      const NonfictionQuizScreen(unitId: 'PH-OV-01', layerName: 'passage'),
    );
    final q = NonfictionCatalog.byId('PH-OV-01')!.passageQuestions.first;
    expect(q.no, 11);
    final order = displayedOrder(tester, q);
    expect([...order]..sort(), [0, 1, 2, 3, 4]);
    final correct = order.indexOf(q.answerIndex);
    final wrong = (correct + 1) % 5;
    await tester.tap(find.byKey(ValueKey('nonfiction-choice-$wrong')));
    await tester.pumpAndSettle();
    // 답한 뒤에도 순서가 그대로다.
    expect(displayedOrder(tester, q), order);
    // 정답 보기 해설 속 「그러니 {④|는}」가 정답의 화면 번호로 바뀐다.
    final mark = nonfictionChoiceMark(correct);
    final particle = nonfictionParticleAfterMark(correct, '는');
    expect(
      find.descendant(
        of: find.byKey(ValueKey('nonfiction-choice-$correct')),
        matching: find.textContaining('그러니 $mark$particle 윗글과'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('nonfiction-choice-$wrong')),
        matching: find.text(q.choiceExplanation(order[wrong])),
      ),
      findsOneWidget,
    );
    expect(find.text('정답'), findsOneWidget);
    expect(find.text('내가 고른 답'), findsOneWidget);
    // 정답 근거와 같은 전체 해설은 다시 쓰지 않는다.
    expect(find.byKey(const ValueKey('nonfiction-overall-explanation')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('철학자 단원: 보기별 해설이 없으면 전체 해설이 대신 나온다', (tester) async {
    await pumpWith(
      tester,
      const NonfictionQuizScreen(unitId: 'PH-ME-01', layerName: 'check'),
    );
    final unit = NonfictionCatalog.byId('PH-ME-01')!;
    // 2번(해설에 {①|은})까지 간다.
    final q1 = unit.checkQuestions[0];
    final o1 = displayedOrder(tester, q1);
    await tester.tap(
      find.byKey(ValueKey('nonfiction-choice-${o1.indexOf(q1.answerIndex)}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('정답이에요.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nonfiction-quiz-next')));
    await tester.pumpAndSettle();
    final q2 = unit.checkQuestions[1];
    expect(q2.explanation, contains('{①|은}'));
    final o2 = displayedOrder(tester, q2);
    await tester.tap(find.byKey(const ValueKey('nonfiction-choice-0')));
    await tester.pumpAndSettle();
    final overall = tester.widget<Text>(
      find.byKey(const ValueKey('nonfiction-overall-explanation')),
    );
    final d = o2.indexOf(0);
    expect(
      overall.data,
      contains(
        '${nonfictionChoiceMark(d)}${nonfictionParticleAfterMark(d, '은')} 그가',
      ),
    );
    expect(overall.data, isNot(contains('{')));
    expect(tester.takeException(), isNull);
  });

  group('오답노트 번호', () {
    final q = NonfictionCatalog.byId('PH-OV-01')!.checkQuestions.first;

    NonfictionWrongRecord record({List<int> order = const []}) =>
        NonfictionWrongRecord(
          unitId: 'PH-OV-01',
          layer: 'overview',
          questionNo: q.no,
          prompt: q.prompt,
          choices: q.choices,
          answerIndex: q.answerIndex,
          pickedIndex: 0,
          explanation: q.explanation,
          savedAtMs: 1,
          displayOrder: order,
        );

    test('보였던 순서를 저장하고 다시 읽는다', () {
      final json = record(order: const [2, 0, 1, 3, 4]).toJson();
      final back = NonfictionWrongRecord.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(back.displayOrder, [2, 0, 1, 3, 4]);
      final old = NonfictionWrongRecord.fromJson(
        (jsonDecode(jsonEncode(record().toJson())) as Map<String, dynamic>),
      );
      expect(old.displayOrder, isEmpty);
    });

    testWidgets('저장된 순서대로 번호를 붙이고, 예전 기록은 원고 순서다', (tester) async {
      expect(q.answerIndex, 2);
      await pumpWith(
        tester,
        const NonfictionWrongNoteScreen(),
        prefsValues: {
          StorageKeys.nonfictionWrongPool: jsonEncode([
            record(order: const [2, 0, 1, 3, 4]).toJson(),
          ]),
        },
      );
      // 화면 ①=원고③(정답), ②=원고①(내 답)
      expect(find.text('내 답 ②  ·  정답 ①'), findsOneWidget);
      expect(find.text('①  ${q.choices[2]}'), findsOneWidget);
      expect(find.text('②  ${q.choices[0]}'), findsOneWidget);
      expect(find.textContaining('내가 고른 ②'), findsOneWidget);

      await pumpWith(
        tester,
        const NonfictionWrongNoteScreen(),
        prefsValues: {
          StorageKeys.nonfictionWrongPool: jsonEncode([record().toJson()]),
        },
      );
      expect(find.text('내 답 ①  ·  정답 ③'), findsOneWidget);
      expect(find.text('①  ${q.choices[0]}'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('순서가 망가진 기록은 원고 순서로 본다', () {
      expect(nonfictionSafeOrder(const [0, 0, 1, 2, 3], 5), [0, 1, 2, 3, 4]);
      expect(nonfictionSafeOrder(const [1, 0], 5), [0, 1, 2, 3, 4]);
      expect(nonfictionSafeOrder(const [4, 3, 2, 1, 0], 5), [4, 3, 2, 1, 0]);
    });
  });

  test('ㄱㄴㄷ 〈보기〉는 그대로이고 ①~⑤ 보기만 섞인다', () {
    final q = NonfictionCatalog.byId('PH-OV-02')!
        .passageQuestions
        .firstWhere((q) => q.no == 9);
    expect(q.bogi, startsWith('ㄱ.'));
    expect(q.bogi, contains('ㄹ.'));
    final order = nonfictionChoiceOrder(q, Random(3));
    expect([...order]..sort(), [0, 1, 2, 3, 4]);
    // 보기 글 속 ㄱ·ㄷ은 섞여도 그대로다.
    for (final c in q.choices) {
      expect(nonfictionRenderChoiceRefs(c, order), c);
    }
  });
}
