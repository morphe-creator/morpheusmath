import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  String stemOf(MathProblem p) => p.question.split('\n1.').first.trim();

  String option(MathProblem p, int n) {
    final line = p.question.split('\n').firstWhere((l) => l.startsWith('$n. '));
    return line.substring('$n. '.length);
  }

  String chosen(MathProblem p) => option(p, int.parse(p.answer));

  Set<int> parseSet(String lit) {
    final body = RegExp(r'\{([^{}]*)\}').firstMatch(lit)!.group(1)!;
    if (body.trim().isEmpty) return {};
    return body.split(',').map((s) => int.parse(s.trim())).toSet();
  }

  String key(String s) => s.replaceAll('\u2212', '-').replaceAll(' ', '');

  bool holds(String opt, Set<int> a, Set<int> b) {
    bool same(Set<int> x, Set<int> y) =>
        x.length == y.length && x.containsAll(y);
    switch (key(opt)) {
      case 'A⊂A∪B':
        return a.union(b).containsAll(a);
      case 'A∪B⊂A':
        return a.containsAll(a.union(b));
      case 'A∩B=A∪B':
      case 'A∪B=A∩B':
        return same(a.intersection(b), a.union(b));
      case 'A-B=B':
        return same(a.difference(b), b);
      case 'A-B⊂A':
        return a.containsAll(a.difference(b));
      case 'A-B⊂B':
        return b.containsAll(a.difference(b));
      case 'A⊂A-B':
        return a.difference(b).containsAll(a);
      case 'A-B=B-A':
        return same(a.difference(b), b.difference(a));
      case 'A∩B⊂A':
        return a.containsAll(a.intersection(b));
      case 'A⊂B':
        return b.containsAll(a);
      case 'B⊂A∩B':
        return a.intersection(b).containsAll(b);
      case 'A-B=A∪B':
        return same(a.difference(b), a.union(b));
      default:
        fail('알 수 없는 보기: $opt');
    }
  }

  Set<int> setA(String stem) =>
      parseSet(RegExp(r'A = (\{[^{}]*\})').firstMatch(stem)!.group(1)!);

  Set<int>? setNamed(String stem, String name) {
    final m = RegExp('$name = (\\{[^{}]*\\})').firstMatch(stem);
    if (m == null) return null;
    return parseSet(m.group(1)!);
  }

  test('나열 합·교·차·여의 정답 집합이 맞다', () {
    final gen = HighSetPropositionGenerator(random: Random(4));
    final items = [
      for (final id in ['H-SET-04', 'H-SET-05', 'H-SET-07'])
        ...gen.generate(id, 48),
    ];
    var unions = 0;
    var inters = 0;
    var diffAB = 0;
    var diffBA = 0;
    var comps = 0;
    for (final p in items) {
      final stem = stemOf(p);
      final a = RegExp(r'A = \{').hasMatch(stem) ? setA(stem) : null;
      final b = setNamed(stem, 'B');
      final u = setNamed(stem, 'U');
      if (stem.contains('A∪B는')) {
        unions++;
        expect(parseSet(chosen(p)), a!.union(b!), reason: stem);
      } else if (stem.contains('A∩B는')) {
        inters++;
        expect(parseSet(chosen(p)), a!.intersection(b!), reason: stem);
      } else if (RegExp(r'A[−-]B는').hasMatch(stem)) {
        diffAB++;
        expect(parseSet(chosen(p)), a!.difference(b!), reason: stem);
      } else if (RegExp(r'B[−-]A는').hasMatch(stem)) {
        diffBA++;
        expect(parseSet(chosen(p)), b!.difference(a!), reason: stem);
      } else if (stem.contains('Aᶜ는')) {
        comps++;
        expect(parseSet(chosen(p)), u!.difference(a!), reason: stem);
      }
    }
    expect(unions, greaterThan(0));
    expect(inters, greaterThan(0));
    expect(diffAB, greaterThan(0));
    expect(diffBA, greaterThan(0));
    expect(comps, greaterThan(0));
  });

  test('원소 판정과 칸 이름과 포함 보기는 참인 것이 하나다', () {
    final gen = HighSetPropositionGenerator(random: Random(8));
    final items = [
      for (final id in ['H-SET-04', 'H-SET-05', 'H-SET-07'])
        ...gen.generate(id, 48),
    ];
    var members = 0;
    var regions = 0;
    var laws = 0;
    for (final p in items) {
      final stem = stemOf(p);
      if (stem.contains('원소인 것은')) {
        members++;
        final a = setA(stem);
        final b = setNamed(stem, 'B');
        final u = setNamed(stem, 'U');
        final yes = int.parse(chosen(p));
        late bool Function(int n) inside;
        if (stem.contains('A∩B 의 원소')) {
          inside = (n) => a.intersection(b!).contains(n);
        } else if (stem.contains('A∪B 의 원소')) {
          inside = (n) => a.union(b!).contains(n);
        } else if (RegExp(r'A[−-]B 의 원소').hasMatch(stem)) {
          inside = (n) => a.difference(b!).contains(n);
        } else if (stem.contains('Aᶜ 의 원소')) {
          inside = (n) => u!.difference(a).contains(n);
        } else {
          fail(stem);
        }
        for (var i = 1; i <= 4; i++) {
          final n = int.parse(option(p, i));
          expect(inside(n), i == int.parse(p.answer), reason: stem);
        }
        expect(yes, isPositive);
      } else if (stem.contains('어디에 속하는가')) {
        regions++;
        final el = int.parse(
          RegExp(r'(\d+)[은는] 어디에').firstMatch(stem)!.group(1)!,
        );
        final a = setA(stem);
        final b = setNamed(stem, 'B')!;
        final label = chosen(p);
        if (a.contains(el) && b.contains(el)) {
          expect(label, '둘 다');
        } else if (a.contains(el)) {
          expect(label, 'A에만');
        } else if (b.contains(el)) {
          expect(label, 'B에만');
        } else {
          expect(label, '어느 쪽도 아님');
        }
      } else if (stem.contains('옳은 것은')) {
        laws++;
        final a = setA(stem);
        final b = setNamed(stem, 'B')!;
        final flags = [for (var i = 1; i <= 4; i++) holds(option(p, i), a, b)];
        expect(flags.where((t) => t).length, 1, reason: stem);
        expect(flags[int.parse(p.answer) - 1], isTrue, reason: stem);
      }
    }
    expect(members, greaterThan(0));
    expect(regions, greaterThan(0));
    expect(laws, greaterThan(0));
  });

  test('식 간단히의 정답은 하나로 정해지고 벤 읽기에는 그림이 있다', () {
    final gen = HighSetPropositionGenerator(random: Random(2));
    final ps = gen.generate('H-SET-06', 48);
    var simplified = 0;
    var venns = 0;
    expect(ps.any((p) => p.question.contains('직관')), isFalse);
    for (final p in ps) {
      expect(p.explanation.contains('onlyA'), isFalse);
      expect(p.explanation.contains('onlyB'), isFalse);
      expect(p.explanation.contains('1번에'), isFalse);
      final stem = stemOf(p);
      final both = RegExp(
        r'^\(([A-Z])ᶜ ∪ ([A-Z])\)ᶜ와 같은 것은\?$',
      ).firstMatch(stem);
      final capDiff = RegExp(
        r'^([A-Z]) ∩ ([A-Z])ᶜ와 같은 것은\?$',
      ).firstMatch(stem);
      final swapped = RegExp(
        r'^\(([A-Z]) ∪ ([A-Z])ᶜ\)ᶜ와 같은 것은\?$',
      ).firstMatch(stem);
      if (both != null) {
        simplified++;
        expect(key(chosen(p)), '${both.group(1)}-${both.group(2)}');
      } else if (capDiff != null) {
        simplified++;
        expect(key(chosen(p)), '${capDiff.group(1)}-${capDiff.group(2)}');
      } else if (swapped != null) {
        simplified++;
        expect(key(chosen(p)), '${swapped.group(2)}-${swapped.group(1)}');
      }
      if (stem.startsWith('벤에서')) {
        venns++;
        expect(p.geometryExtras?.kind, GeometryDiagramKind.vennDiagram);
        final first = RegExp(r'벤에서 ([A-Z])').firstMatch(stem)!.group(1)!;
        const pair = {'A': 'B', 'C': 'D', 'P': 'Q', 'X': 'Y'};
        expect(p.geometryExtras!.labels[2], first, reason: stem);
        expect(p.geometryExtras!.labels[3], pair[first], reason: stem);
        expect(p.question.contains(pair[first]!), isTrue, reason: stem);
        final mode = p.geometryExtras!.labels.first;
        if (stem.contains('겹친 가운데')) {
          expect(mode, 'intersection');
        } else if (stem.contains('원 전체')) {
          expect(mode, 'disk_a');
        } else if (stem.contains('초승달')) {
          expect(mode, 'difference');
        } else if (stem.contains('또는')) {
          expect(mode, 'union');
        } else {
          fail(stem);
        }
        expect(geometryDiagramShowsOnRightTab(p, levelId: 'H-SET-06'), isTrue);
      }
    }
    expect(simplified, greaterThan(0));
    expect(venns, greaterThan(0));

    final seenLeft = <String>{};
    for (var seed = 0; seed < 16; seed++) {
      final more = HighSetPropositionGenerator(
        random: Random(seed),
      ).generate('H-SET-06', 48);
      for (final p in more) {
        final stem = stemOf(p);
        if (!stem.startsWith('벤에서')) continue;
        final first = RegExp(r'벤에서 ([A-Z])').firstMatch(stem)!.group(1)!;
        seenLeft.add(first);
      }
    }
    expect(seenLeft, containsAll(['A', 'C', 'P', 'X']));
  });

  test('집합5는 개수 차집합을 집합4와 겹쳐 내지 않는다', () {
    final ps = HighSetPropositionGenerator(
      random: Random(5),
    ).generate('H-SET-05', 48);
    for (final p in ps) {
      expect(p.question.contains('n(A−B)'), isFalse, reason: p.question);
      expect(p.question.contains('n(A-B)'), isFalse, reason: p.question);
    }
    expect(ps.any((p) => stemOf(p).contains('Aᶜ는')), isTrue);
  });

  test('집합8 고정 보기는 순서가 섞이고 정답 문구는 유지된다', () {
    final nameSlots = <String>{};
    final lawSlots = <String>{};
    for (var seed = 0; seed < 24; seed++) {
      final ps = HighSetPropositionGenerator(
        random: Random(seed),
      ).generate('H-SET-08', 48);
      final name = ps.firstWhere((p) => stemOf(p).startsWith('A∩B = ∅'));
      expect(chosen(name), '서로소');
      nameSlots.add(name.answer);
      final law = ps.firstWhere((p) => stemOf(p).contains('항상 성립하려면'));
      expect(key(chosen(law)), 'A∩B=∅');
      lawSlots.add(law.answer);
    }
    expect(nameSlots.length, greaterThan(1));
    expect(lawSlots.length, greaterThan(1));
  });

  test('집합 4·5·6·7·8은 24문항 중 고유 줄기가 20개 이상', () {
    for (final id in [
      'H-SET-04',
      'H-SET-05',
      'H-SET-06',
      'H-SET-07',
      'H-SET-08',
    ]) {
      final ps = HighSetPropositionGenerator(
        random: Random(11),
      ).generate(id, 24);
      expect(ps, hasLength(24), reason: id);
      final stems = ps.map(stemOf).toSet();
      expect(stems.length, greaterThanOrEqualTo(20), reason: id);
      for (final p in ps) {
        expect(p.question.contains('멱집합'), isFalse);
        expect(p.explanation.contains('onlyA'), isFalse);
        expect(p.explanation.contains('onlyB'), isFalse);
      }
    }
  });
}
