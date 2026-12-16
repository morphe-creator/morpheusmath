import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/duel/data/duel_math_distractors.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_check.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

void _expectValidChoice(DuelQuestion q) {
  expect(q.isBuild, isFalse, reason: q.id);
  expect(q.options.toSet().length, q.options.length, reason: q.id);
  expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
  for (final o in q.options) {
    expect(o.trim(), isNotEmpty, reason: q.id);
    expect(o.contains('(오답)'), isFalse, reason: '${q.id}: $o');
  }
}

void main() {
  group('수학', () {
    test('구현된 단계는 모두 보기 4개·중복 없음·오답 표시 없음', () {
      final ids = [
        for (final l in allSkillLevels)
          if (l.implemented) l.id,
      ];
      var made = 0;
      for (final id in ids) {
        final qs = DuelQuestionFactory.build(
          subject: HomeworkSubject.math,
          stageIds: [id],
          count: 10,
          seed: 7,
        );
        for (final q in qs) {
          _expectValidChoice(q);
          expect(
            q.options.length,
            inInclusiveRange(4, 5),
            reason: '$id ${q.prompt}',
          );
        }
        made += qs.length;
      }
      expect(made, greaterThan(0));
    });

    test('중등 통계·확률 폴더는 학습 레벨 순서와 같다', () {
      final middle = DuelStageTrees.mathTree().firstWhere(
        (node) => node.titleKo == '중등',
      );
      List<String> leaves(String title) => [
        for (final node
            in middle.children.firstWhere((n) => n.titleKo == title).children)
          node.id,
      ];
      expect(
        leaves('자료와 통계'),
        middleStatisticsSkillLevels.map((level) => level.id).toList(),
      );
      expect(leaves('합·곱의 법칙'), [
        for (final level in allSkillLevels)
          if (level.gradeBand == GradeBand.middle &&
              level.category == OperationCategory.countingPrinciple)
            level.id,
      ]);
      expect(leaves('확률'), [
        for (final level in allSkillLevels)
          if (level.gradeBand == GradeBand.middle &&
              level.category == OperationCategory.probability)
            level.id,
      ]);
    });

    test('줄기와 잎 그림과 그림 카드는 대결에 남고 없는 그림은 빠진다', () {
      expect(
        DuelMathQuestionFactory.isUsable(
          MathProblem(
            question: '줄기와 잎 그림에서 줄기 3, 잎 2 5 7 일 때 가장 큰 자료값은?',
            answer: '37',
            explanation: '잎을 붙입니다.',
          ),
        ),
        isTrue,
      );
      expect(
        DuelMathQuestionFactory.isUsable(
          MathProblem(
            question: '선을 무엇이라 하는가?\n1. 도수분포다각형\n2. 줄기와 잎 그림',
            answer: '1',
            explanation: '중점을 잇습니다.',
          ),
        ),
        isTrue,
      );
      expect(
        DuelMathQuestionFactory.isUsable(
          MathProblem(
            question: '서로 다른 그림 카드 8장 중에서 2장을 뽑는 경우의 수는?',
            answer: '28',
            explanation: '조합입니다.',
          ),
        ),
        isTrue,
      );
      expect(
        DuelMathQuestionFactory.isUsable(
          MathProblem(
            question: '다음 그림을 보고 각의 크기를 구하시오.',
            answer: '30',
            explanation: '그림이 있어야 합니다.',
          ),
        ),
        isFalse,
      );
      final stem = DuelQuestionFactory.build(
        subject: HomeworkSubject.math,
        stageIds: ['M-ST-11'],
        count: 8,
        seed: 4,
      );
      expect(stem, isNotEmpty);
      // Stems can refer simply to “자료”. Require the actual self-contained
      // stem/leaf header and rows, not a particular phrase in the question.
      final stemAndLeaf = RegExp(
        r'줄기\s*│\s*잎[^\n]*\n\s*\d+\s*│\s*\d+',
      );
      expect(stem.every((q) => stemAndLeaf.hasMatch(q.prompt)), isTrue);
      final card = DuelQuestionFactory.build(
        subject: HomeworkSubject.math,
        stageIds: ['M-ST-12'],
        count: 12,
        seed: 12,
      );
      expect(card, isNotEmpty);
    });

    test('도형 extras가 맵으로 왕복하고 같은 씨앗이면 같다', () {
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.math,
        stageIds: ['E-QUAD-01'],
        count: 8,
        seed: seed,
      );
      final a = make(5);
      expect(a, isNotEmpty);
      expect(a.any((q) => q.hasGeometry), isTrue, reason: 'E-QUAD-01 도형');
      final withGeo = a.firstWhere((q) => q.hasGeometry);
      final map = withGeo.toMap();
      expect(map['geometry'], isA<Map>());
      final geo = map['geometry'] as Map;
      for (final v in geo.values) {
        if (v is List) {
          expect(v.every((e) => e is! List), isTrue);
        }
      }
      final back = DuelQuestion.fromMap(map);
      expect(back.geometry['kind'], withGeo.geometry['kind']);
      final b = make(5);
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
    });

    test('함수 그래프 extras가 맵으로 왕복하고 같은 씨앗이면 같다', () {
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.math,
        stageIds: ['M-FN-01'],
        count: 8,
        seed: seed,
      );
      final a = make(8);
      expect(a, isNotEmpty);
      expect(a.any((q) => q.hasFunctionGraph), isTrue, reason: 'M-FN-01 그래프');
      final withFn = a.firstWhere((q) => q.hasFunctionGraph);
      expect(
        withFn.options.every((o) => !RegExp(r'^Q[1-4]$').hasMatch(o)),
        isTrue,
        reason: '사분면 보기는 한글 이름: ${withFn.options}',
      );
      expect(
        withFn.options.any(
          (o) => o.contains('사분면') || o.contains('축') || o == '원점',
        ),
        isTrue,
        reason: withFn.options.toString(),
      );
      final map = withFn.toMap();
      expect(map['function'], isA<Map>());
      final fn = map['function'] as Map;
      for (final v in fn.values) {
        if (v is List) {
          expect(v.every((e) => e is! List), isTrue);
        }
      }
      final back = DuelQuestion.fromMap(map);
      expect(back.function['kind'], withFn.function['kind']);
      final b = make(8);
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
    });

    test('기울기 순위 그래프 직선이 맵으로 왕복하고 같은 씨앗이면 같다', () {
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.math,
        stageIds: ['M-FN-04'],
        count: 6,
        seed: seed,
      );
      final a = make(11);
      expect(a, isNotEmpty);
      final withLines = a.where((q) => q.hasFunctionGraph).toList();
      expect(withLines, isNotEmpty, reason: 'M-FN-04 그래프');
      final q = withLines.first;
      final lines = q.function['graphLines'];
      expect(lines, isA<List>());
      expect((lines as List), isNotEmpty);
      for (final item in lines) {
        expect(item, isA<Map>());
        expect((item as Map).containsKey('slopeNumerator'), isTrue);
      }
      expect(q.options.length, 5, reason: q.prompt);
      expect(
        q.options.every((o) => o.startsWith('그래프 ')),
        isTrue,
        reason: q.options.toString(),
      );
      final b = make(11);
      expect([for (final x in a) x.toMap()], [for (final x in b) x.toMap()]);
    });

    test('오답은 정답과 같은 꼴', () {
      final rng = Random(1);
      final frac = DuelMathDistractors.pick('3/4', rng: rng)!;
      expect(frac, hasLength(3));
      expect(frac, contains('4/3'));
      for (final d in frac) {
        expect(RegExp(r'^-?\d+/\d+$').hasMatch(d), isTrue, reason: d);
      }
      final neg = DuelMathDistractors.pick('-5', rng: rng)!;
      expect(neg, contains('5'));
      expect(neg.every((d) => RegExp(r'^-?\d+$').hasMatch(d)), isTrue);
      final rad = DuelMathDistractors.pick('2√3', rng: rng)!;
      expect(rad.every((d) => d.contains('√')), isTrue, reason: '$rad');
      expect(rad.toSet().length, 3);
      expect(rad, isNot(contains('2√3')));
    });
  });

  group('영문법 작문', () {
    test('관계대명사 단원: 카드에 정답 단어가 있고 다른 정답도 인정', () {
      final qs = DuelQuestionFactory.build(
        subject: HomeworkSubject.grammar,
        stageIds: ['E-GR-D-52J-P'],
        count: 10,
        seed: 3,
      );
      expect(qs, isNotEmpty);
      final builds = qs.where((q) => q.isBuild).toList();
      expect(builds, isNotEmpty);
      for (final q in builds) {
        expect(q.accepted, isNotEmpty);
        final cards = [...q.cards];
        for (final w in q.accepted.first.split(' ')) {
          expect(cards.remove(w), isTrue, reason: '${q.id} 카드에 "$w" 없음');
        }
        for (final alt in q.accepted) {
          final words = alt.split(' ');
          expect(q.acceptsBuilt(words), isTrue, reason: alt);
          // 대소문자·끝 문장부호는 너그럽게.
          final loud = [...words];
          loud[0] = loud[0].toUpperCase();
          loud[loud.length - 1] = '${loud.last}.';
          expect(q.acceptsBuilt(loud), isTrue, reason: loud.join(' '));
        }
        final words = q.accepted.first.split(' ');
        if (words.length >= 2 && words.first != words.last) {
          final swapped = [...words.reversed];
          if (!q.accepted.contains(swapped.join(' '))) {
            expect(q.acceptsBuilt(swapped), isFalse, reason: q.id);
          }
        }
      }
    });

    test('Firestore 저장 모양(중첩 배열 없음)으로 왕복', () {
      final q = DuelQuestionFactory.build(
        subject: HomeworkSubject.grammar,
        stageIds: ['E-GR-D-52J-P'],
        count: 10,
        seed: 3,
      ).firstWhere((q) => q.isBuild);
      final map = q.toMap();
      for (final v in map.values) {
        if (v is List) expect(v.every((e) => e is! List), isTrue);
      }
      final back = DuelQuestion.fromMap(map);
      expect(back.isBuild, isTrue);
      expect(back.cards, q.cards);
      expect(back.accepted, q.accepted);
    });

    test('함정 카드는 최대 3장', () {
      final qs = DuelQuestionFactory.build(
        subject: HomeworkSubject.grammar,
        stageIds: ['E-GR-D-52J-P'],
        count: 10,
        seed: 3,
      );
      for (final q in qs.where((q) => q.isBuild)) {
        final inAccepted = {for (final a in q.accepted) ...a.split(' ')};
        final traps = q.cards.where((c) => !inAccepted.contains(c)).length;
        expect(traps, lessThanOrEqualTo(3), reason: q.id);
      }
    });

    test('함정 카드가 없는 초반 단원도 문항이 나온다', () {
      final qs = DuelQuestionFactory.build(
        subject: HomeworkSubject.grammar,
        stageIds: ['E-GR-B-01-P'],
        count: 10,
        seed: 1,
      );
      expect(qs, isNotEmpty);
      expect(qs.every((q) => q.isBuild), isTrue);
    });

    test('정답 판정 도우미', () {
      expect(
        DuelAnswerCheck.acceptsWords(['she', 'is', 'happy.'], ['She is happy']),
        isTrue,
      );
      expect(
        DuelAnswerCheck.acceptsWords(['is', 'she', 'happy'], ['She is happy']),
        isFalse,
      );
    });

    test('국어 자리표시 주제는 대결 목록에 없다', () {
      for (final zone in DuelStageTrees.koreanTree()) {
        for (final leaf in zone.children) {
          expect(
            DuelQuestionFactory.koreanItemsFor(leaf.id),
            isNotEmpty,
            reason: leaf.id,
          );
        }
      }
    });

    test('단원 선택은 세 갈래 → 연습 단원(-T 숨김)', () {
      final roots = DuelStageTrees.grammarTree();
      expect(roots.length, inInclusiveRange(1, 3));
      expect(roots.map((r) => r.titleKo).toList(), [
        for (final t in GrammarMapTab.values)
          if (roots.any((r) => r.titleKo == t.labelKo)) t.labelKo,
      ]);
      for (final r in roots) {
        final titles = [for (final leaf in r.children) leaf.titleKo];
        expect(titles.toSet().length, titles.length, reason: r.titleKo);
        for (final leaf in r.children) {
          expect(leaf.isLeaf, isTrue);
          expect(leaf.id.endsWith('-T'), isFalse, reason: leaf.id);
          expect(
            leaf.titleKo.contains('연습문제'),
            isFalse,
            reason: '${leaf.id} ${leaf.titleKo}',
          );
        }
      }
    });
  });

  group('범위 이름', () {
    test('수학 같은 층 폴더·단원 이름이 겹치지 않는다', () {
      void assertUnique(List<HomeworkTreeNode> nodes, String path) {
        final titles = [for (final n in nodes) n.titleKo];
        expect(titles.toSet().length, titles.length, reason: path);
        for (final n in nodes) {
          if (!n.isLeaf) {
            assertUnique(n.children, '$path/${n.titleKo}');
          }
        }
      }

      assertUnique(DuelStageTrees.mathTree(), 'math');
    });

    test('과학·국어·역사 같은 구역 단원 이름이 겹치지 않는다', () {
      for (final zone in DuelStageTrees.scienceTree()) {
        final titles = [for (final c in zone.children) c.titleKo];
        expect(titles.toSet().length, titles.length, reason: zone.titleKo);
      }
      for (final zone in DuelStageTrees.koreanTree()) {
        final titles = [for (final c in zone.children) c.titleKo];
        expect(titles.toSet().length, titles.length, reason: zone.titleKo);
      }
      for (final zone in DuelStageTrees.historyTree()) {
        final titles = [for (final c in zone.children) c.titleKo];
        expect(titles.toSet().length, titles.length, reason: zone.titleKo);
      }
    });

    test('생성 과목 칩에 역사와 영단어가 있고 트리가 비어 있지 않다', () {
      expect(DuelStageTrees.createSubjects, contains(HomeworkSubject.history));
      expect(DuelStageTrees.createSubjects, contains(HomeworkSubject.word));
      final tree = DuelStageTrees.historyTree();
      expect(tree, isNotEmpty);
      expect(tree.expand((z) => z.children).length, greaterThan(50));
    });
  });

  group('영단어', () {
    late List<WordTheme> themes;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      themes = await wordRepository.loadThemes();
    });

    test('테마 트리가 열리고 같은 씨앗은 같은 4지선다', () async {
      final tree = await DuelStageTrees.forSubject(HomeworkSubject.word);
      final leaves = [for (final zone in tree) ...zone.children];
      expect(leaves.length, greaterThan(5));
      final theme = themes.firstWhere(
        (item) =>
            item.words.length >= 12 && leaves.any((leaf) => leaf.id == item.id),
      );
      List<Map<String, dynamic>> paper(int seed) => [
        for (final q in DuelQuestionFactory.build(
          subject: HomeworkSubject.word,
          stageIds: [theme.id],
          count: 10,
          seed: seed,
          wordThemes: themes,
        ))
          q.toMap(),
      ];

      final first = paper(7);
      expect(paper(7), first);
      expect(first, hasLength(10));
      expect(paper(8), isNot(first));
      for (final map in first) {
        final options = (map['options'] as List).cast<String>();
        expect(options, hasLength(4));
        expect(options.toSet(), hasLength(4));
        final correct = options[map['correctIndex'] as int];
        final prompt = map['prompt'] as String;
        expect(prompt, startsWith('영어 단어는?'));
        expect(prompt.toLowerCase().contains(correct.toLowerCase()), isFalse);
        expect(map['sentence'], '');
      }
    });
  });

  group('역사', () {
    /// 역사 대결은 조문의 ‘지도(指導·地圖)’를 살리고,
    /// 그림 참조(다음/위 그림·사진·도표·지도)와 ‘사료’ 표기만 뺀다.
    final historyNeedFigure = RegExp(
      r'다음\s*(그림|사진|도표|지도)|위\s*(그림|사진|도표|지도)|사료',
    );

    test('그림 참조·사료만 빠지고 정답 위치는 고르다', () {
      final ids = [
        for (final zone in HistoryForest.zones)
          for (final level in zone.levels)
            if (level.isQuiz) level.id,
      ];
      var n = 0;
      var fig = 0;
      final pos = List<int>.filled(8, 0);
      for (final id in ids) {
        final items = DuelQuestionFactory.historyItemsFor(id);
        n += items.length;
        for (final it in items) {
          if (historyNeedFigure.hasMatch(it.question)) {
            fig++;
          }
          if (it.correctIndex >= 0 && it.correctIndex < pos.length) {
            pos[it.correctIndex]++;
          }
        }
      }
      expect(n, greaterThan(500));
      expect(fig, 0);
      final used = pos.where((c) => c > 0).toList();
      expect(used, isNotEmpty);
      final maxC = used.reduce((a, b) => a > b ? a : b);
      final minC = used.reduce((a, b) => a < b ? a : b);
      expect(maxC, lessThan(minC * 4 + 1));
    });

    test('조문의 지도와 지도 이름 문항은 역사 대결 목록에 남는다', () {
      final ganghwa = DuelQuestionFactory.historyItemsFor('HST1-221-02-P');
      expect(ganghwa.map((e) => e.id), contains('HST1-221-02-P-7'));
      expect(ganghwa.map((e) => e.id), contains('HST1-221-02-P-8'));
      expect(ganghwa.any((e) => e.question.contains('지도를 만든다')), isTrue);

      final portsmouth = DuelQuestionFactory.historyItemsFor('HST1-241-01-P');
      expect(portsmouth.map((e) => e.id), contains('HST1-241-01-P-7'));
      expect(portsmouth.any((e) => e.question.contains('지도·보호')), isTrue);

      final jeongmi = DuelQuestionFactory.historyItemsFor('HST1-241-03-P');
      expect(jeongmi.map((e) => e.id), contains('HST1-241-03-P-7'));
      expect(jeongmi.any((e) => e.question.contains('통감의 지도를 받는다')), isTrue);

      final maps = DuelQuestionFactory.historyItemsFor('HST1-154-03-P');
      expect(maps.map((e) => e.id), contains('HST1-154-03-P-6'));
    });

    test('중등 새 단원(614·615·616·642-04)과 개편 611이 대결에 나온다', () {
      final tree = DuelStageTrees.historyTree();
      final zoneIds = [for (final z in tree) z.id];
      for (final id in ['h2-611', 'h2-614', 'h2-615', 'h2-616', 'h2-642']) {
        expect(zoneIds, contains('hist:$id'));
      }
      final leaves = {for (final z in tree) ...z.children.map((c) => c.id)};
      const topics = [
        'HST2-611-01',
        'HST2-611-02',
        'HST2-611-03',
        'HST2-614-01',
        'HST2-614-02',
        'HST2-614-03',
        'HST2-615-01',
        'HST2-615-02',
        'HST2-615-03',
        'HST2-616-01',
        'HST2-616-02',
        'HST2-616-03',
        'HST2-642-04',
      ];
      for (final t in topics) {
        final picked = leaves.where((id) => id.startsWith('$t-')).toList();
        expect(picked, hasLength(1), reason: t);
        final items = DuelQuestionFactory.historyItemsFor(picked.single);
        expect(items, hasLength(6), reason: t);
        expect(items.every((q) => q.id.startsWith('$t-P-')), isTrue);
      }
      final qs = DuelQuestionFactory.build(
        subject: HomeworkSubject.history,
        stageIds: [
          for (final t in topics)
            leaves.firstWhere((id) => id.startsWith('$t-')),
        ],
        count: 40,
        seed: 3,
      );
      expect(qs.length, 40);
      expect(qs.every((q) => topics.any((t) => q.id.contains(t))), isTrue);
      // 611에는 옛 주제(동학·대한 제국)가 남지 않는다.
      for (final t in ['HST2-611-02', 'HST2-611-03']) {
        final text = DuelQuestionFactory.historyItemsFor(
          '$t-P',
        ).map((q) => '${q.question} ${q.choices.join(' ')}').join(' ');
        expect(text.contains('동학'), isFalse, reason: t);
        expect(text.contains('대한 제국'), isFalse, reason: t);
      }
    });

    test('같은 씨앗이면 같은 역사 문항·보기 순서', () {
      final stageIds = [
        for (final zone in DuelStageTrees.historyTree().take(2))
          ...zone.children.take(3).map((c) => c.id),
      ];
      expect(stageIds, isNotEmpty);
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.history,
        stageIds: stageIds,
        count: 10,
        seed: seed,
      );
      final a = make(7);
      final b = make(7);
      expect(a.length, 10);
      expect(a.every((q) => !q.isBuild), isTrue);
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
      expect(a.map((q) => q.id).toSet().length, a.length);
    });
  });

  group('공통', () {
    test('같은 씨앗 → 같은 문항·같은 보기 순서, 중복 없음', () {
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: [
          for (final r in DuelStageTrees.scienceTree().take(2))
            ...r.children.take(3).map((c) => c.id),
        ],
        count: 15,
        seed: seed,
      );
      final a = make(42);
      final b = make(42);
      expect(a, isNotEmpty);
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
      expect(a.map((q) => q.id).toSet().length, a.length);
      expect(a.map(DuelQuestionFactory.contentKey).toSet().length, a.length);
      for (final q in a) {
        _expectValidChoice(q);
      }
    });

    test('과학 그림 문항은 경로가 붙고 같은 씨앗이면 같다', () {
      final items = DuelQuestionFactory.scienceItemsFor('P-ME-C2-03');
      expect(items.any((i) => i.imageAsset != null), isTrue);
      List<DuelQuestion> make(int seed) => DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: ['P-ME-C2-03'],
        count: 10,
        seed: seed,
      );
      final a = make(11);
      final b = make(11);
      expect(a, isNotEmpty);
      expect(
        a.any((q) => q.imageAsset.isNotEmpty || q.sceneAsset.isNotEmpty),
        isTrue,
      );
      expect([for (final q in a) q.toMap()], [for (final q in b) q.toMap()]);
      for (final q in a) {
        final map = q.toMap();
        if (map['imageAsset'] != null) {
          expect(map['imageAsset'], isA<String>());
        }
      }
    });

    test('과학 정답 위치가 한쪽에 몰리지 않는다', () {
      final ids = [
        for (final r in DuelStageTrees.scienceTree())
          for (final c in r.children) c.id,
      ];
      final qs = DuelQuestionFactory.build(
        subject: HomeworkSubject.science,
        stageIds: ids,
        count: 200,
        seed: 9,
      );
      final counts = List<int>.filled(6, 0);
      for (final q in qs) {
        counts[q.correctIndex]++;
      }
      expect(counts.first / qs.length, lessThan(0.45), reason: '$counts');
    });

    test('대결 사회 나무는 통합사회1·2이고 숙제 나무는 2만 둔다', () async {
      List<String> leafIds(List<HomeworkTreeNode> roots) {
        final out = <String>[];
        void walk(HomeworkTreeNode n) {
          if (n.isLeaf) {
            out.add(n.id);
          } else {
            for (final c in n.children) {
              walk(c);
            }
          }
        }

        for (final n in roots) {
          walk(n);
        }
        return out;
      }

      final duel = await DuelStageTrees.forSubject(HomeworkSubject.social);
      expect(duel.where((zone) => !zone.id.startsWith('duel-elective:')).map((n) => n.titleKo), [
        '중등 사회① · 사회②',
        '통합사회1',
        '통합사회2',
        '사회와 문화',
        '경제',
        '동아시아 역사 기행',
        '세계사',
      ]);
      final leaves = leafIds(
        duel.where((zone) => !zone.id.startsWith('duel-elective:')).toList(),
      );
      expect(
        leaves,
        containsAll([
          'rev-social:INT1-01',
          'rev-social:INT1-12',
          'rev-social:INT2-01',
          'rev-social:INT2-07B',
          'rev-social:INT2-16',
        ]),
      );
      expect(
        leaves.where((id) => id.startsWith('rev-social:INT1-')).length,
        12,
      );
      expect(
        leaves.where((id) => id.startsWith('rev-social:INT2-')).length,
        17,
      );
      expect(leaves.length, 101);

      final homework = leafIds(HomeworkCurriculumTrees.socialTree());
      expect(homework, leaves);
      for (final id in homework) {
        final pool = DuelQuestionFactory.socialItemsFor(id);
        expect(pool, isNotEmpty, reason: id);
        expect(
          pool.where(
            (q) => q.answerIndex < 0 || q.answerIndex >= q.choices.length,
          ),
          isEmpty,
        );
      }
      final revisedPaper = DuelQuestionFactory.build(
        subject: HomeworkSubject.social,
        stageIds: ['rev-social:ECO-01', 'rev-social:INT2-07B'],
        count: 10,
        seed: 218,
      );
      expect(revisedPaper, hasLength(10));
      expect(revisedPaper.any((q) => q.id.startsWith('ECO-01')), isTrue);
      expect(revisedPaper.any((q) => q.id.startsWith('INT2-07B')), isTrue);

      final paper = DuelQuestionFactory.build(
        subject: HomeworkSubject.social,
        stageIds: ['INT1-01'],
        count: 5,
        seed: 1,
      );
      expect(paper.length, 5);
      expect(paper.every((q) => q.gloss.isEmpty), isTrue);
    });

    test('사회 해설은 한글 뜻 칸에 넣지 않고 지문은 남긴다', () {
      final items = DuelQuestionFactory.socialItemsFor('INT2-01');
      expect(
        items.any((item) => item.explanation.contains('성과에 대한 보상')),
        isTrue,
      );
      final paper = DuelQuestionFactory.build(
        subject: HomeworkSubject.social,
        stageIds: ['INT2-01'],
        count: items.length,
        seed: 3,
      );
      expect(paper, isNotEmpty);
      expect(paper.every((q) => q.gloss.isEmpty), isTrue);
      expect(paper.any((q) => q.prompt.contains('성과를 낸 사람')), isTrue);
      expect(paper.any((q) => q.sentence.isNotEmpty), isTrue);
      for (final q in paper) {
        _expectValidChoice(q);
      }
    });

    test('type 없는 예전 문항은 객관식', () {
      final q = DuelQuestion.fromMap({
        'id': 'old',
        'prompt': 'p',
        'sentence': '',
        'options': ['a', 'b'],
        'correctIndex': 1,
      });
      expect(q.isBuild, isFalse);
      expect(q.answerLabel, 'b');
    });
  });

  group('보기 섞기(모든 과목, 대결실 포함)', () {
    // 같은 방(씨앗)은 같은 순서, 방이 바뀌면 순서가 바뀐다. 정답 추적은 유지.
    List<DuelQuestion> make(
      HomeworkSubject subject,
      List<String> ids,
      int seed,
    ) => DuelQuestionFactory.build(
      subject: subject,
      stageIds: ids,
      count: 12,
      seed: seed,
    );

    test('역사: 원본 정답 글자는 그대로 정답이고 위치는 씨앗마다 달라진다', () {
      final stageIds = [
        for (final zone in DuelStageTrees.historyTree().take(2))
          ...zone.children.take(3).map((c) => c.id),
      ];
      final sources = <String, ({List<String> choices, int correct})>{};
      for (final id in stageIds) {
        for (final it in DuelQuestionFactory.historyItemsFor(id)) {
          sources[it.id] = (choices: it.choices, correct: it.correctIndex);
        }
      }
      final positions = <int>{};
      var reordered = 0;
      for (var seed = 1; seed <= 12; seed++) {
        final qs = make(HomeworkSubject.history, stageIds, seed);
        expect(qs, isNotEmpty);
        for (final q in qs) {
          _expectValidChoice(q);
          final src = sources[q.id];
          if (src == null) continue;
          expect(q.answerLabel, src.choices[src.correct].trim(), reason: q.id);
          expect(
            q.options.toSet(),
            src.choices.map((c) => c.trim()).where((c) => c.isNotEmpty).toSet(),
            reason: q.id,
          );
          positions.add(q.correctIndex);
          if (q.correctIndex != src.correct) reordered++;
        }
      }
      expect(positions.length, greaterThan(2), reason: '$positions');
      expect(reordered, greaterThan(0));
      expect(
        [for (final q in make(HomeworkSubject.history, stageIds, 5)) q.toMap()],
        [for (final q in make(HomeworkSubject.history, stageIds, 5)) q.toMap()],
      );
    });

    test('사회: 객관식은 섞고 O/X는 O, X 순서를 지킨다', () {
      final qs = <DuelQuestion>[];
      for (var seed = 1; seed <= 10; seed++) {
        qs.addAll(make(HomeworkSubject.social, ['INT2-01', 'INT2-02'], seed));
      }
      expect(qs, isNotEmpty);
      final mcPositions = <int>{};
      for (final q in qs) {
        _expectValidChoice(q);
        final ox = q.options.length == 2 && q.options[0] == 'O';
        if (ox) {
          expect(q.options, ['O', 'X']);
        } else {
          mcPositions.add(q.correctIndex);
        }
      }
      if (mcPositions.isNotEmpty) {
        expect(mcPositions.length, greaterThan(1), reason: '$mcPositions');
      }
    });

    test('국어도 방마다 보기 위치가 달라지고 같은 씨앗은 같다', () {
      final stageIds = [
        for (final r in DuelStageTrees.koreanTree().take(2))
          ...r.children.take(3).map((c) => c.id),
      ];
      expect(stageIds, isNotEmpty);
      final positions = <int>{};
      for (var seed = 1; seed <= 12; seed++) {
        for (final q in make(HomeworkSubject.korean, stageIds, seed)) {
          _expectValidChoice(q);
          positions.add(q.correctIndex);
        }
      }
      expect(positions.length, greaterThan(2), reason: '$positions');
      expect(
        [for (final q in make(HomeworkSubject.korean, stageIds, 3)) q.toMap()],
        [for (final q in make(HomeworkSubject.korean, stageIds, 3)) q.toMap()],
      );
    });
  });
}
