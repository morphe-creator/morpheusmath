import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_choice_text.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_quiz_screen.dart';

/// 비문학 훈련소 304문항의 보기(선택지)·〈보기〉 구조를 전수 검사한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const circles = '①②③④⑤';
  final circleRe = RegExp('[①②③④⑤]');
  final jamoItemRe = RegExp(r'^([ㄱㄴㄷㄹㅁ])\.', multiLine: true);
  final jamoRefRe = RegExp(r'[ㄱㄴㄷㄹㅁ](?=[은는과와이가을를,·~ ])');

  Iterable<(NonfictionUnit, String, NonfictionQuestion)> allItems() sync* {
    for (final unit in kNonfictionUnits) {
      for (final q in unit.checkQuestions) {
        yield (unit, 'check', q);
      }
      for (final q in unit.passageQuestions) {
        yield (unit, 'passage', q);
      }
    }
  }

  test('29단원 304문항', () {
    expect(kNonfictionUnits.length, 29);
    expect(allItems().length, 304);
  });

  test('모든 문항의 보기가 5개, 비어 있지 않고 서로 다르며 정답 번호가 범위 안이다', () {
    final failures = <String>[];
    for (final (unit, layer, q) in allItems()) {
      final tag = '${unit.id} $layer ${q.no}번';
      if (q.choices.length != 5) {
        failures.add('$tag 보기 ${q.choices.length}개');
      }
      if (q.choices.any((c) => c.trim().isEmpty)) failures.add('$tag 빈 보기');
      if (q.choices.toSet().length != q.choices.length) {
        failures.add('$tag 겹치는 보기');
      }
      if (q.answerIndex < 0 || q.answerIndex >= q.choices.length) {
        failures.add('$tag 정답 번호 ${q.answerIndex} 범위 밖');
      }
      if (q.prompt.trim().isEmpty) failures.add('$tag 빈 발문');
      if (q.explanation.trim().isEmpty) failures.add('$tag 빈 해설');
      for (final c in q.choices) {
        if (c.startsWith(circleRe)) failures.add('$tag 보기 앞에 번호 남음: $c');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('발문·〈보기〉 안에 ①~⑤ 보기가 섞여 있지 않다', () {
    final failures = <String>[];
    for (final (unit, layer, q) in allItems()) {
      final tag = '${unit.id} $layer ${q.no}번';
      if (circleRe.hasMatch(q.prompt)) failures.add('$tag 발문에 ①~⑤');
      if (circleRe.hasMatch(q.bogi)) failures.add('$tag 〈보기〉에 ①~⑤');
      for (final para in q.passage) {
        if (circleRe.hasMatch(para)) failures.add('$tag 문항 지문에 ①~⑤');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('발문이 〈보기〉를 말하면 〈보기〉 글이 있고, 〈보기〉 글이 있으면 발문이 말한다', () {
    final failures = <String>[];
    for (final (unit, layer, q) in allItems()) {
      final tag = '${unit.id} $layer ${q.no}번';
      final mentions = q.prompt.contains('〈보기〉') ||
          q.prompt.contains('<보기>') ||
          q.prompt.contains('보기에서') ||
          q.prompt.contains('보기의');
      if (mentions && q.bogi.trim().isEmpty) {
        failures.add('$tag 발문은 〈보기〉를 말하는데 〈보기〉 글이 없음');
      }
      if (q.bogi.trim().isNotEmpty && !mentions) {
        failures.add('$tag 〈보기〉 글이 있는데 발문이 말하지 않음');
      }
      if (q.prompt.contains('〈보기〉') &&
          q.prompt.indexOf('〈보기〉') != q.prompt.lastIndexOf('〈보기〉') &&
          q.prompt.length > 120) {
        failures.add('$tag 〈보기〉 글이 발문에 붙어 들어간 것 같음');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('ㄱㄴㄷ 조합 보기는 〈보기〉의 ㄱㄴㄷ 항목과 맞는다', () {
    final failures = <String>[];
    for (final (unit, layer, q) in allItems()) {
      final tag = '${unit.id} $layer ${q.no}번';
      final items = {
        for (final m in jamoItemRe.allMatches(q.bogi)) m.group(1)!,
      };
      final refs = <String>{
        for (final c in q.choices)
          for (final m in jamoRefRe.allMatches(c)) m.group(0)!,
      };
      final rangeMatch = RegExp(r'([ㄱㄴㄷㄹㅁ])\s*~\s*([ㄱㄴㄷㄹㅁ])').firstMatch(q.prompt);
      if (items.isEmpty && refs.isEmpty && rangeMatch == null) continue;
      if (refs.isNotEmpty && items.isEmpty) {
        failures.add('$tag 보기가 ${refs.join()}를 말하는데 〈보기〉에 ㄱ. ㄴ. 항목이 없음');
      }
      final missing = refs.difference(items);
      if (items.isNotEmpty && missing.isNotEmpty) {
        failures.add('$tag 〈보기〉에 없는 항목 ${missing.join()}');
      }
      if (rangeMatch != null) {
        const order = 'ㄱㄴㄷㄹㅁ';
        final from = order.indexOf(rangeMatch.group(1)!);
        final to = order.indexOf(rangeMatch.group(2)!);
        final want = {for (var i = from; i <= to; i++) order[i]};
        if (!want.every(items.contains)) {
          failures.add('$tag 발문은 ${rangeMatch.group(0)}인데 〈보기〉 항목은 ${items.join()}');
        }
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('해설 속 보기 번호는 자리표라서 섞어도 화면 번호와 맞는다', () {
    // 예전에는 번호가 나오는 11문항을 섞지 않았다. 이제는 모두 섞고 자리표로 바꿔 보인다.
    final failures = <String>[];
    final random = Random(7);
    for (final (unit, layer, q) in allItems()) {
      final order = nonfictionChoiceOrder(q, random);
      final rendered = nonfictionRenderChoiceRefs(q.explanation, order);
      if (rendered.contains('{')) {
        failures.add('${unit.id} $layer ${q.no}번 자리표가 남음');
      }
      if (RegExp('[①②③④⑤]').hasMatch(
        q.explanation.replaceAll(RegExp(r'\{[①②③④⑤]+(\|[^}]*)?\}'), ''),
      )) {
        failures.add('${unit.id} $layer ${q.no}번 자리표가 아닌 번호가 남음');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
    expect(circles.length, 5);
  });

  Future<void> pumpQuiz(
    WidgetTester tester,
    Size size,
    String unitId, {
    List<NonfictionWrongRecord>? retry,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          key: UniqueKey(),
          home: NonfictionQuizScreen(
            unitId: unitId,
            layerName: retry == null ? 'passage' : 'retry',
            retryRecords: retry,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  final questionPane = find.byKey(const ValueKey('nonfiction-question-pane'));

  Future<void> answerFirstAndScroll(WidgetTester tester) async {
    final tiles = find.descendant(of: questionPane, matching: find.byType(InkWell));
    await tester.tap(tiles.first, warnIfMissed: false);
    await tester.pump();
    // 해설을 읽으려고 문항 칸을 끝까지 내린다.
    await tester.drag(questionPane, const Offset(0, -3000));
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(1280, 800), Size(800, 1280), Size(390, 844)]) {
    testWidgets(
      '탈레스 비문학 4번: 앞 문항에서 스크롤을 내려도 〈보기〉와 보기 5개가 보이고 누를 수 있다 '
      '${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        await pumpQuiz(tester, size, 'PH-AN-01');
        for (var i = 0; i < 3; i++) {
          await answerFirstAndScroll(tester);
          await tester.tap(find.byKey(const ValueKey('nonfiction-quiz-next')));
          await tester.pumpAndSettle();
        }
        expect(find.text('문제 4'), findsOneWidget);
        final pane = tester.getRect(questionPane);
        final title = tester.getRect(find.text('문제 4'));
        expect(pane.contains(title.center), isTrue,
            reason: '4번 문항이 위로 밀려 〈보기〉가 안 보임');
        final bogiLabel = find.descendant(of: questionPane, matching: find.text('보기'));
        expect(bogiLabel, findsOneWidget);
        expect(pane.contains(tester.getRect(bogiLabel).center), isTrue,
            reason: '〈보기〉 칸이 화면 밖에 있음');
        // ⑤까지 내려 보며 다섯 보기가 모두 그려지는지 확인하고 ④를 누른다.
        final scrollable = find
            .descendant(of: questionPane, matching: find.byType(Scrollable))
            .first;
        for (final mark in const ['①', '②', '③', '④', '⑤']) {
          await tester.scrollUntilVisible(
            find.textContaining('$mark  '),
            80,
            scrollable: scrollable,
          );
        }
        final fourth = find.textContaining('④  ');
        await tester.scrollUntilVisible(fourth, -80, scrollable: scrollable);
        await tester.tap(fourth);
        await tester.pump();
        expect(find.byKey(const ValueKey('nonfiction-quiz-finish')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('모든 단원 비문학 문항을 차례로 넘겨도 문항 칸이 맨 위에서 시작한다', (tester) async {
    for (final unit in kNonfictionUnits) {
      if (unit.passageQuestions.isEmpty) continue;
      await pumpQuiz(tester, const Size(1280, 800), unit.id);
      final total = unit.passageQuestions.length;
      for (var i = 0; i < total - 1; i++) {
        await answerFirstAndScroll(tester);
        await tester.tap(find.byKey(const ValueKey('nonfiction-quiz-next')));
        await tester.pumpAndSettle();
        final pane = tester.getRect(questionPane);
        final no = unit.passageQuestions[i + 1].no;
        final title = tester.getRect(
          find.descendant(of: questionPane, matching: find.text('문제 $no')),
        );
        expect(pane.contains(title.center), isTrue,
            reason: '${unit.id} ${i + 2}번째 문항이 위로 밀려 시작함');
      }
      expect(tester.takeException(), isNull, reason: unit.id);
    }
  });

  testWidgets('오답 다시 풀기(비문학 4번)도 답한 뒤 해설이 깨지지 않는다', (tester) async {
    final q = kNonfictionUnits.first.passageQuestions[3];
    final record = NonfictionWrongRecord(
      unitId: 'PH-AN-01',
      layer: 'passage',
      questionNo: q.no,
      prompt: q.prompt,
      choices: q.choices,
      answerIndex: q.answerIndex,
      pickedIndex: (q.answerIndex + 1) % 5,
      explanation: q.explanation,
      savedAtMs: 0,
    );
    await pumpQuiz(tester, const Size(1280, 800), 'PH-AN-01', retry: [record]);
    expect(find.descendant(of: questionPane, matching: find.text('보기')), findsOneWidget);
    final tiles = find.descendant(of: questionPane, matching: find.byType(InkWell));
    expect(tiles, findsNWidgets(5));
    await tester.tap(tiles.first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nonfiction-explain-pane')), findsOneWidget);
    expect(find.byKey(const ValueKey('nonfiction-quiz-finish')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
