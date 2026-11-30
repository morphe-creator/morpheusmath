import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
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

void _expectAnswer(MathProblem problem, String expected) {
  final options = _options(problem);
  expect(options, hasLength(4), reason: problem.question);
  expect(options.toSet(), hasLength(4), reason: problem.question);
  expect(options.where((option) => option == expected), hasLength(1), reason: problem.question);
  expect(_selected(problem), expected, reason: problem.question);
}

int _intRoot(int n, int power) {
  var root = 0;
  while (pow(root, power) < n) {
    root++;
  }
  expect(pow(root, power), n, reason: '$n ^ 1/$power');
  return root;
}

int _div(int numerator, int denominator) {
  expect(denominator == 0, isFalse);
  expect(numerator % denominator, 0, reason: '$numerator / $denominator');
  return numerator ~/ denominator;
}

String _gonName(int n, {bool regular = false}) {
  const ones = ['', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];
  final body = switch (n) {
    3 => '삼',
    4 => '사',
    5 => '오',
    6 => '육',
    7 => '칠',
    8 => '팔',
    9 => '구',
    10 => '십',
    20 => '이십',
    >= 11 && <= 19 => '십${ones[n - 10]}',
    _ => '$n',
  };
  return regular ? '정$body각형' : '$body각형';
}

int _chordFromRadius(int radius, int distance) {
  final rest = radius * radius - distance * distance;
  expect(rest, greaterThan(0));
  final half = sqrt(rest).round();
  expect(half * half, rest);
  return half * 2;
}

int _distanceFromChord(int radius, int chord) {
  final half = chord ~/ 2;
  expect(half * 2, chord);
  final rest = radius * radius - half * half;
  expect(rest, greaterThan(0));
  final distance = sqrt(rest).round();
  expect(distance * distance, rest);
  return distance;
}

void _checkNewLevel(String levelId, MathProblem problem) {
  final question = problem.question;
  switch (levelId) {
    case 'M-GEO-73':
      final interior = RegExp(r'변이 (\d+)개인 정다각형의 한 내각').firstMatch(question);
      if (interior != null) {
        final n = int.parse(interior.group(1)!);
        _expectAnswer(problem, '${_div(180 * (n - 2), n)}°');
        return;
      }
      final exterior = RegExp(r'한 외각이 (\d+)°인 정다각형').firstMatch(question);
      if (exterior != null) {
        final angle = int.parse(exterior.group(1)!);
        _expectAnswer(problem, _gonName(_div(360, angle), regular: true));
        return;
      }
      final sum = RegExp(r'내각의 합이 (\d+)°인 다각형').firstMatch(question);
      expect(sum, isNotNull, reason: question);
      final total = int.parse(sum!.group(1)!);
      _expectAnswer(problem, _gonName(_div(total, 180) + 2));
    case 'M-GEO-74':
      if (question.contains('두 구')) {
        _expectAnswer(problem, '4:9');
        return;
      }
      final fromArea = RegExp(r'넓이의 비가 (\d+):(\d+)일 때 닮음비').firstMatch(question);
      if (fromArea != null) {
        final p = int.parse(fromArea.group(1)!);
        final q = int.parse(fromArea.group(2)!);
        _expectAnswer(problem, '${_intRoot(p, 2)}:${_intRoot(q, 2)}');
        return;
      }
      final length = RegExp(r'넓이의 비가 (\d+):(\d+)이고 작은 변의 길이가 (\d+)').firstMatch(question);
      if (length != null) {
        final p = int.parse(length.group(1)!);
        final q = int.parse(length.group(2)!);
        final small = int.parse(length.group(3)!);
        _expectAnswer(problem, '${_div(small * _intRoot(q, 2), _intRoot(p, 2))}');
        return;
      }
      final surface = RegExp(r'부피의 비가 (\d+):(\d+)').firstMatch(question);
      if (surface != null) {
        final p = int.parse(surface.group(1)!);
        final q = int.parse(surface.group(2)!);
        final a = _intRoot(p, 3);
        final b = _intRoot(q, 3);
        _expectAnswer(problem, '${a * a}:${b * b}');
        return;
      }
      final cone = RegExp(r'높이 (\d+)인 원뿔.*물을 높이 (\d+)까지.*부피가 (\d+)π').firstMatch(question);
      if (cone != null) {
        final full = int.parse(cone.group(1)!);
        final water = int.parse(cone.group(2)!);
        final volume = int.parse(cone.group(3)!);
        _expectAnswer(problem, '${_div(volume * water * water * water, full * full * full)}π');
        return;
      }
      final area = RegExp(r'닮음비가 (\d+):(\d+).*넓이가 (\d+)일 때').firstMatch(question);
      if (area != null) {
        final a = int.parse(area.group(1)!);
        final b = int.parse(area.group(2)!);
        final small = int.parse(area.group(3)!);
        _expectAnswer(problem, '${_div(small * b * b, a * a)}');
        return;
      }
      final volume = RegExp(r'닮음비가 1:(\d+).*부피가 (\d+)π').firstMatch(question);
      expect(volume, isNotNull, reason: question);
      final k = int.parse(volume!.group(1)!);
      final small = int.parse(volume.group(2)!);
      _expectAnswer(problem, '${small * k * k * k}π');
    case 'M-GEO-75':
      if (question.contains('옳지 않은')) {
        _expectAnswer(problem, 'AD : DB = DE : BC');
        return;
      }
      if (question.contains('세 변의 중점을 이은 삼각형의 넓이')) {
        _expectAnswer(problem, '원래 넓이의 (1/4)이다');
        return;
      }
      if (question.contains('네 변의 중점을 이으면')) {
        _expectAnswer(problem, '항상 평행사변형이다');
        return;
      }
      final side = RegExp(r'AD = (\d+), DB = (\d+), AE = (\d+)일 때 EC').firstMatch(question);
      if (side != null) {
        final ad = int.parse(side.group(1)!);
        final db = int.parse(side.group(2)!);
        final ae = int.parse(side.group(3)!);
        _expectAnswer(problem, '${_div(ae * db, ad)}');
        return;
      }
      final parallel = RegExp(r'AD = (\d+), AB = (\d+), BC = (\d+)일 때 DE').firstMatch(question);
      if (parallel != null) {
        final ad = int.parse(parallel.group(1)!);
        final ab = int.parse(parallel.group(2)!);
        final bc = int.parse(parallel.group(3)!);
        _expectAnswer(problem, '${_div(bc * ad, ab)}');
        return;
      }
      final lines = RegExp(r'선분이 (\d+), (\d+)[와과] x, (\d+)일 때 x').firstMatch(question);
      if (lines != null) {
        final p = int.parse(lines.group(1)!);
        final q = int.parse(lines.group(2)!);
        final r = int.parse(lines.group(3)!);
        _expectAnswer(problem, '${_div(p * r, q)}');
        return;
      }
      final trap = RegExp(r'AD = (\d+), BC = (\d+), AB를 (\d+):(\d+)').firstMatch(question);
      if (trap != null) {
        final ad = int.parse(trap.group(1)!);
        final bc = int.parse(trap.group(2)!);
        final m = int.parse(trap.group(3)!);
        final n = int.parse(trap.group(4)!);
        _expectAnswer(problem, '${_div(n * ad + m * bc, m + n)}');
        return;
      }
      final mn = RegExp(r'BC = (\d+)일 때 MN').firstMatch(question);
      if (mn != null) {
        _expectAnswer(problem, '${_div(int.parse(mn.group(1)!), 2)}');
        return;
      }
      final midTri = RegExp(r'세 변이 (\d+), (\d+), (\d+)인 삼각형에서').firstMatch(question);
      if (midTri != null) {
        final a = int.parse(midTri.group(1)!);
        final b = int.parse(midTri.group(2)!);
        final c = int.parse(midTri.group(3)!);
        _expectAnswer(problem, '${_div(a + b + c, 2)}');
        return;
      }
      final midQuad = RegExp(r'대각선이 (\d+), (\d+)인 사각형').firstMatch(question);
      expect(midQuad, isNotNull, reason: question);
      _expectAnswer(problem, '${int.parse(midQuad!.group(1)!) + int.parse(midQuad.group(2)!)}');
    case 'M-GEO-76':
      if (question.contains('G′')) {
        final ad = int.parse(RegExp(r'AD = (\d+)').firstMatch(question)!.group(1)!);
        _expectAnswer(problem, '${_div(ad * 8, 9)}');
        return;
      }
      if (question.contains('어떻게 나눌까')) {
        _expectAnswer(problem, '꼭짓점 쪽에서 2:1이다');
        return;
      }
      if (question.contains('만나는 점의 이름')) {
        _expectAnswer(problem, '무게중심');
        return;
      }
      final whole = RegExp(r'넓이가 (\d+)이고').firstMatch(question);
      if (question.contains('사각형 GDCE')) {
        final area = int.parse(whole!.group(1)!);
        _expectAnswer(problem, '${_div(area, 3)}');
        return;
      }
      if (question.contains('△GBC')) {
        final area = int.parse(whole!.group(1)!);
        _expectAnswer(problem, '${_div(area, 3)}');
        return;
      }
      if (question.contains('작은 삼각형')) {
        final area = int.parse(whole!.group(1)!);
        _expectAnswer(problem, '${_div(area, 6)}');
        return;
      }
      final along = RegExp(r'BC = (\d+)일 때 EF').firstMatch(question);
      if (along != null) {
        _expectAnswer(problem, '${_div(int.parse(along.group(1)!) * 2, 3)}');
        return;
      }
      final fromMedian = RegExp(r'AD = (\d+)일 때 AG').firstMatch(question);
      if (fromMedian != null) {
        _expectAnswer(problem, '${_div(int.parse(fromMedian.group(1)!) * 2, 3)}');
        return;
      }
      final median = RegExp(r'AG = (\d+)일 때 GD').firstMatch(question);
      expect(median, isNotNull, reason: question);
      _expectAnswer(problem, '${_div(int.parse(median!.group(1)!), 2)}');
    case 'M-GEO-77':
      const fixed = {
        'sin 30° + cos 60°의 값은?': '1',
        'tan 45° × cos 45°의 값은?': '(√2)/2',
        'sin 60° + cos 30°의 값은?': '√3',
        'sin 60° × cos 30°의 값은?': '(3/4)',
        'cos 60° × tan 60°의 값은?': '(√3)/2',
      };
      for (final entry in fixed.entries) {
        if (question.contains(entry.key)) {
          _expectAnswer(problem, entry.value);
          return;
        }
      }
      final side = RegExp(r'빗변이 (\d+)이고 한 예각이 (\d+)°').firstMatch(question);
      expect(side, isNotNull, reason: question);
      final hyp = int.parse(side!.group(1)!);
      final angle = int.parse(side.group(2)!);
      final half = _div(hyp, 2);
      _expectAnswer(problem, angle == 30 ? '$half' : '$half√3');
    case 'M-GEO-78':
      final look = RegExp(r'나무에서 (\d+)m 떨어진 곳에서').firstMatch(question);
      if (look != null) {
        final distance = int.parse(look.group(1)!);
        if (question.contains('45°')) {
          _expectAnswer(problem, '${distance}m');
        } else {
          expect(question, contains('30°'));
          _expectAnswer(problem, '${_div(distance, 3)}√3m');
        }
        return;
      }
      final area = RegExp(r'두 변이 (\d+), (\d+)이고 끼인각이 (\d+)°').firstMatch(question);
      expect(area, isNotNull, reason: question);
      final a = int.parse(area!.group(1)!);
      final b = int.parse(area.group(2)!);
      final angle = int.parse(area.group(3)!);
      final coef = _div(a * b, 4);
      _expectAnswer(problem, angle == 30 ? '$coef' : '$coef√3');
    case 'M-GEO-79':
      final chord = RegExp(r'반지름이 (\d+)인 원에서 중심과 현 AB 사이의 거리가 (\d+)일 때 AB').firstMatch(question);
      if (chord != null) {
        final radius = int.parse(chord.group(1)!);
        final distance = int.parse(chord.group(2)!);
        _expectAnswer(problem, '${_chordFromRadius(radius, distance)}');
        return;
      }
      final distance = RegExp(r'반지름이 (\d+)이고 현의 길이가 (\d+)일 때').firstMatch(question);
      if (distance != null) {
        final radius = int.parse(distance.group(1)!);
        final length = int.parse(distance.group(2)!);
        _expectAnswer(problem, '${_distanceFromChord(radius, length)}');
        return;
      }
      final equal = RegExp(r'AB = (\d+)일 때 CD').firstMatch(question);
      expect(equal, isNotNull, reason: question);
      _expectAnswer(problem, equal!.group(1)!);
    case 'M-GEO-80':
      if (question.contains('직사각형이 되는 조건')) {
        _expectAnswer(problem, 'AC = BD');
        return;
      }
      if (question.contains('마름모가 되는 조건')) {
        _expectAnswer(problem, 'AC ⊥ BD');
        return;
      }
      final area = RegExp(r'△ABC의 넓이가 (\d+)일 때 △DBC').firstMatch(question);
      expect(area, isNotNull, reason: question);
      _expectAnswer(problem, area!.group(1)!);
  }
}

void main() {
  test('P0와 P1의 고친 문항은 문장에서 다시 계산한 값과 같다', () {
    var rha = 0;
    var opposite = 0;
    var inscribed = 0;
    var tangent = 0;
    var obc = 0;
    for (var seed = 0; seed < 30; seed++) {
      final right = MiddleGeometryProblemGenerator(random: Random(seed)).generate('M-GEO-61', 12);
      for (final problem in right) {
        if (!problem.question.contains('30°, 45°')) continue;
        rha++;
        _expectAnswer(problem, '합동이 아니다');
      }

      final cyclic = MiddleGeometryProblemGenerator(random: Random(seed + 100)).generate('M-GEO-50', 12);
      for (final problem in cyclic) {
        expect(problem.question, isNot(contains('∠C+∠D')));
        final match = RegExp(r'∠A=(\d+)°일 때 ∠C').firstMatch(problem.question);
        if (match == null) continue;
        opposite++;
        final angle = int.parse(match.group(1)!);
        _expectAnswer(problem, '${180 - angle}°');
      }

      final circle = MiddleGeometryProblemGenerator(random: Random(seed + 200)).generate('M-GEO-49', 12);
      for (final problem in circle) {
        final match = RegExp(r'중심각이 (\d+)°야').firstMatch(problem.question);
        if (match == null) continue;
        expect(problem.question, contains('원 위의 다른 점 P'));
        inscribed++;
        final central = int.parse(match.group(1)!);
        _expectAnswer(problem, '${_div(central, 2)}°');
      }

      final intro = MiddleGeometryProblemGenerator(random: Random(seed + 300)).generate('M-GEO-26', 12);
      for (final problem in intro) {
        expect(problem.question, isNot(contains('다른 원 위의 점')));
      }

      final tangents = MiddleGeometryProblemGenerator(random: Random(seed + 400)).generate('M-GEO-51', 12);
      for (final problem in tangents) {
        final match = RegExp(r'∠APB=(\d+)°일 때 ∠AOB').firstMatch(problem.question);
        if (match == null) continue;
        tangent++;
        final angle = int.parse(match.group(1)!);
        _expectAnswer(problem, '${180 - angle}°');
      }

      final radii = MiddleGeometryProblemGenerator(random: Random(seed + 500)).generate('M-GEO-24', 12);
      for (final problem in radii) {
        expect(problem.question, isNot(contains('빗변의 길이가')));
        final match = RegExp(r'∠A=(\d+)°일 때 ∠OBC').firstMatch(problem.question);
        if (match == null) continue;
        obc++;
        final angle = int.parse(match.group(1)!);
        _expectAnswer(problem, '${90 - angle}°');
      }
    }
    expect(rha, greaterThan(0));
    expect(opposite, greaterThan(0));
    expect(inscribed, greaterThan(0));
    expect(tangent, greaterThan(0));
    expect(obc, greaterThan(0));
  });

  test('M-GEO-73~80은 시드 30개에서 다시 계산한 답과 맞고 보기가 네 개다', () {
    const ids = [
      'M-GEO-73',
      'M-GEO-74',
      'M-GEO-75',
      'M-GEO-76',
      'M-GEO-77',
      'M-GEO-78',
      'M-GEO-79',
      'M-GEO-80',
    ];
    for (final id in ids) {
      var seen = 0;
      for (var seed = 0; seed < 30; seed++) {
        final problems = MiddleGeometryProblemGenerator(random: Random(seed)).generate(id, 6);
        expect(problems, isNotEmpty, reason: id);
        for (final problem in problems) {
          seen++;
          _checkNewLevel(id, problem);
        }
      }
      expect(seen, greaterThanOrEqualTo(30), reason: id);
    }
  });

  test('개념서는 레벨마다 다르고 예제·그림·반말·분량 기준을 지킨다', () {
    final formal = RegExp(r'(습니다|ㅂ니다|입니다|합니다|됩니다|세요)');
    final exampleMin = <String, int>{
      for (var n = 1; n <= 8; n++) 'M-GEO-${n.toString().padLeft(2, '0')}': 4,
      'M-GEO-37': 4,
      'M-GEO-38': 5,
      'M-GEO-39': 5,
      'M-GEO-40': 5,
      'M-GEO-41': 8,
      'M-GEO-42': 4,
      'M-GEO-43': 3,
      'M-GEO-44': 5,
      'M-GEO-45': 6,
      'M-GEO-46': 6,
      'M-GEO-47': 3,
      'M-GEO-48': 3,
      'M-GEO-49': 5,
      'M-GEO-50': 3,
      'M-GEO-51': 3,
      'M-GEO-52': 3,
      'M-GEO-53': 3,
      'M-GEO-54': 3,
      'M-GEO-55': 5,
      'M-GEO-56': 3,
      'M-GEO-57': 4,
      'M-GEO-73': 3,
      'M-GEO-74': 3,
      'M-GEO-75': 3,
      'M-GEO-76': 3,
      'M-GEO-77': 6,
      'M-GEO-78': 4,
      'M-GEO-79': 3,
      'M-GEO-80': 3,
      'M-GEO-81': 7,
    };
    const diagrams = [
      'M-GEO-62',
      'M-GEO-63',
      'M-GEO-65',
      'M-GEO-68',
      'M-GEO-69',
      'M-GEO-70',
      'M-GEO-71',
      'M-GEO-72',
      'M-GEO-73',
      'M-GEO-74',
      'M-GEO-75',
      'M-GEO-76',
      'M-GEO-77',
      'M-GEO-78',
      'M-GEO-79',
      'M-GEO-80',
    ];
    final seen = <String, String>{};
    final dump = <Map<String, Object?>>[];
    final short = <String>[];
    for (final level in middleGeometrySkillLevels) {
      if (!MiddleGeometryTheoryPages.hasTheory(level.id)) continue;
      final pages = MiddleGeometryTheoryPages.pagesFor(level.id);
      expect(pages, isNotEmpty, reason: level.id);
      final text = pages.join('\n');
      expect(formal.hasMatch(text), isFalse, reason: level.id);
      final previous = seen[text];
      expect(previous, isNull, reason: '${level.id}가 $previous와 같은 개념서다');
      seen[text] = level.id;
      final examples = RegExp(r'예제\s*\d+').allMatches(text).length;
      final minimum = exampleMin[level.id];
      if (minimum != null) {
        expect(examples, greaterThanOrEqualTo(minimum), reason: '${level.id} 예제 $examples');
        expect(text, contains(RegExp(r'【(?:\d+\. )?유형별 예제】')));
      }
      if (diagrams.contains(level.id) || (exampleMin.containsKey(level.id) && int.parse(level.id.substring(6)) >= 39)) {
        expect(text, contains('__DIAGRAM:'), reason: level.id);
      }
      final visible = text.replaceAll(RegExp(r'<<<(?:LEFT|RIGHT|EXAMPLE)>>>'), '').replaceAll(RegExp(r'__DIAGRAM:[^_\n]+__'), '');
      if (exampleMin.containsKey(level.id) && visible.length < 2000) {
        short.add('${level.id}:${visible.length}');
      }
      dump.add({
        'id': level.id,
        'title': level.titleKo,
        'pages': [
          for (final page in pages)
            if (page.trim().startsWith('__DIAGRAM:'))
              {'diagram': page.trim()}
            else
              () {
                final pane = DualPaneText.tryParse(page);
                return {
                  'left': pane?.left ?? page,
                  'right': pane?.right ?? '',
                };
              }(),
        ],
      });
    }
    expect(short, isEmpty, reason: short.join(', '));
    final twentySix = MiddleGeometryTheoryPages.pagesFor('M-GEO-26').join('\n');
    expect(twentySix, contains('원주각은 90°'));
    expect(twentySix, contains('외심'));
    expect(twentySix, contains('연장'));
    final chord = MiddleGeometryTheoryPages.pagesFor('M-GEO-47').join('\n');
    expect(chord, isNot(contains('활꼴')));
    expect(chord, isNot(contains('할선')));
    expect(chord, isNot(contains('mgeo_part_')));
    final prism = MiddleGeometryTheoryPages.pagesFor('M-GEO-52').join('\n');
    for (final phrase in ['삼각기둥', '사각기둥', '원기둥', '2(ab', '가로', '삼각뿔', '사각뿔']) {
      expect(prism, contains(phrase), reason: phrase);
    }
    expect(prism, isNot(contains('겉:')));
    File(r'C:\Users\janghwi\AppData\Local\Temp\mgeo_pages.json').writeAsStringSync(jsonEncode(dump));
  });

  test('73~80은 기존 표시 번호 뒤에 이어 붙고 배치와 진도가 맞다', () {
    // 82·83(심화, 잠금)은 2026-11-12 뒤에 붙였다. 기존 번호는 그대로다.
    expect(middleTriangleLevelIds, hasLength(36));
    expect(middleTriangleLevelIds.sublist(28), [
      'M-GEO-74',
      'M-GEO-75',
      'M-GEO-76',
      'M-GEO-77',
      'M-GEO-78',
      'M-GEO-81',
      'M-GEO-82',
      'M-GEO-83',
    ]);
    expect(middleTriangleLevelIds, contains('M-GEO-26'));
    expect(middleCircleLevelIds, isNot(contains('M-GEO-26')));
    expect(middleQuadrilateralLevelIds, ['M-GEO-41', 'M-GEO-42', 'M-GEO-43', 'M-GEO-44', 'M-GEO-45', 'M-GEO-46', 'M-GEO-65', 'M-GEO-73', 'M-GEO-80']);
    expect(middleCircleLevelIds.last, 'M-GEO-79');
    expect(middleSolidLevelIds, isNot(contains('M-GEO-73')));

    final titles = {for (final level in middleGeometrySkillLevels) level.id: level.titleKo};
    expect(titles['M-GEO-73'], startsWith('사각형8'));
    expect(titles['M-GEO-74'], startsWith('삼각형29'));
    expect(titles['M-GEO-75'], startsWith('삼각형30'));
    expect(titles['M-GEO-76'], startsWith('삼각형31'));
    expect(titles['M-GEO-77'], startsWith('삼각형32'));
    expect(titles['M-GEO-78'], startsWith('삼각형33'));
    expect(titles['M-GEO-79'], startsWith('원10'));
    expect(titles['M-GEO-80'], startsWith('사각형9'));
    expect(titles['M-GEO-81'], startsWith('삼각형34'));

    expect(curriculumPlacementFor('M-GEO-73')!.unit, '평면도형의 성질');
    expect(curriculumPlacementFor('M-GEO-74')!.unit, '도형의 닮음');
    expect(curriculumPlacementFor('M-GEO-75')!.unit, '도형의 닮음');
    expect(curriculumPlacementFor('M-GEO-76')!.unit, '삼각형의 성질');
    expect(curriculumPlacementFor('M-GEO-81')!.course, '중2 수학');
    expect(curriculumPlacementFor('M-GEO-81')!.unit, '삼각형의 성질');
    expect(curriculumPlacementFor('M-GEO-77')!.course, '중3 수학');
    expect(curriculumPlacementFor('M-GEO-78')!.unit, '삼각비');
    expect(curriculumPlacementFor('M-GEO-79')!.unit, '원의 성질');
    expect(curriculumPlacementFor('M-GEO-80')!.unit, '사각형의 성질');
    expect(curriculumPlacementFor('M-GEO-26')!.unit, '삼각형의 성질 · 피타고라스');

    List<String> lane(CurriculumProgressTab tab, String title) =>
        CurriculumProgressTree.lanesFor(tab).firstWhere((item) => item.title == title).levelIds;
    expect(lane(CurriculumProgressTab.middle1Term2, '평면도형의 성질'), contains('M-GEO-73'));
    final triangles = lane(CurriculumProgressTab.middle2Term2, '삼각형의 성질');
    expect(triangles, contains('M-GEO-76'));
    expect(triangles, isNot(contains('M-GEO-26')));
    expect(triangles.indexOf('M-GEO-81'), triangles.indexOf('M-GEO-29') + 1);
    expect(lane(CurriculumProgressTab.middle2Term2, '사각형의 성질'), contains('M-GEO-80'));
    expect(lane(CurriculumProgressTab.middle2Term2, '도형의 닮음'), ['M-GEO-39', 'M-GEO-40', 'M-GEO-74', 'M-GEO-75']);
    expect(lane(CurriculumProgressTab.middle3Term2, '삼각비'), ['M-GEO-37', 'M-GEO-38', 'M-GEO-77', 'M-GEO-78']);
    final circles = lane(CurriculumProgressTab.middle3Term2, '원의 성질');
    expect(circles.first, 'M-GEO-26');
    expect(circles, contains('M-GEO-79'));
  });
}
