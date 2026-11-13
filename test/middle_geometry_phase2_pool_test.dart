import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator(random: null);

  group('2단계 풀 확장 — 유형·수치 다양성', () {
    for (final id in [
      'M-GEO-18',
      'M-GEO-19',
      'M-GEO-20',
      'M-GEO-21',
      'M-GEO-22',
      'M-GEO-23',
      'M-GEO-24',
      'M-GEO-25',
      'M-GEO-26',
      'M-GEO-27',
      'M-GEO-28',
      'M-GEO-29',
      'M-GEO-34',
      'M-GEO-35',
      'M-GEO-67',
      'M-GEO-36',
      'M-GEO-37',
      'M-GEO-38',
      'M-GEO-39',
      'M-GEO-40',
    ]) {
      test('$id: 20문항 생성·4지·도형·stem 다양', () {
        final ps = gen.generate(id, 20);
        expect(ps.length, 20, reason: id);
        final stems = <String>{};
        for (final p in ps) {
          expect(p.geometryExtras, isNotNull, reason: id);
          final lines = p.question.split('\n');
          // 본문 + 보기 4줄 이상
          expect(lines.length, greaterThanOrEqualTo(5), reason: p.question);
          final opts = lines
              .skip(1)
              .where((l) => RegExp(r'^\d+\.').hasMatch(l));
          expect(opts.length, 4, reason: '${p.question}\nopts=$opts');
          stems.add(lines.first.trim());
        }
        // 완전 동일 stem 20회 반복 금지 (유형·수치 변형)
        expect(
          stems.length,
          greaterThanOrEqualTo(4),
          reason: '$id unique=${stems.length}',
        );
      });
    }

    test('이등변 18: 이등변 도형 kind', () {
      final ps = gen.generate('M-GEO-18', 12);
      for (final p in ps) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.isoscelesTriangle);
      }
    });

    test('내심 27~29: incenter kind', () {
      for (final id in ['M-GEO-27', 'M-GEO-28', 'M-GEO-29']) {
        for (final p in gen.generate(id, 8)) {
          expect(p.geometryExtras!.kind, GeometryDiagramKind.incenter);
        }
      }
    });

    test('피타고라스 34: 정답 번호 범위', () {
      for (final p in gen.generate('M-GEO-34', 15)) {
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull);
        expect(ans, inInclusiveRange(1, 4));
      }
    });

    test('삼각형13은 피타고라스 없이 외심을 묻고, 직각변→R은 34에 둔다', () {
      final geo25 = MiddleGeometryTheoryPages.pagesFor('M-GEO-25').join('\n');
      expect(geo25, isNot(contains('피타고라스로')));
      expect(geo25, contains('R = 빗변/2'));
      expect(geo25, contains('피타고라스 뒤에서'));

      final geo34 = MiddleGeometryTheoryPages.pagesFor('M-GEO-34').join('\n');
      expect(geo34, contains('외접원'));
      expect(geo34, contains('직각변이 6, 8이면 외접원 반지름'));

      for (final p in gen.generate('M-GEO-25', 40)) {
        expect(p.question, isNot(contains('직각변이')), reason: p.question);
        expect(p.explanation, isNot(contains('피타고라스')), reason: p.question);
      }
      final pyth = gen.generate('M-GEO-34', 40);
      expect(pyth.any((p) => p.question.contains('외접원 반지름')), isTrue);
    });

    test('탈레스 이름 문항은 학습에 남고 대전에서는 빠진다', () {
      final geo25 = MiddleGeometryTheoryPages.pagesFor('M-GEO-25').join('\n');
      expect(geo25, contains('【탈레스의 정리】'));
      expect(geo25, contains('R = 빗변/2'));
      expect(geo25, contains('직각 꼭짓점 C에서 M까지도 R'));

      final geo26 = MiddleGeometryTheoryPages.pagesFor('M-GEO-26').join('\n');
      expect(geo26, contains('원주각은 90°'));
      expect(geo26, isNot(contains('탈레스')));

      final learned = gen.generate('M-GEO-25', 80);
      final thales = learned.where((p) => p.question.contains('탈레스'));
      expect(thales, isNotEmpty);
      for (final p in thales) {
        expect(p.question, isNot(contains('심화')));
        expect(p.question, contains('직각삼각형'));
        expect(DuelMathQuestionFactory.isUsable(p), isFalse);
      }
      final regular = learned.where((p) => !p.question.contains('탈레스'));
      expect(regular, isNotEmpty);
      for (final p in regular) {
        expect(DuelMathQuestionFactory.isUsable(p), isTrue, reason: p.question);
      }

      for (final id in ['M-GEO-26', 'M-GEO-49']) {
        final problems = gen.generate(id, 48);
        expect(
          problems.any((p) => p.geometryExtras?.centerAngle == 180),
          isTrue,
          reason: id,
        );
        for (final p in problems) {
          expect(
            p.question,
            isNot(contains('탈레스')),
            reason: '$id ${p.question}',
          );
          expect(
            p.explanation,
            isNot(contains('탈레스')),
            reason: '$id ${p.explanation}',
          );
          if (p.geometryExtras?.centerAngle == 180) {
            expect(
              DuelMathQuestionFactory.isUsable(p),
              isTrue,
              reason: p.question,
            );
            expect(p.explanation, contains('90°'));
          }
        }
      }

      final duel = DuelMathQuestionFactory.build('M-GEO-25', generateCount: 80);
      expect(duel, isNotEmpty);
      for (final q in duel) {
        expect(q.prompt, isNot(contains('탈레스')), reason: q.prompt);
      }
    });
  });

  group('2단계 이론 연결', () {
    test('확장 레벨 이론 존재·전후 연결 문구', () {
      for (final id in [
        'M-GEO-18',
        'M-GEO-20',
        'M-GEO-26',
        'M-GEO-34',
        'M-GEO-37',
        'M-GEO-39',
      ]) {
        expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        expect(
          pages.any((p) => p.contains('이미 배운') || p.contains('다음에')),
          isTrue,
          reason: id,
        );
      }
    });
  });
}
