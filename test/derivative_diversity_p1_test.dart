import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/data/derivative_bank.dart';
import 'package:morpheusmath/features/math_training/data/derivative_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_theory_p1.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_practice.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  group('미분 P1 신판 1단원', () {
    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains('H-DER-01'));
      expect(
        DerivativePractice.typesFor('H-DER-01').map((type) => type.id),
        orderedEquals(const [
          'd01_avg_rate',
          'd01_def_limit',
          'd01_graph_interp',
          'd01_zero_denom',
          'd01_const_cond',
        ]),
      );
    });

    test('Word B·T 고정 문항 18개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel('H-DER-01');
      expect(fixed, hasLength(18));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(problem.practiceTypeId, isNotNull);
      }
    });

    for (final type in const [
      'd01_avg_rate',
      'd01_def_limit',
      'd01_graph_interp',
      'd01_zero_denom',
      'd01_const_cond',
    ]) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 80; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1009 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(
              _options(problem.question).toSet().length,
              5,
              reason: problem.question,
            );
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30));
        expect(modes.length, greaterThanOrEqualTo(3));
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 중복 없이 5지선다로 조립된다', () {
        final round = DerivativeBank.round(
          levelId: 'H-DER-01',
          count: count,
          typeId: '',
          random: Random(701 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        for (final problem in round) {
          expect(_options(problem.question), hasLength(5));
          expect(
            _options(problem.question).toSet(),
            hasLength(5),
            reason: problem.question,
          );
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
          expect(problem.practiceTypeId, isNotNull);
        }
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in DerivativePractice.typesFor('H-DER-01')) {
        final round = DerivativeBank.round(
          levelId: 'H-DER-01',
          count: 10,
          typeId: type.id,
          random: Random(type.id.hashCode),
        );
        expect(round, hasLength(10), reason: type.id);
        expect(
          round.every((problem) => problem.practiceTypeId == type.id),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type.id,
        );
      }
    });

    test('개념 페이지는 3개 대화와 8개 개념문제로 구성된다', () {
      final pages = DerivativeTheoryP1.pagesFor('H-DER-01');
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 변화량을 왜 나누나요?',
          '2. 한 점에서의 기울기는 어떻게 볼까요?',
          '3. y값과 미분계수는 달라요',
        ]),
      );
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.key),
          hasLength(1),
        );
      }
    });

    test('이식 범위에 금지 표현이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor('H-DER-01'),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: 'H-DER-01',
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['비상수', '이계도함수', "f''", '높이']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P1 신판 2단원', () {
    const typeIds = [
      'd02_def_function',
      'd02_value_slope',
      'd02_derivative_graph',
      'd02_domain_points',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains('H-DER-02'));
      expect(
        DerivativePractice.typesFor('H-DER-02').map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 고정 문항 10개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel('H-DER-02');
      expect(fixed, hasLength(10));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 80; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1013 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(
              _options(problem.question).toSet(),
              hasLength(5),
              reason: problem.question,
            );
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: 'H-DER-02',
          count: count,
          typeId: '',
          random: Random(1202 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: 'H-DER-02',
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 202),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·4개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor('H-DER-02');
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 점마다 기울기를 대응시켜요',
          '2. 정의로 전체 대응 규칙을 찾아요',
          '3. 두 그래프의 y값은 뜻이 달라요',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        final key = page.turns.singleWhere(
          (turn) => turn.kind == TheoryChatTurnKind.key,
        );
        expect(key.text.split('\n'), hasLength(3));
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 4);
    });

    test('도함수 그래프 유형에는 실제 그래프 정보가 포함된다', () {
      var graphCount = 0;
      for (var seed = 0; seed < 60; seed++) {
        final generated = DerivativeGeneratorsP1.generate(
          typeId: 'd02_derivative_graph',
          count: 12,
          random: Random(seed),
        );
        graphCount += generated
            .where((problem) => problem.functionExtras != null)
            .length;
      }
      expect(graphCount, greaterThan(0));
    });

    test('2단원 이식 범위에 금지 표현이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor('H-DER-02'),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: 'H-DER-02',
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['비상수', '이계도함수', "f''", '높이']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P1 신판 3단원', () {
    const typeIds = [
      'd03_judge',
      'd03_piece_const',
      'd03_abs_point',
      'd03_combo_view',
      'd03_fix_error',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains('H-DER-03'));
      expect(
        DerivativePractice.typesFor('H-DER-03').map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 13개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel('H-DER-03');
      expect(fixed, hasLength(13));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 80; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1019 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(
              _options(problem.question).toSet(),
              hasLength(5),
              reason: problem.question,
            );
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: 'H-DER-03',
          count: count,
          typeId: '',
          random: Random(1303 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: 'H-DER-03',
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 303),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·4개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor('H-DER-03');
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 이어짐과 기울기는 다른 조건이에요',
          '2. 왜 미분가능하면 연속일까요?',
          '3. 경계에서는 실제 함수값부터 확인해요',
        ]),
      );
      var figures = 0;
      for (var i = 0; i < chats.length; i++) {
        final page = TheoryChatPage.tryParse(chats[i])!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        final key = page.turns.singleWhere(
          (turn) => turn.kind == TheoryChatTurnKind.key,
        );
        expect(key.text.split('\n'), hasLength(i == 2 ? 4 : 3));
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 4);
    });

    test('3단원 이식 범위에 금지 표현과 ^ 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor('H-DER-03'),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: 'H-DER-03',
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['비상수', '이계도함수', "f''", '높이', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P1 신판 4단원', () {
    const levelId = 'H-DER-17';
    const typeIds = [
      'd04_mark_approach',
      'd04_piece_flag',
      'd04_table_sufficiency',
      'd04_abs_poly_nd',
      'd04_piece_nd_points',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 13개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(13));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 100; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1021 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(
              _options(problem.question).toSet(),
              hasLength(5),
              reason: problem.question,
            );
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1417 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 417),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('표시점 그래프 8종과 구간별 그래프 5종 이상이 실제 도형 정보로 연결된다', () {
      final localShapes = <String>{};
      final pieceShapes = <String>{};
      for (var seed = 0; seed < 160; seed++) {
        for (final problem in DerivativeGeneratorsP1.generate(
          typeId: 'd04_mark_approach',
          count: 12,
          random: Random(seed * 31 + 7),
        )) {
          final sides = problem.geometryExtras?.markedSides;
          if (sides != null &&
              sides.length >= 2 &&
              sides.first == 'derivativeShape') {
            localShapes.add(sides[1]);
          }
        }
        for (final problem in DerivativeGeneratorsP1.generate(
          typeId: 'd04_piece_nd_points',
          count: 12,
          random: Random(seed * 37 + 11),
        )) {
          final sides = problem.geometryExtras?.markedSides;
          if (sides != null && sides.length >= 20 && sides.first == 'piece6') {
            pieceShapes.add(sides.join('|'));
          }
        }
      }
      expect(localShapes, hasLength(8));
      expect(pieceShapes.length, greaterThanOrEqualTo(5));
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·7개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 표시점과 접근 경로를 따로 읽어요',
          '2. 점의 값만 바꾸면 무엇이 달라질까요?',
          '3. 여러 점에서는 필요한 근거를 표로 정리해요',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        expect(
          page.turns
              .singleWhere((turn) => turn.kind == TheoryChatTurnKind.key)
              .text
              .split('\n'),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 7);
    });

    test('4단원 이식 범위에 금지 표현과 ^ 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 50; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['비상수', '이계도함수', "f''", '높이', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P1 신판 5단원', () {
    const levelId = 'H-DER-18';
    const typeIds = [
      'd05_secant_tangent',
      'd05_shift_invariance',
      'd05_info_sufficiency',
      'd05_rate_order',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 고정 문항 7개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(7));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 120; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1031 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(
              _options(problem.question).toSet(),
              hasLength(5),
              reason: problem.question,
            );
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1518 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 518),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('8가지 곡선 모양이 실제 그래프 정보로 연결된다', () {
      final shapeIds = <String>{};
      for (var seed = 0; seed < 240; seed++) {
        for (final type in typeIds) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 10,
            random: Random(seed * 41 + type.hashCode),
          );
          for (final problem in generated) {
            final labels = problem.geometryExtras?.labels;
            if (labels != null && labels.length > 3) shapeIds.add(labels[3]);
          }
        }
      }
      expect(shapeIds, hasLength(8));
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·8개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 먼저 어느 점과 어느 직선인지 골라요',
          '2. 할선과 접선은 비교 기준이 달라요',
          '3. 위로 옮겨도 원점은 그대로예요',
        ]),
      );
      var figures = 0;
      for (var i = 0; i < chats.length; i++) {
        final page = TheoryChatPage.tryParse(chats[i])!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        expect(
          page.turns
              .singleWhere((turn) => turn.kind == TheoryChatTurnKind.key)
              .text
              .split('\n'),
          hasLength(i == 1 ? 4 : 3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 8);
    });

    test('5단원 이식 범위에 금지 표현과 ^ 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 50; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['비상수', '이계도함수', "f''", '높이', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P1 신판 6단원', () {
    const levelId = 'H-DER-04';
    const typeIds = [
      'd06_power_rule',
      'd06_fix_error',
      'd06_const_cond',
      'd06_many_factors',
      'd06_fraction_coeff',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 12개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(12));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.explanation.trim(), isNotEmpty);
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 140; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1061 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1604 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 604),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·1개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 나누고 나면 무엇이 남을까요?',
          '2. 상수배와 합·차는 변화량도 나뉘어요',
          '3. 식을 정리하고, 조건에 맞는 식을 골라요',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 1);
      final ox = quizzes
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .where((page) => page.options.length == 2)
          .toList();
      expect(ox.where((page) => page.correctIndex == 0), hasLength(3));
      expect(ox.where((page) => page.correctIndex == 1), hasLength(3));
      final diagram = CalculusTheoryDiagrams.extrasFor(
        '__DIAGRAM:der06_power_area__',
      );
      expect(diagram, isNotNull);
      expect(diagram!.labels.first, 'powerArea');
    });

    test('6단원 이식 범위에 금지 표현과 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 50; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const [
        '비상수',
        '이계도함수',
        "f''",
        '높이',
        '^',
        'H-DER-',
      ]) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 7단원', () {
    const levelId = 'H-DER-05';
    const typeIds = [
      'd07_product_basic',
      'd07_fix_error',
      'd07_value_vs_rate',
      'd07_const_cond',
      'd07_square_form',
      'd07_expand_hard',
      'd07_limit_product',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 11개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(11));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.explanation.trim(), isNotEmpty);
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 160; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1073 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1705 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 705),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 4개 대화·7개 개념문제·1개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(4));
      expect(quizzes, hasLength(7));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 공식의 증명: 두 길이가 함께 바뀌면 넓이는 어떻게 변할까요?',
          '2. 상수배와 두 같은 인자도 곱이에요',
          '3. 값이 0인 것과 변화율이 0인 것은 달라요',
          '4. 공식의 용도: 곱의 미분법은 언제 편할까요?',
        ]),
      );
      var figures = 0;
      for (var i = 0; i < chats.length; i++) {
        final page = TheoryChatPage.tryParse(chats[i])!;
        final expectedTurns = i == 3 ? 6 : 3;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(expectedTurns),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(expectedTurns),
        );
        expect(
          page.turns
              .singleWhere((turn) => turn.kind == TheoryChatTurnKind.key)
              .text
              .split('\n'),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 1);
      final ox = quizzes
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .where((page) => page.options.length == 2)
          .toList();
      expect(ox.where((page) => page.correctIndex == 0), hasLength(2));
      expect(ox.where((page) => page.correctIndex == 1), hasLength(3));
      final all = pages.join('\n');
      expect(all, contains('f′(1)=1·0+1·5=5'));
      expect(all, contains('f′(2)=u′(2)v(2)+u(2)v′(2)=0'));
      final diagram = CalculusTheoryDiagrams.extrasFor(
        '__DIAGRAM:der07_product_area__',
      );
      expect(diagram, isNotNull);
      expect(diagram!.labels.first, 'productArea');
    });

    test('7단원 이식 범위에 금지 표현과 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 60; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const [
        '비상수',
        '이계도함수',
        "f''",
        '높이',
        '^',
        'H-DER-',
      ]) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 8단원', () {
    const levelId = 'H-DER-07';
    const typeIds = [
      'd08_chain_value',
      'd08_power_form',
      'd08_table_chain',
      'd08_fix_error',
      'd08_power_product',
      'd08_limit_identity',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 11개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(11));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.explanation.trim(), isNotEmpty);
      }
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 180; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1103 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1805 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 805),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 5개 대화·7개 개념문제·1개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(12));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(5));
      expect(quizzes, hasLength(7));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 공식의 증명(1): 바깥 함수가 받는 입력을 따라가요',
          '2. 공식의 증명(2): 안쪽 변화량이 0이어도 성립하는 방법이에요',
          '3. 사용 전에 구별할 것',
          '4. 곱의 미분법 반복 → 거듭제곱 꼴',
          '5. 공식의 용도',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(greaterThanOrEqualTo(3)),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(greaterThanOrEqualTo(3)),
        );
        expect(
          page.turns
              .singleWhere((turn) => turn.kind == TheoryChatTurnKind.key)
              .text
              .split('\n'),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 1);
      final parsed = quizzes
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>();
      final ox = parsed.where((page) => page.options.length == 2).toList();
      expect(ox.where((page) => page.correctIndex == 0), hasLength(3));
      expect(ox.where((page) => page.correctIndex == 1), hasLength(2));
      final all = pages.join('\n');
      expect(all, contains('f′(2)=0'));
      expect(all, contains('f′(1)=160·(−1)+32·3=−64'));
      final diagram = CalculusTheoryDiagrams.extrasFor(
        '__DIAGRAM:der08_chain_flow__',
      );
      expect(diagram, isNotNull);
      expect(diagram!.labels.first, 'chainFlow');
    });

    test('8단원 이식 범위에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 60; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 9단원', () {
    const levelId = 'H-DER-08';
    const typeIds = [
      'd09_tangent_basic',
      'd09_given_slope',
      'd09_parallel_perp',
      'd09_through_intercept',
      'd09_line_cond',
      'd09_two_curves',
      'd09_param_const',
      'd09_cross_vs_tangent',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B·T 고정 문항 17개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(17));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.explanation.trim(), isNotEmpty);
      }
      final all = fixed.map((problem) => problem.question).join('\n');
      expect(all, contains('y=3x−2'));
      expect(all, contains('y=9x−16과 y=9x+16'));
      expect(all, contains('(6,−5)'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 220; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1201 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(1905 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 905),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·2개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 한 점과 기울기가 직선 하나를 정해요',
          '2. 접함은 통과와 기울기 일치예요',
          '3. 교점 개수나 가로지름으로 정하지 않아요',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 2);
      expect(
        CalculusTheoryDiagrams.extrasFor(
          '__DIAGRAM:der09_tangent_conditions__',
        ),
        isNotNull,
      );
      expect(
        CalculusTheoryDiagrams.extrasFor('__DIAGRAM:der09_tangent_crossing__'),
        isNotNull,
      );
      final parsed = quizzes
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>();
      final ox = parsed.where((page) => page.options.length == 2).toList();
      expect(ox.where((page) => page.correctIndex == 0), hasLength(3));
      expect(ox.where((page) => page.correctIndex == 1), hasLength(3));
    });

    test('9단원 이식 범위에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 60; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 10단원', () {
    const levelId = 'H-DER-09';
    const typeIds = [
      'd10_hypothesis',
      'd10_find_c',
      'd10_fix_error',
      'd10_mvt_inequality',
      'd10_aux_function',
    ];

    test('유형 카탈로그와 레벨 연결이 일치한다', () {
      expect(DerivativePractice.handles, contains(levelId));
      expect(
        DerivativePractice.typesFor(levelId).map((type) => type.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 고정 문항 7개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(7));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.explanation.trim(), isNotEmpty);
      }
      final all = fixed.map((problem) => problem.question).join('\n');
      expect(all, contains('8/3'));
      expect(all, contains('11/6'));
      expect(all, contains('L(x)=3x+2'));
      expect(all, contains('c=1/2'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 220; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1301 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차는 유형을 고르게 섞고 중복이 없다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2010 + count),
        );
        expect(round, hasLength(count));
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          expect(_options(problem.question), hasLength(5));
          expect(_options(problem.question).toSet(), hasLength(5));
          expect(int.parse(problem.answer), inInclusiveRange(1, 5));
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in typeIds) {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode ^ 1005),
        );
        expect(round, hasLength(10), reason: type);
        expect(
          round.every((problem) => problem.practiceTypeId == type),
          isTrue,
        );
        expect(
          round
              .map(
                (problem) => DerivativeGeneratorsP1.stemKey(problem.question),
              )
              .toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('개념 페이지는 Word와 같은 3개 대화·8개 개념문제·2개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(quizzes, hasLength(8));
      expect(
        chats.map((raw) => TheoryChatPage.tryParse(raw)!.title),
        orderedEquals(const [
          '1. 같은 끝값 사이에 수평 접선이 있어요',
          '2. 끝점 할선과 평행한 접선을 찾아요',
          '3. 가정이 깨지면 보장과 실제 존재를 구별해요',
        ]),
      );
      var figures = 0;
      for (final raw in chats) {
        final page = TheoryChatPage.tryParse(raw)!;
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.student),
          hasLength(3),
        );
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.teacher),
          hasLength(3),
        );
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(figures, 2);
      expect(
        CalculusTheoryDiagrams.extrasFor('__DIAGRAM:der10_rolle_hypothesis__'),
        isNotNull,
      );
      expect(
        CalculusTheoryDiagrams.extrasFor('__DIAGRAM:der10_mvt_secant__'),
        isNotNull,
      );
      final parsed = quizzes
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>();
      final ox = parsed.where((page) => page.options.length == 2).toList();
      expect(ox.where((page) => page.correctIndex == 0), hasLength(2));
      expect(ox.where((page) => page.correctIndex == 1), hasLength(4));
    });

    test('10단원 이식 범위에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 60; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((problem) => [problem.question, problem.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 11단원', () {
    const levelId = 'H-DER-10';
    const typeIds = [
      'd11_read_extremum',
      'd11_not_extremum',
      'd11_const_extremum',
      'd11_monotone_cond',
      'd11_no_extremum',
      'd11_product_extremum',
    ];
    const defaultIds = [
      'd11_read_extremum',
      'd11_not_extremum',
      'd11_const_extremum',
      'd11_monotone_cond',
      'd11_no_extremum',
    ];

    test('유형 카탈로그와 기본·심화 출제 범위가 일치한다', () {
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
      expect(
        DerivativePractice.defaultTypeIdsFor(levelId),
        orderedEquals(defaultIds),
      );
    });

    test('Word B·T 고정 문항 12개를 모두 5지선다로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(12));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('(3,0)'));
      expect(all, contains('0≤a≤12'));
      expect(all, contains('f(1)−f′(1)'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 220; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 1401 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 심화를 제외하고 기본 유형을 고르게 섞는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2110 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        expect(
          round.every((e) => defaultIds.contains(e.practiceTypeId)),
          isTrue,
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (v) => v + 1,
            ifAbsent: () => 1,
          );
        }
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('심화 유형을 직접 선택하면 10문항을 출제한다', () {
      final round = DerivativeBank.round(
        levelId: levelId,
        count: 10,
        typeId: 'd11_product_extremum',
        random: Random(1110),
      );
      expect(round, hasLength(10));
      expect(
        round.every((e) => e.practiceTypeId == 'd11_product_extremum'),
        isTrue,
      );
    });

    test('개념 페이지는 Word와 같은 4개 대화·8개 문제·6개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(12));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(4));
      expect(quizzes, hasLength(8));
      final figures = chats
          .expand((raw) => TheoryChatPage.tryParse(raw)!.turns)
          .where((turn) => turn.kind == TheoryChatTurnKind.figure)
          .toList();
      expect(figures, hasLength(6));
      for (final marker in const [
        'der11_derivative_sign',
        'der11_single_slope',
        'der11_local_extrema',
        'der11_flat_point',
        'der11_even_root',
        'der11_separated_extrema',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('11단원 이식 범위에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 12단원', () {
    const levelId = 'H-DER-22';
    const typeIds = [
      'd12c_coeff_change',
      'd12c_shape_discriminant',
      'd12c_derivative_graph',
      'd12c_inflection_symmetry',
      'd12c_coefficient_sign',
    ];

    test('확정 레벨 ID와 유형 카탈로그가 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
      expect(DerivativePractice.defaultTypeIdsFor(levelId), typeIds);
    });

    test('Word B 12개와 T 16개를 합친 고정 문항 28개를 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(28));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('변곡점 (2,3)'));
      expect(all, contains('k>−6'));
      expect(all, contains('a,b,c,d 가운데 양수인 계수'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 260; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2213 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 다섯 유형을 고르게 섞는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2212 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (v) => v + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 10개 대화·12개 문제·9개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(22));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(10));
      expect(quizzes, hasLength(12));
      final figures = chats
          .expand((raw) => TheoryChatPage.tryParse(raw)!.turns)
          .where((turn) => turn.kind == TheoryChatTurnKind.figure)
          .toList();
      expect(figures, hasLength(9));
      for (final marker in const [
        'der12_quadratic_coeff',
        'der12_leading_coeff',
        'der12_vertical_shift',
        'der12_linear_coeff',
        'der12_quadratic_term',
        'der12_discriminant_shapes',
        'der12_extrema_symmetry',
        'der12_derivative_graph',
        'der12_coefficient_signs',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('12단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 13단원', () {
    const levelId = 'H-DER-23';
    const typeIds = [
      'd13q_coeff_change',
      'd13q_shape_extrema',
      'd13q_derivative_graph',
      'd13q_symmetry',
      'd13q_coefficient_sign',
    ];

    test('확정 레벨 ID와 유형 카탈로그가 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
      expect(DerivativePractice.defaultTypeIdsFor(levelId), typeIds);
    });

    test('Word B 12개와 T 16개를 합친 고정 문항 28개를 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(28));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('서로 다른 네 실근'));
      expect(all, contains('극댓값 17, 극솟값 1'));
      expect(all, contains('0이 아닌 계수 가운데 양수'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 280; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2311 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 다섯 유형을 고르게 섞는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2313 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (v) => v + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 11개 대화·12개 문제·9개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(23));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(11));
      expect(quizzes, hasLength(12));
      final figures = chats
          .expand((raw) => TheoryChatPage.tryParse(raw)!.turns)
          .where((turn) => turn.kind == TheoryChatTurnKind.figure)
          .toList();
      expect(figures, hasLength(9));
      for (final marker in const [
        'der13_leading_coeff',
        'der13_vertical_shift',
        'der13_quadratic_term',
        'der13_even_symmetry',
        'der13_linear_tilt',
        'der13_cubic_term',
        'der13_extrema_cases',
        'der13_derivative_graph',
        'der13_coefficient_signs',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('13단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 14단원', () {
    const levelId = 'H-DER-16';
    const typeIds = [
      'd12_k_roots',
      'd12_interval_roots',
      'd12_fix_multiplicity',
      'd12_line_intersect',
      'd12_sign_interval',
    ];

    test('레벨 ID와 다섯 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(DerivativePractice.typesFor(levelId).map((e) => e.id), orderedEquals(typeIds));
      expect(DerivativePractice.defaultTypeIdsFor(levelId), typeIds);
    });

    test('Word 기본 문항 7개를 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(7));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('제한 구간 (−1,3]'));
      expect(all, contains('도함수가 f′(x)=3(x−2)(x+2)'));
      expect(all, contains('직선 y=x+1'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 260; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2411 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 다섯 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2414 + count),
        );
        expect(round, hasLength(count));
        expect(round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(), hasLength(count));
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(problem.practiceTypeId!, (v) => v + 1, ifAbsent: () => 1);
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 4개 대화·8개 문제·4개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(12));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(4));
      expect(quizzes, hasLength(8));
      final figures = chats
          .expand((raw) => TheoryChatPage.tryParse(raw)!.turns)
          .where((turn) => turn.kind == TheoryChatTurnKind.figure)
          .toList();
      expect(figures, hasLength(4));
      for (final marker in const [
        'der14_intersection_meaning',
        'der14_cubic_levels',
        'der14_monotone_cubic',
        'der14_line_intersections',
      ]) {
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'), isNotNull);
      }
    });

    test('14단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 15단원', () {
    const levelId = 'H-DER-11';
    const typeIds = [
      'd13_closed_interval',
      'd13_all_x_ineq',
      'd13_solution_exists',
      'd13_application',
      'd13_letter_interval',
      'd13_half_range_ineq',
    ];

    test('레벨 ID와 여섯 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(DerivativePractice.typesFor(levelId).map((e) => e.id), orderedEquals(typeIds));
      expect(DerivativePractice.defaultTypeIdsFor(levelId), typeIds);
    });

    test('Word B 7개와 T 4개를 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(11));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('열린 구간 (0,2)'));
      expect(all, contains('x≥−1인 모든 실수 x'));
      expect(all, contains('한 변이 6 cm인 정사각형 종이'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 280; seed++) {
          final generated = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2511 + type.hashCode),
          );
          for (final problem in generated) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 여섯 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2515 + count),
        );
        expect(round, hasLength(count));
        expect(round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(), hasLength(count));
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(problem.practiceTypeId!, (v) => v + 1, ifAbsent: () => 1);
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 4개 대화·8개 문제·4개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(12));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats, hasLength(4));
      expect(quizzes, hasLength(8));
      final figures = chats
          .expand((raw) => TheoryChatPage.tryParse(raw)!.turns)
          .where((turn) => turn.kind == TheoryChatTurnKind.figure)
          .toList();
      expect(figures, hasLength(4));
      for (final marker in const [
        'der15_closed_candidates',
        'der15_open_interval',
        'der15_range_existence',
        'der15_box_optimization',
      ]) {
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'), isNotNull);
      }
    });

    test('15단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 16단원', () {
    const levelId = 'H-DER-12';
    const typeIds = ['d14_one_point_values','d14_direction_change','d14_displacement_distance','d14_table_motion','d14_two_points','d14_velocity_zero_cond'];

    test('레벨 ID와 여섯 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(DerivativePractice.typesFor(levelId).map((e) => e.id), orderedEquals(typeIds));
    });
    test('Word B 7개와 T 4개를 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(11));
      for (final p in fixed) { expect(_options(p.question), hasLength(5)); expect(_options(p.question).toSet(), hasLength(5)); expect(typeIds, contains(p.practiceTypeId)); }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('v(t)=(t−1)²(t−3)'));
      expect(all, contains('총 이동거리는 정확히 정할 수 없다'));
      expect(all, contains('운동 방향을 바꾸지 않도록'));
    });
    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems=<String>{}; final modes=<String>{};
        for (var seed=0; seed<280; seed++) {
          for (final p in DerivativeGeneratorsP1.generate(typeId:type,count:15,random:Random(seed*2611+type.hashCode))) {
            stems.add(DerivativeGeneratorsP1.stemKey(p.question)); modes.add(DerivativeGeneratorsP1.askModeOf(p.question));
            expect(_options(p.question), hasLength(5)); expect(_options(p.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason:type); expect(modes.length, greaterThanOrEqualTo(3), reason:type);
      });
    }
    for (final count in const [10,20,40]) {
      test('전체 $count문항은 여섯 유형을 고르게 섞고 중복되지 않는다', () {
        final round=DerivativeBank.round(levelId:levelId,count:count,typeId:'',random:Random(2616+count));
        expect(round,hasLength(count)); expect(round.map((e)=>DerivativeGeneratorsP1.stemKey(e.question)).toSet(),hasLength(count));
        final counts=<String,int>{}; for(final p in round){counts.update(p.practiceTypeId!, (v)=>v+1,ifAbsent:()=>1);} expect(counts.keys,containsAll(typeIds));
        final values=counts.values.toList()..sort(); expect(values.last-values.first,lessThanOrEqualTo(1));
      });
    }
    test('개념 페이지는 4개 대화·8개 문제·4개 그림이다', () {
      final pages=DerivativeTheoryP1.pagesFor(levelId); expect(pages,hasLength(12));
      final chats=pages.where(TheoryChatPage.looksLike).toList(); expect(chats,hasLength(4)); expect(pages.where(TheoryMcPage.looksLike),hasLength(8));
      final figures=chats.expand((e)=>TheoryChatPage.tryParse(e)!.turns).where((e)=>e.kind==TheoryChatTurnKind.figure); expect(figures,hasLength(4));
      for(final marker in const ['der16_motion_quantities','der16_direction_change','der16_speed_acceleration','der16_displacement_distance']){expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),isNotNull);}
    });
    test('16단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all=[...DerivativeTheoryP1.pagesFor(levelId),for(var seed=0;seed<40;seed++)...DerivativeBank.round(levelId:levelId,count:20,typeId:'',random:Random(seed)).expand((p)=>[p.question,p.explanation])].join('\n');
      for(final forbidden in const ['H-DER-','^']){expect(all,isNot(contains(forbidden)),reason:forbidden);}
    });
  });

  group('미분 P2 신판 17단원', () {
    const levelId = 'H-DER-13';
    const typeIds = [
      'd15_external_lines',
      'd15_point_condition',
      'd15_wrong_slope',
      'd15_quadrant_cond',
    ];

    test('레벨 ID와 네 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 6개를 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(6));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('P(2,2)'));
      expect(all, contains('t로 나눈 뒤'));
      expect(all, contains('제3사분면'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 320; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2617 + type.hashCode),
          );
          for (final problem in problems) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 네 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2617 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 3개 대화·6개 문제·3개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(9));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(pages.where(TheoryMcPage.looksLike), hasLength(6));
      final figures = chats
          .expand((e) => TheoryChatPage.tryParse(e)!.turns)
          .where((e) => e.kind == TheoryChatTurnKind.figure);
      expect(figures, hasLength(3));
      for (final marker in const [
        'der17_external_point',
        'der17_root_check',
        'der17_candidate_verify',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('17단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 18단원', () {
    const levelId = 'H-DER-14';
    const typeIds = [
      'd16_slope_count',
      'd16_slope_through_point',
      'd16_point_count',
      'd16_derivative_only',
    ];

    test('레벨 ID와 네 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 6개를 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(6));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('접점 3개, 접선 2개'));
      expect(all, contains('5<k<13'));
      expect(all, contains('f(0)'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 320; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2713 + type.hashCode),
          );
          for (final problem in problems) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 네 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2713 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 3개 대화·6개 문제·3개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(9));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(pages.where(TheoryMcPage.looksLike), hasLength(6));
      final figures = chats
          .expand((e) => TheoryChatPage.tryParse(e)!.turns)
          .where((e) => e.kind == TheoryChatTurnKind.figure);
      expect(figures, hasLength(3));
      for (final marker in const [
        'der18_line_dedup',
        'der18_slope_range',
        'der18_point_condition',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('18단원 학생 화면 문자열에 내부 ID와 캐럿 거듭제곱이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 19단원', () {
    const levelId = 'H-DER-15';
    const typeIds = [
      'd17_system_restore',
      'd17_factor_restore',
      'd17_square_cond',
      'd17_abs_root_count',
      'd17_interval_extremum',
      'd17_min_slope_tangent',
    ];

    test('레벨 ID와 여섯 삼차함수 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(DerivativePractice.typesFor(levelId).map((e) => e.id), orderedEquals(typeIds));
      expect(DerivativePractice.typesFor(levelId).map((e) => e.id), isNot(contains('d17_quartic_shape')));
    });

    test('Word B 7개와 T 2개만 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(9));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
        expect(problem.question, isNot(contains('x⁴')));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('f′(−1)=f′(2)=0'));
      expect(all, contains('|f(x)|=3'));
      expect(all, contains('f(1)=f′(1)=0'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 360; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2801 + type.hashCode),
          );
          for (final problem in problems) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 여섯 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2801 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(problem.practiceTypeId!, (value) => value + 1, ifAbsent: () => 1);
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 3개 대화·6개 문제·3개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(9));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(pages.where(TheoryMcPage.looksLike), hasLength(6));
      final figures = chats
          .expand((e) => TheoryChatPage.tryParse(e)!.turns)
          .where((e) => e.kind == TheoryChatTurnKind.figure);
      expect(figures, hasLength(3));
      for (final marker in const [
        'der19_condition_family',
        'der19_extrema_verify',
        'der19_absolute_tangent',
      ]) {
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'), isNotNull);
      }
    });

    test('19단원 학생 화면 문자열에 내부 ID·캐럿·사차함수 유형이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        ...DerivativeFixedP1.forLevel(levelId).expand((p) => [p.question, p.explanation]),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^', '사차함수', 'x⁴']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 20단원', () {
    const levelId = 'H-DER-19';
    const typeIds = [
      'd18_claim_range',
      'd18_guarantee',
      'd18_sign_combo',
      'd18_tangent_intercept',
    ];

    test('레벨 ID와 네 변화율 비교 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 8개를 유일 정답 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(8));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('f(x)=x²−2x+C'));
      expect(all, contains('f는 이차함수이고 f(2)=2이다.'));
      expect(all, contains('f′(b)=0'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 360; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 2903 + type.hashCode),
          );
          for (final problem in problems) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 네 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(2903 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 3개 대화·6개 문제·3개 그림이다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(9));
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      expect(chats, hasLength(3));
      expect(pages.where(TheoryMcPage.looksLike), hasLength(6));
      final figures = chats
          .expand((e) => TheoryChatPage.tryParse(e)!.turns)
          .where((e) => e.kind == TheoryChatTurnKind.figure);
      expect(figures, hasLength(3));
      for (final marker in const [
        'der20_three_comparisons',
        'der20_counterexample_pair',
        'der20_tangent_intercept',
      ]) {
        expect(
          CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${marker}__'),
          isNotNull,
        );
      }
    });

    test('20단원 학생 화면 문자열에 내부 ID·캐럿·존댓말이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        ...DerivativeFixedP1.forLevel(
          levelId,
        ).expand((p) => [p.question, p.explanation]),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^', '습니다', '입니다']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });

  group('미분 P2 신판 21단원', () {
    const levelId = 'H-DER-06';
    const typeIds = [
      'd19_fix_formula',
      'd19_table_value',
      'd19_domain_cancel',
      'd19_const_cond',
      'd19_reciprocal_special',
      'd19_point_derivative',
    ];

    test('레벨 ID와 여섯 몫의 미분 유형이 신판 흐름에 연결된다', () {
      expect(DerivativePractice.handlesLevel(levelId), isTrue);
      expect(
        DerivativePractice.typesFor(levelId).map((e) => e.id),
        orderedEquals(typeIds),
      );
    });

    test('Word B 7개와 T 3개를 유일 정답 5지선다 고정 풀로 옮겼다', () {
      final fixed = DerivativeFixedP1.forLevel(levelId);
      expect(fixed, hasLength(10));
      for (final problem in fixed) {
        expect(_options(problem.question), hasLength(5));
        expect(_options(problem.question).toSet(), hasLength(5));
        expect(typeIds, contains(problem.practiceTypeId));
      }
      final all = fixed.map((e) => e.question).join('\n');
      expect(all, contains('−3/(x−2)²'));
      expect(all, contains('F′(1)은 정의되지 않고'));
      expect(all, contains('lim_{x→2}'));
    });

    for (final type in typeIds) {
      test('$type 고유 stem 30개 이상, 묻는 방식 3개 이상', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 360; seed++) {
          final problems = DerivativeGeneratorsP1.generate(
            typeId: type,
            count: 15,
            random: Random(seed * 3109 + type.hashCode),
          );
          for (final problem in problems) {
            stems.add(DerivativeGeneratorsP1.stemKey(problem.question));
            modes.add(DerivativeGeneratorsP1.askModeOf(problem.question));
            expect(_options(problem.question), hasLength(5));
            expect(_options(problem.question).toSet(), hasLength(5));
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항은 여섯 유형을 고르게 섞고 중복되지 않는다', () {
        final round = DerivativeBank.round(
          levelId: levelId,
          count: count,
          typeId: '',
          random: Random(3109 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((e) => DerivativeGeneratorsP1.stemKey(e.question)).toSet(),
          hasLength(count),
        );
        final counts = <String, int>{};
        for (final problem in round) {
          counts.update(
            problem.practiceTypeId!,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        expect(counts.keys, containsAll(typeIds));
        final values = counts.values.toList()..sort();
        expect(values.last - values.first, lessThanOrEqualTo(1));
      });
    }

    test('개념 페이지는 4개 대화와 7개 개념문제다', () {
      final pages = DerivativeTheoryP1.pagesFor(levelId);
      expect(pages, hasLength(11));
      expect(pages.where(TheoryChatPage.looksLike), hasLength(4));
      expect(pages.where(TheoryMcPage.looksLike), hasLength(7));
    });

    test('21단원 학생 화면 문자열에 내부 ID·캐럿·존댓말이 없다', () {
      final all = [
        ...DerivativeTheoryP1.pagesFor(levelId),
        ...DerivativeFixedP1.forLevel(
          levelId,
        ).expand((p) => [p.question, p.explanation]),
        for (var seed = 0; seed < 40; seed++)
          ...DerivativeBank.round(
            levelId: levelId,
            count: 20,
            typeId: '',
            random: Random(seed),
          ).expand((p) => [p.question, p.explanation]),
      ].join('\n');
      for (final forbidden in const ['H-DER-', '^', '습니다', '입니다']) {
        expect(all, isNot(contains(forbidden)), reason: forbidden);
      }
    });
  });
}

List<String> _options(String question) {
  final pattern = RegExp(r'^\d+\.\s*(.+)$');
  return [
    for (final line in question.split('\n'))
      if (pattern.firstMatch(line) case final match?) match.group(1)!,
  ];
}
