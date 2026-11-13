import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

List<String> _opts(String q) => q
    .split('\n')
    .where((l) => RegExp(r'^\d+\. ').hasMatch(l.trim()))
    .map((l) => l.replaceFirst(RegExp(r'^\s*\d+\.\s*'), '').trim())
    .toList();

int _opCount(String q, String op) =>
    op.allMatches(q.split('\n').first).length;

void main() {
  final gen = MiddleIntegerGenerator(random: null);
  final math = MathProblemGenerator();

  group('유리수 05=2항 / 06=3~4항', () {
    test('덧·뺄·곱은 근호 없이 분수·소수이고 DualPane이다', () {
      for (final id in ['M-ADD-05', 'M-ADD-06', 'M-SUB-05', 'M-SUB-06', 'M-MUL-05', 'M-MUL-06']) {
        final ps = gen.generate(id, 16);
        expect(ps.length, 16, reason: id);
        for (final p in ps) {
          expect(p.question.contains('√'), isFalse, reason: '$id ${p.question}');
          expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: id);
          expect(
            p.question.contains('/') || p.question.contains('.'),
            isTrue,
            reason: '$id ${p.question}',
          );
        }
      }
    });

    test('05는 2항, 06은 3~4항', () {
      for (final p in gen.generate('M-ADD-05', 12)) {
        expect(_opCount(p.question, '+'), 1, reason: p.question);
      }
      for (final p in gen.generate('M-ADD-06', 12)) {
        expect(_opCount(p.question, '+'), inInclusiveRange(2, 5), reason: p.question);
      }
      for (final p in gen.generate('M-SUB-05', 12)) {
        final line = p.question.split('\n').first;
        final ops = RegExp(r'[+\-−]').allMatches(line.replaceFirst(RegExp(r'^-|−'), '')).length;
        expect(ops, lessThanOrEqualTo(2), reason: p.question);
      }
      for (final p in gen.generate('M-MUL-05', 12)) {
        expect(_opCount(p.question, '×'), 1, reason: p.question);
      }
      for (final p in gen.generate('M-MUL-06', 12)) {
        expect(_opCount(p.question, '×'), inInclusiveRange(2, 3), reason: p.question);
      }
    });

    test('유리수 나눗셈은 4지 객관식이고 DualPane 풀이다', () {
      for (final id in ['M-DIV-05', 'M-DIV-06']) {
        final ps = gen.generate(id, 12);
        expect(ps.length, 12, reason: id);
        for (final p in ps) {
          expect(p.question.contains('√'), isFalse, reason: p.question);
          expect(p.question.contains('(답: 번호 1~4)'), isTrue, reason: p.question);
          final opts = _opts(p.question);
          expect(opts, hasLength(4), reason: p.question);
          expect(opts.toSet(), hasLength(4), reason: p.question);
          expect(['1', '2', '3', '4'], contains(p.answer));
          expect(DualPaneText.tryParse(p.explanation), isNotNull);
          expect(p.explanation.contains('역수') || p.explanation.contains('나눗셈'), isTrue);
        }
      }
      for (final p in gen.generate('M-DIV-05', 10)) {
        expect(_opCount(p.question, '÷'), 1, reason: p.question);
      }
      for (final p in gen.generate('M-DIV-06', 10)) {
        expect(_opCount(p.question, '÷'), inInclusiveRange(2, 3), reason: p.question);
      }
    });
  });

  group('무리수 나눗셈 객관식·정답', () {
    test('DIV-08/09/10/11은 4지이고 DualPane이다', () {
      for (final id in ['M-DIV-08', 'M-DIV-09', 'M-DIV-10', 'M-DIV-11']) {
        final ps = gen.generate(id, 12);
        expect(ps.length, 12, reason: id);
        expect(ps.map((p) => p.question).toSet().length, greaterThan(1), reason: id);
        for (final p in ps) {
          expect(p.question.contains('(답: 번호 1~4)'), isTrue, reason: p.question);
          final opts = _opts(p.question);
          expect(opts, hasLength(4), reason: p.question);
          expect(opts.toSet(), hasLength(4), reason: '$id 중복 ${p.question}');
          expect(['1', '2', '3', '4'], contains(p.answer));
          expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: id);
        }
      }
    });

    test('같은 근호 나눗셈 보기 중 하나가 기약 분수다', () {
      final ps = gen.generate('M-DIV-08', 20);
      expect(ps.any((p) => _opts(p.question).any((o) => o.contains('/'))), isTrue);
    });

    test('MUL-10은 여러 문항을 만든다', () {
      final ps = gen.generate('M-MUL-10', 10);
      expect(ps.map((p) => p.question).toSet().length, greaterThanOrEqualTo(6));
    });
  });

  group('뺄·곱 01~04 DualPane 해설', () {
    test('괄호 2항·정수 2항 해설이 DualPane이다', () {
      for (final id in ['M-SUB-01', 'M-SUB-03', 'M-MUL-01', 'M-MUL-03']) {
        final ps = gen.generate(id, 10);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: '$id ${p.explanation}');
        }
      }
    });
  });

  group('기본도형4 각 기호 ABC', () {
    test('한 글자 O를 답으로 요구하지 않고 세 글자 각 기호를 고른다', () {
      final geo = MiddleGeometryProblemGenerator();
      final ps = geo.generate('M-GEO-04', 40);
      expect(ps.length, 40);
      for (final p in ps) {
        expect(p.answer, isNot(equals('O')));
        expect(p.answer, isNot(equals('o')));
        expect(p.answer, isNot(equals('0')));
      }
      // '꼭지각'은 이등변삼각형에서 쓰는 용어이므로 일반 각 이름
      // 문항에서는 쓰지 않는다. 예전 테스트가 삭제된 문구를 요구했다.
      expect(ps.any((p) => p.question.contains('꼭지각')), isFalse);
      expect(
        ps.any((p) => p.question.contains('∠ABC') || p.question.contains('∠PQR')),
        isTrue,
      );
    });

    test('교점 주관식은 P를 쓰고 O를 쓰지 않는다', () {
      final geo = MiddleGeometryProblemGenerator();
      final ps = geo.generate('M-GEO-07', 40);
      final named = ps.where((p) => p.question.contains('교점 이름'));
      expect(named, isNotEmpty);
      expect(named.every((p) => p.answer == 'P'), isTrue);
    });
  });

  group('진도 트리', () {
    test('중1 정수와 유리수 앞에 정수 표현·절댓값이 있다', () {
      final lane = CurriculumProgressTree.lanesFor(
        CurriculumProgressTab.middle1Term1,
      ).firstWhere((l) => l.title == '정수와 유리수');
      expect(lane.levelIds.first, 'M-INT-01');
      expect(lane.levelIds[1], 'M-ABS-01');
    });

    test('중3 제곱근과 실수는 M-IRR만 둔다', () {
      final lane = CurriculumProgressTree.lanesFor(
        CurriculumProgressTab.middle3Term1,
      ).firstWhere((l) => l.title.contains('제곱근'));
      expect(lane.levelIds.every((id) => id.startsWith('M-IRR-')), isTrue);
      expect(lane.levelIds.any((id) => id.startsWith('M-ADD-')), isFalse);
      expect(lane.levelIds, contains('M-IRR-14'));
    });
  });

  group('개념 다음 단원', () {
    test('덧셈6·뺄셈6 개념이 순환소수를 가리킨다', () {
      final add = MiddleAddSubTheoryPages.pagesFor('M-ADD-06').join();
      final sub = MiddleAddSubTheoryPages.pagesFor('M-SUB-06').join();
      expect(add.contains('순환소수'), isTrue);
      expect(sub.contains('순환소수'), isTrue);
    });
  });

  test('표준 생성기로도 유리수 나눗셈이 객관식이다', () {
    final ps = math.generate('M-DIV-05', 8);
    expect(ps, isNotEmpty);
    expect(ps.every((p) => p.question.contains('(답: 번호 1~4)')), isTrue);
  });
}
