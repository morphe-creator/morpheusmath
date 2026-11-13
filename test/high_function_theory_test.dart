import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  group('H-FN 개념 정리 dual', () {
    test('H-FN-01~46 모두 hasTheory·페이지', () {
      for (var n = 1; n <= 46; n++) {
        final id = 'H-FN-${n.toString().padLeft(2, '0')}';
        expect(HighFunctionTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighFunctionTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        final dual = pages.where((p) => !p.startsWith('__DIAGRAM:')).first;
        // 좌우 대화형으로 개정된 단원(H-FN-12)은 대화 페이지가 첫 쪽이다.
        expect(
          DualPaneText.tryParse(dual) != null || TheoryChatPage.looksLike(dual),
          isTrue,
          reason: id,
        );
      }
    });

    test('유리·무리·일반 핵심에 그래프 마커', () {
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-03',
        ).any((p) => p.startsWith('__DIAGRAM:hfn_rat')),
        isTrue,
      );
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-07',
        ).any((p) => p.contains('hfn_rat_quad')),
        isTrue,
      );
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-14',
        ).any((p) => p.startsWith('__DIAGRAM:hfn_rad')),
        isTrue,
      );
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-18',
        ).any((p) => p.contains('hfn_rad_std')),
        isTrue,
      );
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-26',
        ).any((p) => p.contains('hfn_const')),
        isTrue,
      );
      expect(
        HighFunctionTheoryPages.pagesFor(
          'H-FN-35',
        ).any((p) => p.contains('hfn_exp')),
        isTrue,
      );
    });
  });

  group('H-FN 문제 그래프', () {
    final gen = HighFunctionProblemGenerator(random: null);

    test('유리 그래프 레벨에 geometryExtras', () {
      for (final id in ['H-FN-03', 'H-FN-07', 'H-FN-09', 'H-FN-10']) {
        final ps = gen.generate(id, 4);
        expect(ps, isNotEmpty, reason: id);
        final withGraph = ps.where((p) => p.geometryExtras != null).toList();
        expect(withGraph, isNotEmpty, reason: '$id should have graph items');
        for (final p in withGraph) {
          expect(
            p.geometryExtras!.kind,
            GeometryDiagramKind.rationalLimitGraph,
            reason: id,
          );
          expect(DualPaneText.tryParse(p.explanation), isNotNull);
        }
      }
    });

    test('무리 그래프 레벨에 geometryExtras', () {
      for (final id in ['H-FN-14', 'H-FN-18', 'H-FN-20']) {
        final ps = gen.generate(id, 4);
        expect(ps, isNotEmpty, reason: id);
        expect(ps.any((p) => p.geometryExtras != null), isTrue, reason: id);
      }
    });

    test('일반·식 레벨 생성 비어 있지 않음', () {
      for (final id in ['H-FN-23', 'H-FN-01', 'H-FN-31', 'H-FN-37']) {
        final ps = gen.generate(id, 3);
        expect(ps.length, greaterThanOrEqualTo(2), reason: id);
      }
    });
  });

  test('H-FN-26~30 개념이해는 길이가 비슷한 4지선다', () {
    const banned = r'단사|전사|전단사|onto|대응 기계|입력|출력|단추|순단조|⊆|수평선';
    const expectedIndex = [3, 0, 2, 1, 0, 3, 1, 2, 3, 0];
    const expectedOx = <int, List<int>>{
      26: [0, 1, 1, 0, 0],
      27: [0, 1, 0, 1, 0],
      28: [0, 1, 0, 1, 0],
      29: [0, 1, 0, 1, 0],
      30: [0, 1, 0, 0, 1],
    };
    final got = <int>[];
    for (var n = 26; n <= 30; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final pages = HighFunctionTheoryPages.pagesFor(id);
      expect(RegExp(banned).hasMatch(pages.join('\n')), isFalse, reason: id);
      expect(
        RegExp(r'습니다|입니다|합니다|세요').hasMatch(pages.join('\n')),
        isFalse,
        reason: id,
      );
      final conceptPages = [
        for (final raw in pages.where((p) => p.startsWith(TheoryMcPage.marker)))
          if (TheoryMcPage.tryParse(raw)?.badge == '개념이해') raw,
      ];
      expect(conceptPages, hasLength(2), reason: id);
      for (final raw in conceptPages) {
        final mc = TheoryMcPage.tryParse(raw);
        expect(mc, isNotNull, reason: id);
        final page = mc!;
        got.add(page.correctIndex);
        expect(page.badge, '개념이해', reason: page.stem);
        expect(page.options.toSet().length, 4, reason: page.stem);
        final lens = [
          for (final o in page.options) o.replaceAll(' ', '').runes.length,
        ];
        final correct = lens[page.correctIndex];
        final maxLen = lens.reduce((a, b) => a > b ? a : b);
        final minLen = lens.reduce((a, b) => a < b ? a : b);
        final longer = lens.where((n) => n == maxLen).length;
        expect(
          correct == maxLen && longer == 1,
          isFalse,
          reason: '${page.stem} $lens',
        );
        expect(maxLen - minLen <= 2, isTrue, reason: '${page.stem} $lens');
      }
      final oxPages = [
        for (final raw in pages.where((p) => p.startsWith(TheoryMcPage.marker)))
          if (TheoryMcPage.tryParse(raw)?.badge == 'OX') raw,
      ];
      expect(oxPages, hasLength(5), reason: id);
      expect(
        [
          for (final raw in oxPages) TheoryMcPage.tryParse(raw)!.correctIndex,
        ],
        expectedOx[n],
        reason: id,
      );
      for (final raw in oxPages) {
        final page = TheoryMcPage.tryParse(raw)!;
        expect(page.options, ['맞다', '틀리다'], reason: page.stem);
      }
    }
    expect(got, expectedIndex);
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-26').join().contains('hfn_const'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-27',
      ).join().contains('hfn_identity'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-29',
      ).join().contains('hfn_identity'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-26',
      ).join().contains('hfn_link_const'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-27').join().contains('hfn_link_id'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-28',
      ).join().contains('hfn_link_comp'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-29',
      ).join().contains('hfn_link_inv'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-30',
      ).join().contains('hfn_link_review'),
      isTrue,
    );
  });

  test('상수함수 개념 쪽은 치역을 명확히 설명하고 연습에는 항등함수를 쓰지 않는다', () {
    // H-FN-26 연습은 Word 이식 뒤 새 은행(constant_function_practice_test가 상세 검증).
    final problems = HighFunctionProblemGenerator(
      random: Random(26),
    ).generate('H-FN-26', 40);

    final constantTheory = HighFunctionTheoryPages.pagesFor('H-FN-26').join('\n');
    expect(constantTheory, contains('x값이 어떤 수든 y값은 5를 선택해'));
    expect(constantTheory, contains('1과 2의 함숫값이 모두 5'));
    expect(constantTheory, isNot(contains('상수함수와 항등함수')));
    expect(constantTheory, isNot(contains('항등함수 f(x)=x')));

    expect(
      problems.every((p) => !'${p.question}\n${p.explanation}'.contains('항등함수')),
      isTrue,
    );
  });

  test('일대일함수에 그래프·함수모형 보기 문항이 있고 새 은행답게 5지선다·답 안내가 없다', () {

    for (final id in ['H-FN-24']) {
      final problems = [
        for (var seed = 1; seed <= 12; seed++)
          ...HighFunctionProblemGenerator(random: Random(seed)).generate(id, 80),
      ];
      final graphProblems = problems.where(
        (p) => p.question.contains('다음 중') && p.question.contains('그래프는?'),
      );
      // 함수모형 문항은 고정 문항이라 회차에 안 뽑힐 수 있어 고정 풀에서 본다.
      final modelProblems = OneToOneBank.fixedPoolForAudit().where(
        (p) => p.question.contains('함수모형'),
      );

      expect(
        graphProblems,
        isNotEmpty,
        reason: '$id\n${problems.map((p) => p.question.split('\\n').first).join(' | ')}',
      );
      expect(modelProblems, isNotEmpty, reason: id);
      for (final problem in [...graphProblems, ...modelProblems]) {
        expect(problem.multipleChoiceGridLayout, isTrue, reason: id);
        expect(problem.question.contains('(답:'), isFalse, reason: id);
        expect(
          problem.question
              .split('\n')
              .where((line) => RegExp(r'^\d+\.').hasMatch(line)),
          hasLength(5),
          reason: id,
        );
      }
    }
  });

  test('H-FN-23~30 연습은 교과서 말이고 이차 치역이 맞다', () {
    final gen = HighFunctionProblemGenerator(random: Random(7));
    final banned = RegExp('단사|전사|전단사|onto|대응 기계|입력|출력|⊆');
    for (var n = 23; n <= 30; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 30);
      expect(ps.length, greaterThanOrEqualTo(20), reason: id);
      final levelBan = n == 23 ? RegExp('단사|전사|전단사|onto|대응 기계|⊆') : banned;
      for (final p in ps) {
        final text = '${p.question}\n${p.explanation}';
        expect(levelBan.hasMatch(text), isFalse, reason: '$id\n$text');
        expect(text.contains('<<<LEFT>>>'), isTrue, reason: id);
        final parsed = DualPaneText.tryParse(p.explanation)!;
        expect(parsed.right.contains('<<<LEFT>>>'), isFalse, reason: id);
      }
    }
  });

  test('H-FN-01~22 개념은 대응 기계·입력·출력을 쓰지 않는다', () {
    final banned = RegExp('대응 기계|입력|출력');
    for (var n = 1; n <= 22; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final pages = HighFunctionTheoryPages.pagesFor(id).join('\n');
      expect(banned.hasMatch(pages), isFalse, reason: id);
    }
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-05').join().contains('y≠q'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-07').join().contains('사분면'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-19').join().contains('y≥q'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-19').join().contains('y≤q'),
      isTrue,
    );
  });

  test('유리식1 연산은 식의 종류를 세고 0이 되는 자리도 식으로 본다', () {
    final problems = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-01', 40);
    expect(problems.length, greaterThanOrEqualTo(30));
    expect(problems.any((p) => p.question.contains('중 유리식은')), isTrue);
    expect(problems.any((p) => p.question.contains('적힌 모양으로')), isTrue);
    expect(problems.any((p) => p.question.contains('값이 존재하지 않는 것은')), isTrue);
    for (final p in problems.where(
      (p) => p.question.contains('값이 존재하지 않는 것은'),
    )) {
      final opts = <String>[];
      for (final line in p.question.split('\n')) {
        final matched = RegExp(r'^\d+\. (.*)$').firstMatch(line);
        if (matched != null) opts.add(matched.group(1)!);
      }
      final undefined = opts
          .where((o) => RegExp(r'\d+/0').hasMatch(o))
          .toList();
      expect(undefined, hasLength(1), reason: p.question);
      expect(_pickedOption(p), undefined.single, reason: p.question);
      expect(opts.any((o) => o.contains('0/(')), isTrue, reason: p.question);
      expect(opts.any((o) => o.contains('/(0+')), isTrue, reason: p.question);
    }
    expect(problems.every((p) => !p.explanation.contains('해당하는')), isTrue);
    expect(problems.every((p) => !p.explanation.contains('분수식 = 다항식')), isTrue);
  });

  test('유리식·유리함수 개념은 회화체이고 그래프 칸이 있다', () {
    final banned = RegExp('대응 기계|입력|출력');
    const diagrams = {
      'H-FN-03': 'hfn_rat_base',
      'H-FN-04': 'hfn_rat_a',
      'H-FN-05': 'hfn_rat_std',
      'H-FN-06': 'hfn_rat_intercept',
      'H-FN-07': 'hfn_rat_quad',
      'H-FN-49': 'hfn_rat_convert',
      'H-FN-08': 'hfn_rat_overlap',
      'H-FN-09': 'hfn_rat_std',
      'H-FN-51': 'hfn_rat_std',
    };
    final ids = [
      for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 47, 48, 49, 50, 51])
        'H-FN-${n.toString().padLeft(2, '0')}',
    ];
    for (final id in ids) {
      expect(HighFunctionTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = HighFunctionTheoryPages.pagesFor(id);
      if (id == 'H-FN-01') {
        expect(pages.length, 5, reason: id);
        final mcPages = pages
            .map(TheoryMcPage.tryParse)
            .whereType<TheoryMcPage>()
            .toList();
        expect(mcPages.length, 3, reason: id);
        expect(mcPages.every((page) => page.splitView), isTrue, reason: id);
        expect(mcPages.map((page) => page.correctIndex), [1, 1, 2], reason: id);
        expect(pages.join('\n'), contains('다항식을 다항식으로 나눈'), reason: id);
        expect(pages.join('\n'), contains('0/1'), reason: id);
        expect(pages.join('\n'), contains('1/0'), reason: id);
        expect(pages.join('\n'), contains('값이 존재하지 않는'), reason: id);
        expect(pages.join('\n'), isNot(contains('정의역')), reason: id);
        expect(pages.join('\n'), isNot(contains('점근선')), reason: id);
        expect(pages.join('\n'), isNot(contains('포함됩니다')), reason: id);
      } else {
        expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      }
      expect(pages.first.startsWith('__DIAGRAM:'), isFalse, reason: id);
      expect(DualPaneText.tryParse(pages.first), isNotNull, reason: id);
      expect(banned.hasMatch(pages.join('\n')), isFalse, reason: id);
      final joined = pages.join('\n');
      if (id == 'H-FN-01') {
        expect(joined, contains('문제 1.'), reason: id);
        expect(joined, contains('문제 2.'), reason: id);
        expect(joined, contains('문제 3.'), reason: id);
      } else {
        expect(joined.contains('문제 시작'), isTrue, reason: id);
        expect(joined.contains('연산 문제로 넘어가.'), isTrue, reason: id);
      }
      expect(joined.contains('별은 줄어들지'), isFalse, reason: id);
      final marker = diagrams[id];
      if (marker != null) {
        expect(pages.any((p) => p.contains(marker)), isTrue, reason: id);
      }
      if (id == 'H-FN-01') continue;
      for (final raw in pages.where((p) => p.startsWith(TheoryMcPage.marker))) {
        final mc = TheoryMcPage.tryParse(raw);
        expect(mc, isNotNull, reason: id);
        if (mc!.badge != 'OX') continue;
        expect(mc.options, ['맞다', '틀리다'], reason: mc.stem);
      }
    }
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-47').join().contains('통분'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-48').join().contains('부분분수'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-49').join().contains('사분면'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-50').join().contains('판별식'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-08').join().contains('겹'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-51').join().contains('문장형'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-48').join().contains('적분'),
      isFalse,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-05').join().contains('y=1/(x+1)'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor('H-FN-06').join().contains('절편'),
      isTrue,
    );
    final rationalFindPages = HighFunctionTheoryPages.pagesFor('H-FN-03');
    final rationalFindText = rationalFindPages.join('\n');
    expect(rationalFindText, contains('두 식 모두 다항식의 비이므로 유리함수야.\n\n'));
    expect(rationalFindText, contains('유리함수의 예'));
    expect(rationalFindText, contains('유리함수가 아닌 예'));
    expect(rationalFindText, isNot(contains('여기까지가 오늘 칠판입니다')));
  });

  test('유리·무리 표준형·치역과 얇은 단원은 30문항을 채운다', () {
    final banned = RegExp('대응 기계|입력|출력');
    const thin = [
      'H-FN-01',
      'H-FN-14',
      'H-FN-16',
      'H-FN-19',
      'H-FN-27',
      'H-FN-29',
    ];
    for (final id in thin) {
      final ps = HighFunctionProblemGenerator(
        random: Random(11),
      ).generate(id, 40);
      expect(ps.length, greaterThanOrEqualTo(30), reason: id);
      for (final p in ps) {
        expect(
          banned.hasMatch('${p.question}\n${p.explanation}'),
          isFalse,
          reason: id,
        );
      }
    }

    final std = HighFunctionProblemGenerator(random: Random(11));
    final asymptote = std.generate('H-FN-49', 40);
    final standard = std.generate('H-FN-07', 30);
    final shiftQ = std.generate('H-FN-17', 30);
    final base = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-14', 40);
    final shiftP = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-16', 40);
    final start = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-19', 40);
    final expr = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-01', 40);

    expect(asymptote.any((p) => p.question.contains('표준형으로 고치면')), isTrue);
    expect(asymptote.any((p) => p.question.contains('수평점근선은')), isTrue);
    expect(standard.any((p) => p.question.contains('제1사분면')), isTrue);
    expect(asymptote.any((p) => p.question.contains('치역으로')), isTrue);
    expect(shiftQ.any((p) => p.question.contains('치역은')), isTrue);
    expect(shiftQ.any((p) => p.question.contains('y=-√')), isTrue);
    expect(base.any((p) => p.question.contains('y=√x=')), isTrue);
    expect(base.any((p) => p.question.contains('함숫값이')), isTrue);
    expect(shiftP.any((p) => p.question.contains('y=√(x+')), isTrue);
    expect(start.any((p) => p.question.contains('치역은')), isTrue);
    expect(start.any((p) => p.question.contains('벌어지나')), isTrue);
    expect(expr.any((p) => p.question.contains('적힌 모양으로')), isTrue);
    expect(expr.any((p) => p.question.contains('값이 존재하지 않는 것은')), isTrue);
    expect(expr.any((p) => p.question.contains('중 유리식은')), isTrue);
    final ident = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-27', 40);
    final inverse = HighFunctionProblemGenerator(
      random: Random(11),
    ).generate('H-FN-29', 40);
    String stemOf(MathProblem p) => p.question.split('\n').first;
    expect(ident.any((p) => stemOf(p).contains('항등함수')), isTrue);
    expect(ident.any((p) => stemOf(p).contains('f(x)=')), isTrue);
    // H-FN-29는 Word 이식(2026-11-10) 뒤 새 은행이라 inverse_function_practice_test가 상세 검증한다.
    expect(inverse.any((p) => stemOf(p).contains('f⁻¹')), isTrue);
    expect(inverse.any((p) => stemOf(p).contains('f(x)=')), isTrue);

    final convert = RegExp(
      r'^\((\d+)x([+−-]\d+)?\)/\(x[−-](\d+)\) 를 표준형으로 고치면\?',
    );
    final horizontal = RegExp(
      r'^\((\d+)x([+−-]\d+)?\)/\(x[−-](\d+)\) 의 수평점근선은\?',
    );
    expect(
      asymptote
          .where((p) => convert.hasMatch(p.question.split('\n').first))
          .length,
      greaterThan(0),
    );
    expect(
      asymptote
          .where((p) => horizontal.hasMatch(p.question.split('\n').first))
          .length,
      greaterThan(0),
    );
    for (final p in asymptote) {
      final stem = p.question.split('\n').first;
      final picked = _pickedOption(p);
      final asStandard = convert.firstMatch(stem);
      if (asStandard != null) {
        final m = int.parse(asStandard.group(1)!);
        final n = _signed(asStandard.group(2));
        final pv = int.parse(asStandard.group(3)!);
        final rem = n + m * pv;
        expect(picked.replaceAll('−', '-'), '$m+$rem/(x-$pv)', reason: stem);
      }
      final asLine = horizontal.firstMatch(stem);
      if (asLine != null) {
        final m = int.parse(asLine.group(1)!);
        final n = _signed(asLine.group(2));
        final pv = int.parse(asLine.group(3)!);
        expect(picked, 'y=$m', reason: stem);
        expect(p.explanation.contains('y≠$m'), isTrue, reason: stem);
        expect(n + m * pv, isNot(0));
      }
      if (stem.contains('치역')) {
        expect(p.explanation.contains('y≠'), isTrue, reason: stem);
        expect(p.explanation.contains('치역은 y>'), isFalse, reason: stem);
        expect(p.explanation.contains('치역은 y<'), isFalse, reason: stem);
      }
    }

    for (final p in [...shiftQ, ...start, ...standard]) {
      if (p.question.contains('벌어지나')) _expectNotUniqueLongest(p);
      if (!p.question.contains('치역')) continue;
      final stem = p.question.split('\n').first;
      if (stem.contains('√')) {
        if (stem.contains('y=-')) {
          expect(p.explanation.contains('y≤'), isTrue, reason: stem);
        } else {
          expect(p.explanation.contains('y≥'), isTrue, reason: stem);
        }
      } else {
        expect(p.explanation.contains('y≠'), isTrue, reason: stem);
      }
      expect(p.explanation.contains('치역은 y>'), isFalse, reason: stem);
      expect(p.explanation.contains('치역은 y<'), isFalse, reason: stem);
      _expectNotUniqueLongest(p);
    }

    for (final p in [...asymptote, ...expr, ...base, ...shiftP]) {
      final stem = p.question.split('\n').first;
      final fresh =
          stem.contains('표준형으로 고치면') ||
          stem.contains('의 수평점근선은') ||
          stem.contains('값이 존재하지 않는 것은') ||
          stem.contains('일 때 함숫값은') ||
          stem.contains('중 유리식은') ||
          stem.contains('y=√x=') ||
          stem.contains('함숫값이') ||
          stem.contains('y=√(x+');
      if (fresh) _expectNotUniqueLongest(p);
    }
    for (final p in ident) {
      final stem = p.question.split('\n').first;
      if (stem.contains('f(x)=x+') ||
          stem.contains('g(x)=') ||
          stem.contains('+f(')) {
        _expectNotUniqueLongest(p);
      }
    }
    for (final p in inverse) {
      final stem = p.question.split('\n').first;
      if ((stem.contains('x−') && stem.contains('역함수는? (실수')) ||
          stem.contains('f(x)=x−') ||
          (stem.contains('x+') && stem.contains('일 때 f⁻¹'))) {
        _expectNotUniqueLongest(p);
      }
    }
  });

  test('H-FN-31~46 개념은 대응 기계·입력·출력을 쓰지 않는다', () {
    final banned = RegExp('대응 기계|입력|출력');
    for (var n = 31; n <= 46; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final pages = HighFunctionTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      expect(
        pages.last.contains('문제 시작') || pages.last.contains('연습'),
        isTrue,
        reason: id,
      );
      expect(banned.hasMatch(pages.join('\n')), isFalse, reason: id);
      expect(DualPaneText.tryParse(pages.first), isNotNull, reason: id);
    }
    final joined39 = HighFunctionTheoryPages.pagesFor('H-FN-39').join();
    expect(joined39.contains('정수 부분'), isTrue);
    expect(joined39.contains('소수 부분'), isTrue);
    final joined41 = HighFunctionTheoryPages.pagesFor('H-FN-41').join();
    expect(
      joined41.contains('log_a (a^x)') || joined41.contains('a^{log'),
      isTrue,
    );
    expect(joined41.contains('__DIAGRAM:hfn_log__'), isTrue);
    final joined43 = HighFunctionTheoryPages.pagesFor('H-FN-43').join();
    expect(joined43.contains('검증'), isTrue);
    expect(joined43.contains('치환') || joined43.contains('log'), isTrue);
    final joined44 = HighFunctionTheoryPages.pagesFor('H-FN-44').join();
    expect(joined44.contains('크기 비교'), isTrue);
    expect(joined44.contains('t=') || joined44.contains('치환'), isTrue);
    expect(joined44.contains('양변') || joined44.contains('조건'), isTrue);
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-35',
      ).join().contains('__DIAGRAM:hfn_exp__'),
      isTrue,
    );
    expect(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-45',
      ).join().contains('__DIAGRAM:hfn_exp__'),
      isTrue,
    );
  });

  test('지수·로그 단원은 30문항을 채우고 그래프 단원에 그림이 있다', () {
    final banned = RegExp('대응 기계|입력|출력');
    for (var n = 31; n <= 46; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final ps = HighFunctionProblemGenerator(
        random: Random(11),
      ).generate(id, 40);
      expect(ps.length, greaterThanOrEqualTo(30), reason: id);
      for (final p in ps) {
        final text = '${p.question}\n${p.explanation}';
        expect(banned.hasMatch(text), isFalse, reason: id);
        final stem = p.question.split('\n').first;
        final oldPower = stem == '8^{2/3} 의 값은?' || stem == '27^{1/3} 의 값은?';
        final fresh =
            stem.contains('의 해는? (진수') ||
            stem.contains('한 거듭제곱으로') ||
            stem.contains('정수 부분은') ||
            stem.contains('시간 후 양은') ||
            stem.contains('x의 범위는') ||
            stem.contains('지나는 점은') ||
            stem.contains('함숫값은') ||
            (stem.startsWith('y=') && stem.contains('수평점근선은')) ||
            (stem.startsWith('y=log_') && stem.contains('수직점근선은')) ||
            (stem.contains('^{') && stem.contains('의 값은') && !oldPower) ||
            (stem.contains(')^') && stem.contains('의 값은'));
        if (fresh) _expectNotUniqueLongest(p);
      }
    }
    for (final id in ['H-FN-35', 'H-FN-41', 'H-FN-45']) {
      final ps = HighFunctionProblemGenerator(
        random: Random(11),
      ).generate(id, 12);
      expect(ps.every((p) => p.geometryExtras != null), isTrue, reason: id);
      for (final p in ps) {
        final mode = p.geometryExtras!.markedSides.first;
        expect(mode == 'exp' || mode == 'log', isTrue, reason: id);
      }
    }
  });
}

int _signed(String? raw) {
  if (raw == null) return 0;
  return int.parse(raw.replaceAll('−', '-'));
}

String _pickedOption(MathProblem p) {
  final n = int.parse(p.answer);
  final line = p.question.split('\n').firstWhere((l) => l.startsWith('$n. '));
  return line.substring('$n. '.length);
}

void _expectNotUniqueLongest(MathProblem p) {
  final opts = <String>[];
  for (final line in p.question.split('\n')) {
    final matched = RegExp(r'^\d+\. (.*)$').firstMatch(line);
    if (matched != null) opts.add(matched.group(1)!);
  }
  expect(opts.length, 5, reason: p.question);
  final lens = [for (final o in opts) o.replaceAll(' ', '').runes.length];
  final correct = lens[int.parse(p.answer) - 1];
  final maxLen = lens.reduce((a, b) => a > b ? a : b);
  final longer = lens.where((n) => n == maxLen).length;
  expect(
    correct == maxLen && longer == 1,
    isFalse,
    reason: '${p.question}\n$lens',
  );
}
