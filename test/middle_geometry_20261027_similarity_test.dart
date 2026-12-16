import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _options(MathProblem problem) => [
      for (final line in problem.question.split('\n'))
        if (RegExp(r'^\d+\. ').hasMatch(line))
          line.replaceFirst(RegExp(r'^\d+\. '), ''),
    ];

String _selected(MathProblem problem) {
  final options = _options(problem);
  final index = int.parse(problem.answer) - 1;
  expect(index, inInclusiveRange(0, options.length - 1), reason: problem.question);
  return options[index];
}

int _div(int numerator, int denominator) {
  expect(denominator == 0, isFalse);
  expect(numerator % denominator, 0, reason: '$numerator / $denominator');
  return numerator ~/ denominator;
}

int _intRoot(int n, int power) {
  var root = 0;
  while (pow(root, power) < n) {
    root++;
  }
  expect(pow(root, power), n, reason: '$n ^ 1/$power');
  return root;
}

int _one(String question, RegExp pattern) {
  final match = pattern.firstMatch(question);
  expect(match, isNotNull, reason: question);
  return int.parse(match!.group(1)!);
}

bool _spokenBatchim(String number) {
  final last = number.isEmpty ? '' : number[number.length - 1];
  return !'2459'.contains(last);
}

void _checkParticles(String text) {
  final pattern = RegExp(r'(\d+(?:\.\d+)?)(이야|야|은|는|이|가)(?![가-힣])');
  for (final match in pattern.allMatches(text)) {
    final number = match.group(1)!;
    final particle = match.group(2)!;
    final batchim = _spokenBatchim(number);
    final ok = switch (particle) {
      '이야' || '은' || '이' => batchim,
      '야' || '는' || '가' => !batchim,
      _ => false,
    };
    expect(ok, isTrue, reason: '${match.group(0)} / $text');
  }
}

String _stem(MathProblem problem) {
  final lines = <String>[];
  for (final line in problem.question.split('\n')) {
    if (RegExp(r'^\d+\. ').hasMatch(line)) break;
    lines.add(line);
  }
  return lines.join('\n').trim();
}

/// 발문만 보고 정답 문자열을 다시 만든다.
({String type, String answer}) _recompute(String levelId, String question) {
  switch (levelId) {
    case 'M-GEO-39':
      if (question.contains('대응각의 크기')) {
        return (type: 'c0', answer: '대응각의 크기는 서로 같다');
      }
      if (question.contains('∠B에 대응하는 각')) {
        return (type: 'c1', answer: '∠E');
      }
      if (question.contains('닮음 조건이 아닌')) {
        return (type: 'c2', answer: '두 쌍의 대응변의 길이의 비가 같고 끼인각이 아닌 한 각이 같다');
      }
      if (question.contains('직각이등변삼각형')) {
        return (type: 'c3', answer: '항상 닮음이다');
      }
      if (question.contains('이등변삼각형 두 개')) {
        return (type: 'c4', answer: '꼭지각이 다르면 닮음이 아니다');
      }
      if (question.contains('두 각이 각각 같은')) {
        return (type: 'c5', answer: 'AA 닮음이야. 합동이라고는 할 수 없다');
      }
      final sas = RegExp(r'AB = (\d+), AC = (\d+).*DE = (\d+), DF = (\d+)').firstMatch(question);
      if (sas != null) {
        final ab = int.parse(sas.group(1)!);
        final ac = int.parse(sas.group(2)!);
        final de = int.parse(sas.group(3)!);
        final df = int.parse(sas.group(4)!);
        return (type: 'sas', answer: ab * df == ac * de ? 'SAS 닮음' : '닮음 아님');
      }
      final sss = RegExp(r'세 변이 (\d+), (\d+), (\d+)인 삼각형과 세 변이 (\d+), (\d+), (\d+)').firstMatch(question);
      if (sss != null) {
        final a = int.parse(sss.group(1)!);
        final b = int.parse(sss.group(2)!);
        final c = int.parse(sss.group(3)!);
        final d = int.parse(sss.group(4)!);
        final e = int.parse(sss.group(5)!);
        final f = int.parse(sss.group(6)!);
        final similar = a * e == b * d && b * f == c * e && a * f == c * d;
        return (type: 'sss', answer: similar ? 'SSS 닮음' : '닮음 아님');
      }
      final angle = RegExp(r'∠A = (\d+)°, ∠E = (\d+)°일 때 ∠F').firstMatch(question);
      if (angle != null) {
        final a = int.parse(angle.group(1)!);
        final e = int.parse(angle.group(2)!);
        return (type: 'aa', answer: '${180 - a - e}°');
      }
      final overlap = RegExp(r'AD = (\d+), AE = (\d+), AC = (\d+)일 때 AB').firstMatch(question);
      if (overlap != null) {
        final ad = int.parse(overlap.group(1)!);
        final ae = int.parse(overlap.group(2)!);
        final ac = int.parse(overlap.group(3)!);
        return (type: 'overlap', answer: '${_div(ae * ac, ad)}');
      }
      final altitude = RegExp(r'BH = (\d+), CH = (\d+)일 때 AH').firstMatch(question);
      if (altitude != null) {
        final bh = int.parse(altitude.group(1)!);
        final ch = int.parse(altitude.group(2)!);
        final root = sqrt(bh * ch).round();
        expect(root * root, bh * ch, reason: question);
        return (type: 'altitude', answer: '$root');
      }
    case 'M-GEO-40':
      if (question.contains('둘레의 비에 대한')) {
        return (type: 'c0', answer: '둘레의 비도 2:3이다');
      }
      final forward = RegExp(r'닮음비가 (\d+) : (\d+)일 때, 작은 쪽').firstMatch(question);
      if (forward != null) {
        final a = int.parse(forward.group(1)!);
        final b = int.parse(forward.group(2)!);
        final small = _one(question, RegExp(r'(?:변이|높이가) (\d+)이면'));
        return (type: 'side', answer: '${_div(small * b, a)}');
      }
      final reverse = RegExp(r'닮음비가 (\d+) : (\d+)일 때, 큰 쪽 대응변이 (\d+)').firstMatch(question);
      if (reverse != null) {
        final a = int.parse(reverse.group(1)!);
        final b = int.parse(reverse.group(2)!);
        final large = int.parse(reverse.group(3)!);
        return (type: 'reverse', answer: '${_div(large * a, b)}');
      }
      final peri = RegExp(r'닮음비가 (\d+) : (\d+)이고 작은 삼각형의 둘레가 (\d+)').firstMatch(question);
      if (peri != null) {
        final a = int.parse(peri.group(1)!);
        final b = int.parse(peri.group(2)!);
        final small = int.parse(peri.group(3)!);
        return (type: 'peri', answer: '${_div(small * b, a)}');
      }
      final areaTalk = RegExp(r'닮음비가 1 : (\d+)일 때 넓이의 비').firstMatch(question);
      if (areaTalk != null) {
        final k = int.parse(areaTalk.group(1)!);
        return (type: 'areaTalk', answer: '1 : ${k * k}');
      }
      final ef = RegExp(r'AB = (\d+), DE = (\d+), BC = (\d+)일 때 EF').firstMatch(question);
      if (ef != null) {
        final ab = int.parse(ef.group(1)!);
        final de = int.parse(ef.group(2)!);
        final bc = int.parse(ef.group(3)!);
        return (type: 'ef', answer: '${_div(bc * de, ab)}');
      }
      final shadow = RegExp(
        r'키 ([0-9.]+)m인 사람의 그림자가 ([0-9.]+)m일 때, 같은 시각 그림자가 ([0-9.]+)m',
      ).firstMatch(question);
      if (shadow != null) {
        final height = double.parse(shadow.group(1)!);
        final person = double.parse(shadow.group(2)!);
        final tree = double.parse(shadow.group(3)!);
        final raw = height * tree / person;
        final rounded = raw.round();
        expect((raw - rounded).abs(), lessThan(0.000001), reason: question);
        return (type: 'shadow', answer: '${rounded}m');
      }
      final scale = RegExp(r'축척이 1:(\d+)인 지도에서 (\d+)cm').firstMatch(question);
      if (scale != null) {
        final ratio = int.parse(scale.group(1)!);
        final cm = int.parse(scale.group(2)!);
        return (type: 'scale', answer: '${_div(cm * ratio, 100000)}km');
      }
    case 'M-GEO-74':
      if (question.contains('두 구')) {
        return (type: 'sphere', answer: '4:9');
      }
      final fromArea = RegExp(r'넓이의 비가 (\d+):(\d+)일 때 닮음비').firstMatch(question);
      if (fromArea != null) {
        final p = int.parse(fromArea.group(1)!);
        final q = int.parse(fromArea.group(2)!);
        return (type: 'fromArea', answer: '${_intRoot(p, 2)}:${_intRoot(q, 2)}');
      }
      final side = RegExp(r'넓이의 비가 (\d+):(\d+)이고 작은 변의 길이가 (\d+)').firstMatch(question);
      if (side != null) {
        final p = int.parse(side.group(1)!);
        final q = int.parse(side.group(2)!);
        final small = int.parse(side.group(3)!);
        return (type: 'length', answer: '${_div(small * _intRoot(q, 2), _intRoot(p, 2))}');
      }
      final surface = RegExp(r'부피의 비가 (\d+):(\d+)').firstMatch(question);
      if (surface != null) {
        final a = _intRoot(int.parse(surface.group(1)!), 3);
        final b = _intRoot(int.parse(surface.group(2)!), 3);
        return (type: 'surface', answer: '${a * a}:${b * b}');
      }
      final cone = RegExp(r'높이 (\d+)인 원뿔.*물을 높이 (\d+)까지.*부피가 (\d+)π').firstMatch(question);
      if (cone != null) {
        final full = int.parse(cone.group(1)!);
        final water = int.parse(cone.group(2)!);
        final volume = int.parse(cone.group(3)!);
        return (type: 'cone', answer: '${_div(volume * water * water * water, full * full * full)}π');
      }
      final area = RegExp(r'닮음비가 (\d+):(\d+).*넓이가 (\d+)일 때').firstMatch(question);
      if (area != null) {
        final a = int.parse(area.group(1)!);
        final b = int.parse(area.group(2)!);
        final small = int.parse(area.group(3)!);
        return (type: 'large', answer: '${_div(small * b * b, a * a)}');
      }
      final volume = RegExp(r'닮음비가 1:(\d+).*부피가 (\d+)π').firstMatch(question);
      if (volume != null) {
        final k = int.parse(volume.group(1)!);
        final small = int.parse(volume.group(2)!);
        return (type: 'cylinder', answer: '${small * k * k * k}π');
      }
    case 'M-GEO-75':
      if (question.contains('옳지 않은')) {
        return (type: 'c0', answer: 'AD : DB = DE : BC');
      }
      if (question.contains('세 변의 중점을 이은 삼각형의 넓이')) {
        return (type: 'area', answer: '원래 넓이의 (1/4)이다');
      }
      if (question.contains('네 변의 중점을 이으면')) {
        return (type: 'varignon', answer: '항상 평행사변형이다');
      }
      final ec = RegExp(r'AD = (\d+), DB = (\d+), AE = (\d+)일 때 EC').firstMatch(question);
      if (ec != null) {
        return (
          type: 'ec',
          answer: '${_div(int.parse(ec.group(3)!) * int.parse(ec.group(2)!), int.parse(ec.group(1)!))}',
        );
      }
      final de = RegExp(r'AD = (\d+), AB = (\d+), BC = (\d+)일 때 DE').firstMatch(question);
      if (de != null) {
        return (
          type: 'de',
          answer: '${_div(int.parse(de.group(3)!) * int.parse(de.group(1)!), int.parse(de.group(2)!))}',
        );
      }
      final lines = RegExp(r'선분이 (\d+), (\d+)[와과] x, (\d+)일 때 x').firstMatch(question);
      if (lines != null) {
        return (
          type: 'three',
          answer: '${_div(int.parse(lines.group(1)!) * int.parse(lines.group(3)!), int.parse(lines.group(2)!))}',
        );
      }
      final trap = RegExp(r'AD = (\d+), BC = (\d+), AB를 (\d+):(\d+)').firstMatch(question);
      if (trap != null) {
        final ad = int.parse(trap.group(1)!);
        final bc = int.parse(trap.group(2)!);
        final m = int.parse(trap.group(3)!);
        final n = int.parse(trap.group(4)!);
        return (type: 'trap', answer: '${_div(n * ad + m * bc, m + n)}');
      }
      final mn = RegExp(r'BC = (\d+)일 때 MN').firstMatch(question);
      if (mn != null) {
        return (type: 'mn', answer: '${_div(int.parse(mn.group(1)!), 2)}');
      }
      final midTri = RegExp(r'세 변이 (\d+), (\d+), (\d+)인 삼각형에서').firstMatch(question);
      if (midTri != null) {
        final sum = int.parse(midTri.group(1)!) + int.parse(midTri.group(2)!) + int.parse(midTri.group(3)!);
        return (type: 'midTri', answer: '${_div(sum, 2)}');
      }
      final midQuad = RegExp(r'대각선이 (\d+), (\d+)인 사각형').firstMatch(question);
      if (midQuad != null) {
        return (type: 'midQuad', answer: '${int.parse(midQuad.group(1)!) + int.parse(midQuad.group(2)!)}');
      }
    case 'M-GEO-76':
      if (question.contains('G′')) {
        final ad = _one(question, RegExp(r'AD = (\d+)'));
        return (type: 'double', answer: '${_div(ad * 8, 9)}');
      }
      if (question.contains('어떻게 나눌까')) {
        return (type: 'c0', answer: '꼭짓점 쪽에서 2:1이다');
      }
      if (question.contains('만나는 점의 이름')) {
        return (type: 'c1', answer: '무게중심');
      }
      final whole = RegExp(r'넓이가 (\d+)이고').firstMatch(question);
      if (question.contains('사각형 GDCE')) {
        return (type: 'quad', answer: '${_div(int.parse(whole!.group(1)!), 3)}');
      }
      if (question.contains('△GBC')) {
        return (type: 'third', answer: '${_div(int.parse(whole!.group(1)!), 3)}');
      }
      if (question.contains('작은 삼각형')) {
        return (type: 'sixth', answer: '${_div(int.parse(whole!.group(1)!), 6)}');
      }
      final along = RegExp(r'BC = (\d+)일 때 EF').firstMatch(question);
      if (along != null) {
        return (type: 'parallel', answer: '${_div(int.parse(along.group(1)!) * 2, 3)}');
      }
      final ag = RegExp(r'AD = (\d+)일 때 AG의 길이').firstMatch(question);
      if (ag != null) {
        return (type: 'ag', answer: '${_div(int.parse(ag.group(1)!) * 2, 3)}');
      }
      final gd = RegExp(r'AG = (\d+)일 때 GD').firstMatch(question);
      if (gd != null) {
        return (type: 'gd', answer: '${_div(int.parse(gd.group(1)!), 2)}');
      }
  }
  fail('다시 계산할 수 없는 발문 $levelId: $question');
}

void main() {
  const ids = ['M-GEO-39', 'M-GEO-40', 'M-GEO-74', 'M-GEO-75', 'M-GEO-76'];

  test('39·40·74·75·76은 발문에서 다시 계산한 답과 같고 조사·보기가 맞다', () {
    final stats = <String, Object>{};
    for (final id in ids) {
      final stems = <String>{};
      final firstTypes = <String, int>{};
      var items = 0;
      for (var seed = 1; seed <= 30; seed++) {
        final problems = MiddleGeometryProblemGenerator(random: Random(seed)).generate(id, 80);
        expect(problems, hasLength(80), reason: id);
        for (var i = 0; i < problems.length; i++) {
          final problem = problems[i];
          items++;
          final options = _options(problem);
          expect(options, hasLength(5), reason: problem.question);
          expect(options.toSet(), hasLength(5), reason: problem.question);
          expect(problem.explanation, isNot(contains('입니다')));
          expect(problem.explanation, isNot(contains('합니다')));
          expect(problem.question, isNot(contains('꼭짓각')));
          expect(problem.explanation, isNot(contains('꼭짓각')));
          expect(problem.question, isNot(contains('탈레스')));
          final hyphen = RegExp(r'\d\s*-\s*\d');
          expect(hyphen.hasMatch(_stem(problem)), isFalse, reason: problem.question);
          expect(hyphen.hasMatch(problem.explanation), isFalse, reason: problem.explanation);
          _checkParticles('${problem.question}\n${problem.explanation}');
          final again = _recompute(id, _stem(problem));
          expect(_selected(problem), again.answer, reason: problem.question);
          if (again.type == 'large') {
            expect(problem.explanation, contains('이 값은 길이의 비를 넓이에 그대로 쓴 값이야'));
          }
          stems.add(_stem(problem));
          if (seed == 1 && i < 10) {
            firstTypes[again.type] = (firstTypes[again.type] ?? 0) + 1;
          }
        }
      }
      for (final entry in firstTypes.entries) {
        expect(entry.value, lessThanOrEqualTo(3), reason: '$id ${entry.key}=${entry.value}');
      }
      var duelMin = 999;
      for (var seed = 1; seed <= 5; seed++) {
        final problems = MiddleGeometryProblemGenerator(random: Random(seed)).generate(id, 80);
        final keys = <String>{};
        for (final problem in problems) {
          if (!DuelMathQuestionFactory.isUsable(problem)) continue;
          keys.add('${_stem(problem).replaceAll(RegExp(r'\s+'), '')}|${_selected(problem)}');
        }
        expect(keys.length, greaterThanOrEqualTo(10), reason: '$id seed $seed');
        if (keys.length < duelMin) duelMin = keys.length;
      }
      stats[id] = {
        'items': items,
        'distinctStems': stems.length,
        'duelMin': duelMin,
        'first10': firstTypes,
      };
    }

    for (final id in ids) {
      final pages = MiddleGeometryTheoryPages.pagesFor(id).join('\n');
      expect(pages, isNot(contains('꼭짓각')), reason: id);
      expect(pages, isNot(contains('입니다')), reason: id);
      expect(pages, isNot(contains('합니다')), reason: id);
      _checkParticles(pages);
    }
    final thirtyNine = MiddleGeometryTheoryPages.pagesFor('M-GEO-39').join('\n');
    expect(thirtyNine, contains('합동인 두 도형은 닮음비가 1:1인 닮은 도형이야'));
    final forty = MiddleGeometryTheoryPages.pagesFor('M-GEO-40').join('\n');
    expect(forty, contains('넓이는 2²:3²=4:9라서 2:3이 아니야'));
    expect(forty, contains('그림자가'));
    final seventyFour = MiddleGeometryTheoryPages.pagesFor('M-GEO-74').join('\n');
    expect(seventyFour, isNot(contains('1.5m')));
    expect(seventyFour, contains('길이의 비를 넓이에 그대로 쓴 값이야'));

    final twentyFive = MiddleGeometryProblemGenerator(random: Random(1)).generate('M-GEO-25', 40);
    // 25에는 빗변을 주는 외접원 넓이(빗변 → R → 넓이)만 둔다. 직각변을 주는 넓이는 34 몫이다.
    var hypotenuseAreas = 0;
    for (final problem in twentyFive) {
      expect(problem.question, isNot(contains('외접원 넓이')));
      final area = RegExp(r'빗변의 길이가 (\d+)인 직각삼각형의 외접원의 넓이').firstMatch(problem.question);
      if (problem.question.contains('외접원의 넓이')) {
        expect(area, isNotNull, reason: problem.question);
        expect(problem.question, isNot(contains('직각변')));
        final c = int.parse(area!.group(1)!);
        expect(_selected(problem), '${(c ~/ 2) * (c ~/ 2)}π');
        hypotenuseAreas++;
      }
    }
    expect(hypotenuseAreas, greaterThan(0));
    final thirtyFour = MiddleGeometryProblemGenerator(random: Random(1)).generate('M-GEO-34', 80);
    final areas = thirtyFour.where((problem) => problem.question.contains('외접원 넓이'));
    expect(areas, isNotEmpty);
    for (final problem in areas) {
      final legs = RegExp(r'직각변이 (\d+), (\d+)').firstMatch(problem.question)!;
      final a = int.parse(legs.group(1)!);
      final b = int.parse(legs.group(2)!);
      final hyp = sqrt(a * a + b * b).round();
      expect(hyp * hyp, a * a + b * b);
      expect(_selected(problem), '${(hyp ~/ 2) * (hyp ~/ 2)}π');
    }

    File(r'C:\Users\janghwi\AppData\Local\Temp\mgeo_similarity_stats.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(stats));
  });
}
