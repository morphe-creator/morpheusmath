// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/science/data/force_kinds_practice.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_topic_practice.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/data/science_item_sources.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

/// 등록부(어떤 슬롯이 풀·매개변수형을 쓰는지), 기존 조회 지점(PhysicsCurriculumPractice,
/// ScienceMemoryPacks) 연결, 기존 소비처(연습 화면·암기 퀴즈 화면·대결 문항 선별)가
/// 구체화한 문항을 그대로 쓰는지 확인한다.
/// 실행: flutter test test/science_item_registry_test.dart
void main() {
  const poolSlot = 'P-ME-C1-01-P-11';
  const paramSlot = 'P-ME-C1-07-P-G1';

  test('등록된 슬롯과 단원', () {
    final registry = ScienceItemRegistry.instance;
    expect(registry.slotIds.toSet(), containsAll({poolSlot, paramSlot}));
    // 밀도·부력 시범 단원(P-FL-01, P-FL-03)의 슬롯은 science_fluid_density_buoyancy_test 가 따로 본다.
    expect(registry.topicIds, {'P-ME-C1-01', 'P-ME-C1-07', 'P-FL-01', 'P-FL-03'});
    expect(registry.usesSources('P-ME-C1-01'), isTrue);
    expect(registry.usesSources('P-ME-C1-02'), isFalse);
    for (final s in registry.sources) {
      expect(s.validate(), isEmpty, reason: s.slotId);
    }
  });

  test('등록된 슬롯 id는 모두 실제 연습·심화·퀴즈 문항 id와 같다(오타 방지)', () {
    for (final slot in ScienceItemRegistry.instance.slotIds) {
      final topic = ScienceItemSlots.topicOf(slot);
      final ids = <String>{
        for (final i in PhysicsCurriculumPractice.forTopic(topic, seed: 1)) i.id,
        for (final i in PhysicsCurriculumPractice.forLevelId('$topic-A', seed: 1))
          i.id,
        for (final i
            in ScienceMemoryPacks.forTopic(topic, seed: 1)?.quizzes ?? const <SciencePredictItem>[])
          i.id,
      };
      expect(ids, contains(slot), reason: '$slot 이(가) $topic 의 문항 목록에 없다');
    }
  });

  test('슬롯 id가 겹치게 등록하면 거부한다', () {
    expect(
      () => ScienceItemRegistry([
        ScienceItemSources.forceDefinition,
        ScienceItemSources.forceDefinition,
      ]),
      throwsArgumentError,
    );
  });

  test('등록이 없는 목록은 같은 인스턴스 그대로, 빈 등록부는 아무것도 바꾸지 않는다', () {
    final registry = ScienceItemRegistry.instance;
    final plain = ForceKindsPractice.gravity;
    expect(identical(registry.apply(plain), plain), isTrue);
    final empty = ScienceItemRegistry(const []);
    expect(identical(empty.apply(ForceKindsPractice.feel), ForceKindsPractice.feel), isTrue);
    expect(empty.isEmpty, isTrue);
  });

  test('연습 조회: 등록 슬롯만 바뀌고 개수·순서·id·나머지 문항은 그대로다', () {
    final staticFeel = ForceKindsPractice.feel;
    final served = PhysicsCurriculumPractice.forTopic('P-ME-C1-01', seed: 11);
    expect(served.length, staticFeel.length);
    expect([for (final i in served) i.id], [for (final i in staticFeel) i.id]);
    for (var i = 0; i < staticFeel.length; i++) {
      if (staticFeel[i].id == poolSlot) {
        expect(identical(served[i], staticFeel[i]), isFalse);
        expect(served[i].choices.length, 4);
      } else {
        expect(identical(served[i], staticFeel[i]), isTrue, reason: staticFeel[i].id);
      }
    }
    // 등록 없는 단원은 이전과 같은 목록이다.
    expect(
      identical(
        PhysicsCurriculumPractice.forTopic('P-ME-C1-02'),
        PhysicsTopicPractice.forTopic('P-ME-C1-02'),
      ),
      isTrue,
    );
    // 레벨 id 조회도 같은 규칙이다.
    final byLevel = PhysicsCurriculumPractice.forLevelId('P-ME-C1-07-P', seed: 11);
    final byTopic = PhysicsCurriculumPractice.forTopic('P-ME-C1-07', seed: 11);
    expect([for (final i in byLevel) i.question], [for (final i in byTopic) i.question]);
    final g1 = byLevel.firstWhere((i) => i.id == paramSlot);
    expect(g1.choices.every((c) => c.contains('→') || c.contains('←')), isTrue);
  });

  test('시드를 주면 재현되고, 시드가 다르면 다른 문항이 나온다', () {
    String sig(int seed) {
      final items = PhysicsCurriculumPractice.forTopic('P-ME-C1-01', seed: seed);
      final it = items.firstWhere((i) => i.id == poolSlot);
      return '${it.choices.join('|')}#${it.correctIndex}';
    }

    expect(sig(5), sig(5));
    expect({for (var s = 0; s < 40; s++) sig(s)}.length, greaterThan(20));
  });

  test('시드를 안 주면 세션 시드를 쓴다: 같은 세션은 같은 문항, 새 세션은 직전과 다른 조합', () {
    final registry = ScienceItemRegistry(
      [ScienceItemSources.forceDefinition],
      random: Random(99),
    );
    final base = [
      const SciencePredictItem(
        id: poolSlot,
        question: '옛 문항',
        choices: ['가', '나', '다', '라'],
        correctIndex: 0,
        why: '옛 해설',
      ),
    ];
    // 같은 세션 안에서는 몇 번을 불러도 같다(화면 재빌드·대결 문항 재구성에 안전).
    final first = registry.apply(base).single;
    for (var i = 0; i < 5; i++) {
      final again = registry.apply(base).single;
      expect(again.choices, first.choices);
      expect(again.correctIndex, first.correctIndex);
      expect(again.why, first.why);
    }
    expect(first.question, isNot('옛 문항'));
    expect(registry.materialize(poolSlot)!.traceId,
        '$poolSlot#${registry.sessionSeed}');

    // 새 세션마다 직전 세션과 같은 조합은 피한다.
    String? previous = registry.materialize(poolSlot)!.signature;
    final seen = <String>{previous};
    for (var i = 0; i < 60; i++) {
      registry.startNewSession();
      final m = registry.materialize(poolSlot)!;
      expect(m.signature, isNot(previous), reason: '직전 세션과 같은 조합 $i');
      previous = m.signature;
      seen.add(m.signature);
    }
    expect(seen.length, greaterThan(30));
  });

  test('세션 시드를 주입하면 재현되고, 호출에 준 시드는 세션과 무관하다', () {
    final a = ScienceItemRegistry([ScienceItemSources.forceCompose])
      ..startNewSession(20261003);
    final b = ScienceItemRegistry([ScienceItemSources.forceCompose])
      ..startNewSession(20261003);
    final ma = a.materialize(paramSlot)!;
    final mb = b.materialize(paramSlot)!;
    expect(ma.item.question, mb.item.question);
    expect(ma.item.choices, mb.item.choices);
    expect(ma.traceId, '$paramSlot#20261003');
    expect(a.sessionSeed, 20261003);
    // 호출에 준 시드는 세션과 별개로 같은 결과를 낸다.
    final c = a.materialize(paramSlot, seed: 5)!;
    a.startNewSession(777);
    final d = a.materialize(paramSlot, seed: 5)!;
    expect(c.item.question, d.item.question);
    expect(c.item.choices, d.item.choices);
    // 시드를 정해 주면 직전 세션과 같아도 피하지 않는다(재현이 우선).
    a.startNewSession(20261003);
    expect(a.materialize(paramSlot)!.item.question, ma.item.question);
  });

  test('암기 퀴즈에도 같은 등록부를 적용하고, 등록이 없으면 같은 팩을 돌려준다', () {
    final pool = ScienceChoicePool(
      slotId: 'T-01-M-2',
      question: '풀로 낸 퀴즈 질문이다?',
      choiceCount: 3,
      explainWrongCount: 1,
      corrects: [
        for (var i = 1; i <= 3; i++)
          ScienceChoiceCandidate(
            id: 'A$i',
            text: '정답 문장 열 두 글자 $i번',
            note: '정답 해설 조각이다. 이유를 한 줄로 쓴다. $i',
          ),
      ],
      wrongs: [
        for (var i = 1; i <= 8; i++)
          ScienceChoiceCandidate(
            id: 'D$i',
            text: '오답 문장 열 두 글자 $i번',
            note: '오답 해설 조각이다. 왜 아닌지 쓴다. $i',
            tag: '태그$i',
          ),
      ],
    );
    expect(pool.validate(), isEmpty);
    final registry = ScienceItemRegistry([pool]);
    const pack = ScienceMemoryPack(
      formulas: ['정의'],
      examples: ['예'],
      mustRemember: ['핵심'],
      quizzes: [
        SciencePredictItem(
          id: 'T-01-M-1',
          question: '정적 퀴즈',
          choices: ['맞음', '틀림', '모름'],
          correctIndex: 0,
          why: '이유',
        ),
        SciencePredictItem(
          id: 'T-01-M-2',
          question: '옛 퀴즈',
          choices: ['가', '나', '다'],
          correctIndex: 0,
          why: '이유',
        ),
      ],
    );
    final applied = registry.applyToPack(pack, seed: 3);
    expect(applied.quizzes.length, 2);
    expect(identical(applied.quizzes[0], pack.quizzes[0]), isTrue);
    expect(applied.quizzes[1].question, '풀로 낸 퀴즈 질문이다?');
    expect(applied.quizzes[1].choices.length, 3);
    expect(applied.formulas, pack.formulas);
    expect(applied.mustRemember, pack.mustRemember);
    expect(identical(ScienceItemRegistry(const []).applyToPack(pack), pack), isTrue);

    // 실제 조회: 퀴즈 슬롯이 등록되지 않은 단원은 같은 팩·같은 퀴즈 목록이다.
    final a = ScienceMemoryPacks.forTopic('P-ME-C1-01')!;
    final b = ScienceMemoryPacks.forTopic('P-ME-C1-01')!;
    expect(identical(a.quizzes, b.quizzes), isTrue);
    expect(a.quizzes.length, greaterThanOrEqualTo(3));
    expect(ScienceMemoryPacks.forTopic('NO-SUCH-TOPIC'), isNull);
  });

  test('대결 문항 선별은 구체화한 합력 문항을 그대로 받는다', () {
    final items = DuelQuestionFactory.scienceItemsFor('P-ME-C1-07-P');
    final g1 = items.where((i) => i.id == paramSlot);
    expect(g1.length, 1);
    expect(DuelQuestionFactory.usablePredict(g1.single), isTrue);
    final feel = DuelQuestionFactory.scienceItemsFor('P-ME-C1-01-P');
    expect(feel.where((i) => i.id == poolSlot).length, 1);
  });

  testWidgets('연습 화면: 구체화한 합력 문항이 보기·정답·해설과 함께 표시되고 선택이 동작한다', (tester) async {
    final items = PhysicsCurriculumPractice.forLevelId('P-ME-C1-07-P', seed: 21);
    final index = items.indexWhere((i) => i.id == paramSlot);
    final item = items[index];
    int? selected;
    var answered = false;
    var nexts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 800,
              height: 600,
              child: SciencePracticeBook(
                title: '연습',
                items: items,
                itemIndex: index,
                selected: selected,
                answered: answered,
                onSelect: (i) => setState(() => selected = i),
                onNext: () => setState(() {
                  nexts++;
                  answered = true;
                }),
                onPrev: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(item.question), findsOneWidget);
    for (var i = 0; i < item.choices.length; i++) {
      expect(find.text(item.choices[i]), findsOneWidget);
    }
    await tester.tap(find.text(item.choices[item.correctIndex]));
    await tester.pump();
    expect(selected, item.correctIndex);
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(nexts, 1);
    expect(answered, isTrue);
    expect(find.text(index == items.length - 1 ? '처음으로' : '다음 문제'), findsOneWidget);
  });

  testWidgets('연습 화면: 구체화한 보기 풀 문항도 같은 방식으로 표시된다', (tester) async {
    final items = PhysicsCurriculumPractice.forLevelId('P-ME-C1-01-P', seed: 8);
    final index = items.indexWhere((i) => i.id == poolSlot);
    final item = items[index];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: SciencePracticeBook(
              title: '연습',
              items: items,
              itemIndex: index,
              selected: item.correctIndex,
              answered: true,
              onSelect: (_) {},
              onNext: () {},
              onPrev: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(item.question), findsOneWidget);
    expect(find.textContaining(item.choices[item.correctIndex]), findsWidgets);
  });

  testWidgets('암기 퀴즈 화면: 풀에서 구체화한 3지선다 퀴즈를 고르고 확인할 수 있다', (tester) async {
    final pool = ScienceChoicePool(
      slotId: 'T-01-M-1',
      question: '풀로 낸 퀴즈 질문이다?',
      choiceCount: 3,
      explainWrongCount: 1,
      corrects: [
        for (var i = 1; i <= 3; i++)
          ScienceChoiceCandidate(
            id: 'A$i',
            text: '정답 문장 열 두 글자 $i번',
            note: '정답 해설 조각이다. 이유를 한 줄로 쓴다. $i',
          ),
      ],
      wrongs: [
        for (var i = 1; i <= 8; i++)
          ScienceChoiceCandidate(
            id: 'D$i',
            text: '오답 문장 열 두 글자 $i번',
            note: '오답 해설 조각이다. 왜 아닌지 쓴다. $i',
            tag: '태그$i',
          ),
      ],
    );
    final registry = ScienceItemRegistry([pool]);
    const base = ScienceMemoryPack(
      formulas: ['정의'],
      examples: ['예'],
      mustRemember: ['핵심'],
      quizzes: [
        SciencePredictItem(
          id: 'T-01-M-1',
          question: '옛 퀴즈',
          choices: ['가', '나', '다'],
          correctIndex: 0,
          why: '이유',
        ),
      ],
    );
    final memory = registry.applyToPack(base, seed: 4);
    final quiz = memory.quizzes.single;
    final right = quiz.choices[quiz.correctIndex];
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: ScienceConceptBook(
              pages: const [
                ScienceDualPage(title: '쪽', points: '요점', story: '이야기'),
              ],
              pageIndex: 2,
              onPageChanged: (_) {},
              onFinished: () => finished = true,
              memory: memory,
              random: Random(1),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('풀로 낸 퀴즈 질문이다?'), findsOneWidget);
    await tester.tap(find.textContaining('. $right'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(find.text('학습완료'), findsOneWidget);
    expect(finished, isFalse);
  });
}
