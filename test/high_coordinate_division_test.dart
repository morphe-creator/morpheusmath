import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final highGen = HighGeometryProblemGenerator(random: null);
  final mathGen = MathProblemGenerator(highGeometry: highGen);

  int parseInt(String s) => int.parse(s.trim());

  group('H-GEO-66·28~35 좌표 내분·외분·중점·무게중심', () {
    const coordLevels = [
      'H-GEO-28',
      'H-GEO-29',
      'H-GEO-30',
      'H-GEO-31',
      'H-GEO-32',
      'H-GEO-33',
      'H-GEO-34',
      'H-GEO-35',
    ];

    test('H-GEO-66 내분 기본1 — 터치·역산·다른 비', () {
      final problems = highGen.generate('H-GEO-66', 24);
      expect(problems.length, 24);
      expect(problems.any((p) => p.question.contains('터치')), isTrue);
      expect(problems.any((p) => p.question.contains('앞의 수')), isTrue);
      expect(problems.any((p) => p.question.contains('1:1')), isTrue);
      for (final p in problems) {
        expect(
          int.tryParse(p.answer.trim()),
          isNotNull,
          reason: 'ans="${p.answer}" q=${p.question}',
        );
        expect(p.geometryExtras, isNotNull, reason: p.question);
        if (p.question.contains('터치')) {
          expect(
            p.geometryExtras!.kind,
            GeometryDiagramKind.numberLineInternalDivision,
          );
          final s = p.geometryExtras!.markedSides;
          expect(s.length, greaterThanOrEqualTo(5));
          final a = int.parse(s[0]);
          final b = int.parse(s[1]);
          final m = int.parse(s[2]);
          final n = int.parse(s[3]);
          final ans = int.parse(p.answer);
          expect(ans, (n * a + m * b) ~/ (m + n));
        }
      }
    });

    test('모든 좌표 레벨 문제 생성·coordinateDivision 도형', () {
      for (final id in coordLevels) {
        final problems = mathGen.generate(id, 8);
        expect(problems, isNotEmpty, reason: id);
        // scaffold: 세션 앞 문항만 도형 유지
        final withDiag = problems
            .where((p) => p.geometryExtras != null)
            .toList();
        expect(withDiag, isNotEmpty, reason: id);
        for (final p in withDiag) {
          expect(
            p.geometryExtras!.kind,
            GeometryDiagramKind.coordinateDivision,
            reason: id,
          );
          expect(p.geometryExtras!.labels.length, greaterThanOrEqualTo(3));
        }
      }
    });

    test('H-GEO-28 내분 기본2 — 답이 정수', () {
      final problems = highGen.generate('H-GEO-28', 20);
      for (final p in problems) {
        expect(int.tryParse(p.answer), isNotNull);
      }
      final withDiag = problems.where((p) => p.geometryExtras != null).toList();
      expect(withDiag, isNotEmpty);
      for (final p in withDiag) {
        final s = p.geometryExtras!.markedSides;
        expect(s[6], isNot(''));
        expect(s[7], isNot(''));
      }
    });

    test('H-GEO-29 내분 응용 — k=7 검증', () {
      final pool = highGen.generate('H-GEO-29', 20);
      final found = pool.firstWhere(
        (p) => p.question.contains('A(2, k)') && p.question.contains('y좌표가 8'),
      );
      expect(found.answer, '7');
      // A(2,k), B(8,10), 1:2 내분, P_y=8 → (2k+10)/3=8 → k=7
      final k = parseInt(found.answer);
      final calcPy = (2 * k + 1 * 10) ~/ (1 + 2);
      expect(calcPy, 8);
      if (found.geometryExtras != null) {
        final s = found.geometryExtras!.markedSides;
        final m = parseInt(s[4]);
        final n = parseInt(s[5]);
        final py = parseInt(s[7]);
        expect((n * k + m * parseInt(s[3])) ~/ (m + n), py);
      }
    });

    test('H-GEO-33 중점 응용 — a+b=10', () {
      final pool = highGen.generate('H-GEO-33', 10);
      final found = pool.firstWhere(
        (p) => p.question.contains('M(4, 5)') && p.question.contains('a+b'),
      );
      expect(found.answer, '10');
    });

    test('H-GEO-31 외분 응용 — k=8 검증', () {
      final pool = highGen.generate('H-GEO-31', 20);
      final found = pool.firstWhere(
        (p) => p.question.contains('3:1') && p.question.contains('y좌표가 2'),
      );
      expect(found.answer, '8');
    });

    test('M-GEO-34 피타고라스1은 현행 레벨로 연결된다', () {
      final middle = MathProblemGenerator();
      final problems = middle.generate('M-GEO-34', 3);
      expect(problems, hasLength(3));
      expect(problems.every((p) => p.geometryExtras != null), isTrue);
      expect(problems.every((p) => p.question.contains('빗변')), isTrue);
    });

  });

  // 아래의 예전 37~48 테스트는 레벨 번호가 재배치되기 전의 출제 계약을
  // 검사하므로 실행하지 않는다. 현재 계약은 아래의 통합 검증에서 확인한다.
  group('이전 H-GEO-37~48 계약', () {

    test('H-GEO-37 수직 직선 방정식 — 4지선다·점 P 통과', () {
      final problems = highGen.generate('H-GEO-37', 20);
      expect(problems.length, 20);
      for (final p in problems) {
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.question, contains('점 P'));
        expect(p.question, contains('1.'));
        expect(p.question, contains('4.'));
        expect(p.question, contains('y='));
        // 객관식 — 주관식 m:b 형식 아님
        expect(p.functionExtras, isNull);
        // `1/2x`는 1/(2x)로 읽힘. 분수 기울기는 `1/2 x`.
        expect(
          p.question,
          isNot(contains(RegExp(r'\d/\d+x'))),
          reason: p.question,
        );
        final extras = p.geometryExtras;
        if (extras != null) {
          expect(extras.kind, GeometryDiagramKind.perpendicularLines);
          expect(extras.labels.first, 'equation');
        }
      }
    });

    test('H-GEO-38 점-직선 거리 — 4지선다·3유형', () {
      final problems = mathGen.generate('H-GEO-38', 30);
      expect(problems.length, 30);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.pointLineDistance);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.question, contains('1.'));
        expect(p.question, contains('4.'));
      }
      final pool = highGen.generate('H-GEO-38', 30);
      expect(
        pool.any(
          (p) => p.question.contains('ax+by') || p.question.contains('x + y'),
        ),
        isTrue,
      );
      expect(
        pool.any((p) => p.question.contains('y=') && p.question.contains('거리')),
        isTrue,
      );
      expect(
        pool.any(
          (p) => p.question.contains('일 때') && p.question.contains('c는'),
        ),
        isTrue,
      );
    });

    test('H-GEO-39 원의 표준형 — 중심·반지름 읽기', () {
      final problems = highGen.generate('H-GEO-39', 20);
      expect(problems.length, 20);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleEquation);
        expect(p.geometryExtras!.labels.first, 'standard');
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      final std = problems.firstWhere(
        (p) =>
            p.question.contains('의 중심 좌표는') &&
            p.question.contains('(x-2)²+(y+3)²=16'),
      );
      final idx = int.parse(std.answer) - 1;
      final optLines = std.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(optLines.length, greaterThanOrEqualTo(4));
      expect(optLines[idx], contains('(2, -3)'));
    });

    test('H-GEO-40 중심·반지름 → 방정식 · 원점·축 통과', () {
      final problems = highGen.generate('H-GEO-40', 30);
      expect(problems.length, 30);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleEquation);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        // 좌표 연동: markedSides = cx, cy, r
        expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(3));
      }
      final types = problems.map((p) => p.geometryExtras!.labels.first).toSet();
      expect(types.contains('reverse') || types.contains('origin'), isTrue);

      final rev = problems.firstWhere(
        (p) => p.question.contains('중심 (1, -2)') && p.question.contains('방정식'),
      );
      expect(rev.question, contains('(x-1)²+(y+2)²=25'));

      final origin = problems.firstWhere(
        (p) => p.question.contains('원점을 지나는') && p.question.contains('(3, 4)'),
      );
      expect(origin.geometryExtras!.labels.first, 'origin');
      expect(origin.question, contains('(x-3)²+(y-4)²=25'));

      final axisX = problems.firstWhere(
        (p) => p.question.contains('x축') && p.question.contains('(1, 0)'),
      );
      expect(axisX.geometryExtras!.labels.first, 'axis_x');
    });

    test('H-GEO-41 전개형 → 표준형 · 원점·축', () {
      final problems = highGen.generate('H-GEO-41', 30);
      expect(problems.length, 30);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleEquation);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(3));
      }
      final exp = problems.firstWhere(
        (p) => p.question.contains('x²+y²-4x+6y-3=0'),
      );
      final idx = int.parse(exp.answer) - 1;
      final optLines = exp.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(optLines[idx], contains('(2, -3)'));

      final originExp = problems.firstWhere(
        (p) =>
            p.question.contains('x²+y²-6x-8y=0') && p.question.contains('원점'),
      );
      expect(originExp.geometryExtras!.labels.first, 'origin');
    });

    test('H-GEO-42 k 조건·반지름·넓이', () {
      final problems = highGen.generate('H-GEO-42', 16);
      expect(problems.length, 16);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleEquation);
        expect(p.geometryExtras!.labels.first, 'condition');
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      final cond = problems.firstWhere((p) => p.question.contains('k < 13'));
      expect(cond.geometryExtras!.labels.first, 'condition');
    });

    test('H-GEO-43 원과 직선의 관계1 — d vs r · 4지선다', () {
      final problems = highGen.generate('H-GEO-43', 20);
      expect(problems.length, 20);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleLineRelation);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(6));
      }
      final types = problems.map((p) => p.geometryExtras!.labels.first).toSet();
      expect(types, containsAll(['two', 'one', 'none']));

      final tangent = problems.firstWhere(
        (p) =>
            p.question.contains('x²+y²=25') &&
            p.question.contains('3x+4y-25=0'),
      );
      final idx = int.parse(tangent.answer) - 1;
      final opts = tangent.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(opts[idx], contains('접'));
    });

    test('H-GEO-44 원-직선 교점 — 연립·좌표', () {
      final problems = highGen.generate('H-GEO-44', 15);
      expect(problems.length, 15);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleLineRelation);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      final p = problems.firstWhere(
        (q) => q.question.contains('x²+y²=25') && q.question.contains('y=0'),
      );
      expect(p.question, contains('(5, 0)'));
    });

    test('H-GEO-45 두 원 위치관계 — 1~9 표준 · 10~ 전개', () {
      final problems = highGen.generate('H-GEO-45', 15);
      expect(problems.length, 15);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.twoCircles);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      // 1~9: 표준형 (x- 또는 x²+y²= 형태, 전개 Dx 없음이 우세)
      final early = problems.take(9).toList();
      expect(
        early.every(
          (p) => p.question.contains('(x') || p.question.contains('x²+y²='),
        ),
        isTrue,
      );
      // 10번 이후 중 전개형(Dx 또는 Ey 상수항 형태) 포함
      final late = problems.skip(9).toList();
      expect(
        late.any(
          (p) =>
              RegExp(r'x\u00B2\+y\u00B2[+-]\d').hasMatch(p.question) ||
              p.question.contains('x²+y²-') ||
              p.question.contains('x²+y²+'),
        ),
        isTrue,
      );
    });

    test('H-GEO-46 두 원 교점', () {
      final problems = highGen.generate('H-GEO-46', 12);
      expect(problems.length, 12);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.twoCircles);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      final p = problems.firstWhere(
        (q) =>
            q.question.contains('(x-6)²+y²=25') ||
            q.question.contains('(x-6)²+y²=25'.replaceAll('²', '²')),
      );
      expect(p.question.contains('3') || p.explanation.contains('x=3'), isTrue);
    });

    test('H-GEO-47 두 원의 공통현 — 가감법', () {
      final problems = highGen.generate('H-GEO-47', 16);
      expect(problems.length, 16);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.twoCircles);
        expect(p.geometryExtras!.labels.first, 'chord');
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        // 공통현 직선 계수 포함
        expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(9));
      }
      final p = problems.firstWhere(
        (q) =>
            q.question.contains('x²+y²=25') &&
            q.question.contains('(x-6)²+y²=25') &&
            q.question.contains('직선의 방정식'),
      );
      expect(p.question, contains('x=3'));
      expect(p.explanation, contains('가감'));
    });

    test('H-GEO-48 원의 접선 기울기 m — y=mx±r√(1+m²)', () {
      final problems = highGen.generate('H-GEO-48', 20);
      expect(problems.length, 20);
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.circleLineRelation);
        expect(p.geometryExtras!.labels.first, 'one');
        // 전부 4지선다 객관식
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(6));
        final opts = p.question
            .split('\n')
            .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
            .toList();
        expect(opts.length, 4, reason: p.question);
      }
      final formula = problems.firstWhere(
        (q) =>
            q.question.contains('x²+y²=r²') &&
            q.question.contains('기울기가 m 인 직선의 방정식'),
      );
      final idx = int.parse(formula.answer) - 1;
      final opts = formula.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(opts[idx], contains('r√(1+m²)'));

      final cond = problems.firstWhere(
        (q) => q.question.contains('y=mx+c') && q.question.contains('접할 조건'),
      );
      final cIdx = int.parse(cond.answer) - 1;
      final cOpts = cond.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(cOpts[cIdx], contains('c²=r²(1+m²)'));

      final num = problems.firstWhere(
        (q) => q.question.contains('x²+y²=2') && q.question.contains('기울기가 1'),
      );
      expect(num.question, contains('y=x±2'));

      // 비원점 중심 문항이 충분히 포함되는지
      final nonOrigin = problems.where((p) {
        final q = p.question;
        return q.contains('(x-') ||
            q.contains('(x+') ||
            q.contains('(x−') ||
            q.contains('(y-') ||
            q.contains('(y+') ||
            q.contains('(y−') ||
            q.contains('(x−α)') ||
            q.contains('α') && q.contains('β');
      }).toList();
      expect(
        nonOrigin.length,
        greaterThanOrEqualTo(8),
        reason: '비원점 중심 객관식 비중 부족: ${nonOrigin.length}',
      );

      final nonOriginFormula = problems.firstWhere(
        (q) => q.question.contains('(x−α)') || q.question.contains('(x-α)'),
      );
      final nfIdx = int.parse(nonOriginFormula.answer) - 1;
      final nfOpts = nonOriginFormula.question
          .split('\n')
          .where((l) => RegExp(r'^\d+\.\s').hasMatch(l))
          .toList();
      expect(nfOpts[nfIdx], contains('y−β=m(x−α)'));
    });

    test('고등 좌표기하 H-GEO-28~48 생성·도형 적합성', () {
      const levels = [
        'H-GEO-28',
        'H-GEO-29',
        'H-GEO-30',
        'H-GEO-31',
        'H-GEO-32',
        'H-GEO-33',
        'H-GEO-34',
        'H-GEO-35',
        'H-GEO-36',
        'H-GEO-37',
        'H-GEO-38',
        'H-GEO-39',
        'H-GEO-40',
        'H-GEO-41',
        'H-GEO-42',
        'H-GEO-43',
        'H-GEO-44',
        'H-GEO-45',
        'H-GEO-46',
        'H-GEO-47',
        'H-GEO-48',
      ];
      for (final id in levels) {
        final problems = mathGen.generate(id, 5);
        expect(problems, isNotEmpty, reason: id);
        for (final p in problems) {
          expect(p.geometryExtras, isNotNull, reason: '$id: ${p.question}');
          expect(p.explanation, isNotEmpty);
        }
      }
    });

    test('H-GEO-36 수직 기울기 — 기울기 전용(주관식)', () {
      final problems = highGen.generate('H-GEO-36', 12);
      expect(problems.length, 12);

      for (final p in problems) {
        expect(p.question, contains('기울기'));
        expect(p.question.contains('1.'), isFalse);
        expect(
          p.question,
          isNot(contains(RegExp(r'\d/\d+x'))),
          reason: p.question,
        );
        final extras = p.geometryExtras;
        if (extras != null) {
          expect(extras.kind, GeometryDiagramKind.perpendicularLines);
          expect(extras.labels.first, 'slope');
        }
      }
      expect(
        problems.any((p) => p.question.contains(RegExp(r'\d/\d+ x'))),
        isTrue,
        reason: '분수 기울기 문항은 1/2 x처럼 x 앞에 칸이 있어야 한다',
      );
    });
  }, skip: '현행 H-GEO 번호·출제 유형으로 교체됨');

  test('현행 H-GEO-36~48 출제 유형과 개념정리 연결', () {
    const requiredTerms = <String, List<String>>{
      'H-GEO-36': ['수직', '수평', '기울기'],
      'H-GEO-37': ['점 P', '수직선', '수평선'],
      'H-GEO-38': ['중선', '빗변'],
      'H-GEO-39': ['거리', '수선의 발'],
      'H-GEO-40': ['표준형', '중심', '반지름'],
      'H-GEO-41': ['원점', '중심'],
      'H-GEO-42': ['완전제곱', '전개형'],
      'H-GEO-43': ['k', '넓이'],
      'H-GEO-44': ['접함', '교점'],
      'H-GEO-45': ['대입', '교점'],
      'H-GEO-46': ['외접', '내접'],
      'H-GEO-47': ['교점', '두 원'],
      'H-GEO-48': ['공통현', '빼면'],
    };

    for (final entry in requiredTerms.entries) {
      final id = entry.key;
      final problems = highGen.generate(id, 48);
      expect(problems, isNotEmpty, reason: id);
      expect(
        problems.every((p) => p.explanation.trim().isNotEmpty),
        isTrue,
        reason: '$id: 모든 유형에 풀이가 있어야 한다',
      );
      final theory = HighAnalyticGeometryTheory.pagesFor(id).join('\n');
      for (final term in entry.value) {
        expect(theory, contains(term), reason: '$id 개념정리 누락: $term');
      }
      expect(theory, contains('【5. 예제 · 다른 유형】'), reason: id);
      expect(theory, contains('【7. 다음】'), reason: id);
    }

    final p38Theory = HighAnalyticGeometryTheory.pagesFor('H-GEO-38').join('\n');
    expect(p38Theory, isNot(contains('점과 직선 사이 거리')));
    final p39Theory = HighAnalyticGeometryTheory.pagesFor('H-GEO-39').join('\n');
    expect(p39Theory, contains('점과 직선 사이 거리'));
  });
}
