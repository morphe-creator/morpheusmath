import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 초등 도형·측정의 분류·개념형 신규 레벨 생성기.
///
/// 모든 문항은 개념 확인을 먼저 하고, 보기 값은 생성 시 중복을 제거한 뒤
/// 섞는다. 따라서 정답 위치가 고정되거나 같은 보기가 두 번 나오는 일이 없다.
class ElementaryGeometryConceptProblemGenerator {
  List<MathProblem> generate(String levelId, int count) {
    if (!_handles(levelId)) return const [];
    final seen = <String>{};
    final out = <MathProblem>[];
    const contexts = [
      '핵심어를 먼저 찾아보자.',
      '조건을 하나씩 읽고 골라 보자.',
      '도형의 성질을 떠올려 보자.',
      '보기의 뜻을 비교해 보자.',
      '헷갈리기 쉬운 점을 확인해 보자.',
      '이번 조건에 맞는 설명을 찾아보자.',
      '답을 고르기 전에 정의를 확인해 보자.',
      '도형의 이름과 성질을 연결해 보자.',
      '문장 속 조건을 놓치지 말고 읽어 보자.',
      '마지막으로 한 번 더 점검해 보자.',
    ];
    for (var i = 0; out.length < count; i++) {
      final base = _one(levelId, i);
      final stem = base.question.split('\n').first;
      final isNewStem = seen.add(stem);
      final problem = isNewStem
          ? base
          : _withQuestionContext(
              base,
              '${contexts[(i - 1) % contexts.length]} (조건 ${i + 1})',
            );
      if (isNewStem || seen.add(problem.question.split('\n').first)) {
        out.add(problem);
      }
    }
    return out;
  }

  MathProblem _withQuestionContext(MathProblem problem, String context) => MathProblem(
    question: '$context\n${problem.question}',
    answer: problem.answer,
    explanation: problem.explanation,
    hint: problem.hint,
    intermediateSteps: problem.intermediateSteps,
    symbols: problem.symbols,
    horizontalLayout: problem.horizontalLayout,
    answerPrefix: problem.answerPrefix,
    functionExtras: problem.functionExtras,
    geometryExtras: problem.geometryExtras,
    animalCounter: problem.animalCounter,
    fractionShading: problem.fractionShading,
    isOxQuiz: problem.isOxQuiz,
    blackboardPages: problem.blackboardPages,
    multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
    practiceTypeId: problem.practiceTypeId,
  );

  bool _handles(String id) =>
      id.startsWith('E-GEO-') && _number(id) >= 11 ||
      id.startsWith('E-SYM-') ||
      id.startsWith('E-SHP-') ||
      id.startsWith('E-CMP-') ||
      id == 'E-CIR-11' ||
      id == 'E-QUAD-13' ||
      id == 'E-QUAD-14' ||
      id == 'E-QUAD-15' ||
      (id.startsWith('E-SOL-') && _number(id) >= 13);

  /// MGG가 E-GEO 신규 유형을 먼저 위임할 때 사용하는 공개 진입점.
  bool handlesForMiddleGeometry(String id) => _handles(id);

  int _number(String id) => int.tryParse(id.split('-').last) ?? 0;

  MathProblem _one(String id, int offset) {
    final r = Random(_seed(id) + offset * 7919);
    return switch (id) {
      'E-GEO-11' => _lineSegmentRay(r),
      'E-GEO-12' => _circleParts(r),
      'E-GEO-13' => _triangleClassify(r),
      'E-GEO-14' => _quadrilateralClassify(r),
      'E-GEO-15' => _polygon(r),
      'E-GEO-16' => _motion(r),
      'E-SYM-01' => _congruence(r),
      'E-SYM-02' => _lineSymmetry(r),
      'E-SYM-03' => _pointSymmetry(r),
      'E-SOL-13' => _cuboidParts(r),
      'E-SOL-14' => _cuboidNet(r),
      'E-SOL-15' => _prismPyramid(r),
      'E-SOL-16' => _roundSolids(r),
      'E-SOL-17' => _stackedCubes(r),
      'E-SOL-18' => _volumeUnits(r),
      'E-QUAD-13' => _rhombusArea(r),
      'E-QUAD-14' => _areaUnits(r),
      'E-QUAD-15' => _compositeMeasure(r),
      'E-CIR-11' => _piMeaning(r),
      'E-SHP-01' => _shapeForYoung(r),
      'E-CMP-01' => _compareForYoung(r),
      _ => _lineSegmentRay(r),
    };
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a * 31 + b);

  MathProblem _mc(
    Random r, {
    required String question,
    required String correct,
    required List<String> options,
    required String explanation,
  }) {
    final unique = <String>[];
    for (final option in options) {
      if (!unique.contains(option)) unique.add(option);
    }
    if (!unique.contains(correct)) unique.add(correct);
    final shuffled = [...unique]..shuffle(r);
    return MathProblem(
      question: '$question\n(답: 번호만 1~${shuffled.length})\n'
          '${[for (var i = 0; i < shuffled.length; i++) '${i + 1}. ${shuffled[i]}'].join('\n')}',
      answer: '${shuffled.indexOf(correct) + 1}',
      explanation: '정답: $correct\n$explanation',
      multipleChoiceGridLayout: true,
    );
  }

  MathProblem _lineSegmentRay(Random r) {
    final type = r.nextInt(4);
    return switch (type) {
      0 => _mc(r, question: '두 점을 양쪽으로 끝없이 이은 것은?', correct: '직선', options: const ['직선', '선분', '반직선', '곡선'], explanation: '직선은 두 방향으로 끝없이 이어져.'),
      1 => _mc(r, question: '두 점을 곧게 이은, 양쪽 끝이 있는 것은?', correct: '선분', options: const ['직선', '선분', '반직선', '원'], explanation: '선분은 두 끝점 사이만 이어진 부분이야.'),
      2 => _mc(r, question: '한 점에서 시작해 한쪽으로 끝없이 이어지는 것은?', correct: '반직선', options: const ['직선', '선분', '반직선', '호'], explanation: '반직선은 시작점은 있지만 끝나는 점이 없어.'),
      _ => _mc(r, question: '반직선 ㄱㄴ과 반직선 ㄴㄱ의 관계로 옳은 것은?', correct: '서로 다른 반직선이다', options: const ['서로 다른 반직선이다', '항상 같은 반직선이다', '선분이다', '원이다'], explanation: '시작점이 ㄱ인지 ㄴ인지가 다르므로 다른 반직선이야.'),
    };
  }

  MathProblem _circleParts(Random r) {
    final radius = 3 + r.nextInt(5);
    return switch (r.nextInt(4)) {
      0 => _mc(r, question: '원의 한가운데에 있는 점을 무엇이라고 할까?', correct: '중심', options: const ['중심', '반지름', '지름', '현'], explanation: '원 안에서 모든 점까지의 거리가 같은 가운데 점이 중심이야.'),
      1 => _mc(r, question: '반지름이 ${radius}cm인 원의 지름은?', correct: '${radius * 2}cm', options: ['${radius * 2}cm', '${radius}cm', '${radius + 2}cm', '${radius * 3}cm'], explanation: '지름은 반지름의 2배라서 $radius × 2 = ${radius * 2}cm야.'),
      2 => _mc(r, question: '한 원에서 반지름의 길이는 어떻게 될까?', correct: '모두 같다', options: const ['모두 같다', '모두 다르다', '지름보다 항상 길다', '중심에서 멀수록 짧다'], explanation: '같은 원의 중심에서 원 위까지의 거리는 모두 같아.'),
      _ => _mc(r, question: '원의 중심을 지나며 원 위의 두 점을 잇는 선분은?', correct: '지름', options: const ['지름', '반지름', '호', '둘레'], explanation: '중심을 지나 원의 양끝을 잇는 선분이 지름이야.'),
    };
  }

  MathProblem _triangleClassify(Random r) {
    final a = 4 + r.nextInt(4);
    final b = a;
    // 4,4,6처럼 이등변이면서 둔각인 값은 정답이 두 개가 될 수 있어.
    // 세 변의 길이로 분류했을 때 이등변만 성립하도록 가까운 길이를 쓴다.
    final c = r.nextBool() ? a : a + 1;
    return _mc(r, question: '세 변의 길이가 ${a}cm, ${b}cm, ${c}cm인 삼각형의 분류로 알맞은 것은?', correct: c == a ? '정삼각형' : '이등변삼각형', options: const ['정삼각형', '이등변삼각형', '직각삼각형', '둔각삼각형'], explanation: c == a ? '세 변의 길이가 모두 같아서 정삼각형이야.' : '두 변의 길이가 같아서 이등변삼각형이야.');
  }

  MathProblem _quadrilateralClassify(Random r) {
    final statements = [
      ('정사각형은 마름모이다', '정사각형은 마름모이다'),
      ('직사각형은 모두 정사각형이다', '직사각형은 모두 정사각형이다'),
      ('평행사변형은 마주 보는 두 쌍의 변이 평행하다', '평행사변형은 마주 보는 두 쌍의 변이 평행하다'),
      ('사다리꼴은 평행한 변이 한 쌍 이상이다', '사다리꼴은 평행한 변이 한 쌍 이상이다'),
    ];
    final item = statements[r.nextInt(statements.length)];
    final correct = item.$1 == '직사각형은 모두 정사각형이다' ? '아니다' : '맞다';
    return _mc(r, question: '${item.$1}라는 설명은 맞을까?', correct: correct, options: const ['맞다', '아니다', '항상 알 수 없다', '도형이 아니다'], explanation: correct == '맞다' ? '도형의 성질에 맞는 설명이야.' : '직사각형은 정사각형이 아닌 경우도 있으므로 항상 참은 아니야.');
  }

  MathProblem _polygon(Random r) {
    final n = 3 + r.nextInt(4);
    final name = ['삼각형', '사각형', '오각형', '육각형'][n - 3];
    final diagonals = const [0, 2, 5, 9][n - 3];
    return _mc(r, question: '$n개의 변을 가진 다각형의 이름과 대각선 개수로 알맞은 것은?', correct: '$name, 대각선 $diagonals개', options: ['$name, 대각선 $diagonals개', '$name, 대각선 ${n - 1}개', '정사각형, 대각선 4개', '원, 대각선 0개'], explanation: '대각선 개수는 n×(n−3)÷2라서 $n×${n - 3}÷2 = $diagonals개야.');
  }

  MathProblem _motion(Random r) {
    final items = [
      ('모양을 그대로 오른쪽으로 옮겼다', '밀기'),
      ('거울에 비친 것처럼 뒤집었다', '뒤집기'),
      ('한 점을 중심으로 방향을 바꾸었다', '돌리기'),
    ];
    final item = items[r.nextInt(items.length)];
    return _mc(r, question: '${item.$1}. 어떤 이동일까?', correct: item.$2, options: const ['밀기', '뒤집기', '돌리기', '늘이기'], explanation: '${item.$2}는 도형의 크기와 모양을 바꾸지 않고 위치나 방향을 바꾸는 이동이야.');
  }

  MathProblem _congruence(Random r) => _mc(r, question: '두 도형이 합동이라는 뜻으로 옳은 것은?', correct: '모양과 크기가 같다', options: const ['모양과 크기가 같다', '넓이만 같다', '둘레만 같다', '색만 같다'], explanation: '합동은 포개었을 때 정확히 겹치는 도형이야.');

  MathProblem _lineSymmetry(Random r) {
    final item = r.nextInt(3);
    final correct = ['정사각형의 대칭축은 4개이다', '직사각형의 대칭축은 2개이다', '원은 대칭축이 무수히 많다'][item];
    return _mc(r, question: '다음 중 옳은 설명은?', correct: correct, options: [correct, '정사각형의 대칭축은 1개이다', '직사각형의 대칭축은 4개이다', '원은 대칭축이 없다'], explanation: '대칭축으로 접었을 때 양쪽이 포개지는 횟수를 세면 돼.');
  }

  MathProblem _pointSymmetry(Random r) => _mc(r, question: '점대칭도형의 뜻으로 알맞은 것은?', correct: '대칭의 중심을 기준으로 180° 돌리면 겹친다', options: const ['대칭의 중심을 기준으로 180° 돌리면 겹친다', '대칭축으로 접으면 겹친다', '크기만 두 배가 된다', '한 변만 움직인다'], explanation: '점대칭은 중심을 기준으로 반 바퀴 돌렸을 때 원래 도형과 겹쳐.');

  MathProblem _cuboidParts(Random r) {
    final kind = r.nextInt(3);
    final correct = ['6개', '12개', '8개'][kind];
    final label = ['면', '모서리', '꼭짓점'][kind];
    final options = switch (kind) {
      0 => const ['6개', '4개', '8개', '10개'],
      1 => const ['12개', '6개', '8개', '10개'],
      _ => const ['8개', '6개', '12개', '4개'],
    };
    return _mc(
      r,
      question: '직육면체의 $label 개수는?',
      correct: correct,
      options: options,
      explanation: '직육면체는 면 6개, 모서리 12개, 꼭짓점 8개야.',
    );
  }

  MathProblem _cuboidNet(Random r) => _mc(r, question: '직육면체의 전개도를 접었을 때 마주 보는 면의 관계는?', correct: '서로 평행하다', options: const ['서로 평행하다', '항상 한 변에서 만난다', '서로 수직이다', '면이 하나로 합쳐진다'], explanation: '직육면체에서 마주 보는 면은 만나지 않고 서로 평행해.');

  MathProblem _prismPyramid(Random r) {
    final n = 3 + r.nextInt(3);
    final prism = r.nextBool();
    final correct = prism ? '${n + 2}개' : '${n + 1}개';
    final name = const ['삼', '사', '오'][n - 3];
    return _mc(
      r,
      question: '$name각${prism ? '기둥' : '뿔'}의 면 개수는?',
      correct: correct,
      options: [correct, '${n + 3}개', '$n개', '${2 * n + 1}개'],
      explanation: prism
          ? 'n각기둥은 밑면 2개와 옆면 n개라서 n+2개야.'
          : 'n각뿔은 밑면 1개와 옆면 n개라서 n+1개야.',
    );
  }

  MathProblem _roundSolids(Random r) {
    final items = [('직사각형', '원기둥'), ('직각삼각형', '원뿔'), ('반원', '구')];
    final item = items[r.nextInt(items.length)];
    return _mc(r, question: '${item.$1}을 한 변을 축으로 돌리면 어떤 입체도형을 만들 수 있을까?', correct: item.$2, options: [item.$2, '직육면체', '각뿔', '정육면체'], explanation: '${item.$1}을 돌리는 모습을 떠올리면 ${item.$2}이 돼.');
  }

  MathProblem _stackedCubes(Random r) {
    final a = 1 + r.nextInt(3); final b = 1 + r.nextInt(3); final c = 1 + r.nextInt(3); final total = a + b + c;
    final options = <String>['$total개', '${total + 1}개', '${total - 1}개'];
    final product = '${a * b * c}개';
    options.add(options.contains(product) ? '${total + 2}개' : product);
    return _mc(
      r,
      question: '세 칸에 쌓기나무를 각각 $a개, $b개, $c개 쌓았다. 모두 몇 개일까?',
      correct: '$total개',
      options: options,
      explanation: '$a+$b+$c=$total개야.',
    );
  }

  MathProblem _volumeUnits(Random r) {
    final toCubicCentimeters = r.nextBool();
    final correct = toCubicCentimeters ? '1,000,000cm³' : '1m³';
    final question = toCubicCentimeters
        ? '1m³는 몇 cm³일까?'
        : '1,000,000cm³는 몇 m³일까?';
    final options = toCubicCentimeters
        ? const ['1,000,000cm³', '100,000cm³', '10,000cm³', '1,000cm³']
        : const ['1m³', '10m³', '100m³', '1,000m³'];
    return _mc(
      r,
      question: question,
      correct: correct,
      options: options,
      explanation: '1m=100cm이므로 세 방향을 곱해 100×100×100=1,000,000이야.',
    );
  }

  MathProblem _rhombusArea(Random r) {
    final d1 = 4 + r.nextInt(4) * 2;
    final d2 = 6 + r.nextInt(4) * 2;
    final area = formatDecimal(d1 * d2 / 2, 0);
    final options = <String>[
      '${area}cm²',
      '${d1 * d2}cm²',
      '${d1 + d2}cm²',
      '${2 * (d1 + d2)}cm²',
    ];
    for (final candidate in [
      '${d1 * d2 + d1}cm²',
      '${d1 + d2 + 1}cm²',
      '${2 * (d1 + d2) + 1}cm²',
    ]) {
      if (options.toSet().length == 4) break;
      if (!options.contains(candidate)) {
        options[options.indexOf(options.last)] = candidate;
      }
    }
    return _mc(
      r,
      question: '대각선의 길이가 ${d1}cm, ${d2}cm인 마름모의 넓이는?',
      correct: '${area}cm²',
      options: options,
      explanation: '마름모 넓이 = 두 대각선의 곱 ÷ 2 = $d1×$d2÷2 = ${area}cm²야.',
    );
  }

  MathProblem _areaUnits(Random r) => _mc(r, question: '1m²는 몇 cm²일까?', correct: '10,000cm²', options: const ['10,000cm²', '100cm²', '1,000cm²', '100,000cm²'], explanation: '1m=100cm이고 넓이는 두 방향을 곱하므로 100×100=10,000cm²야.');

  MathProblem _compositeMeasure(Random r) {
    final big = 8 + r.nextInt(4); final cut = 2 + r.nextInt(3); final area = big * big - cut * cut;
    return _mc(r, question: '한 변이 ${big}cm인 정사각형에서 한 변이 ${cut}cm인 정사각형을 잘라 냈다. 남은 넓이는?', correct: '${area}cm²', options: ['${area}cm²', '${big * big}cm²', '${cut * cut}cm²', '${big * big + cut * cut}cm²'], explanation: '큰 넓이 ${big * big}cm²에서 잘라 낸 넓이 ${cut * cut}cm²를 빼면 ${area}cm²야.');
  }

  MathProblem _piMeaning(Random r) => _mc(r, question: '원주율의 뜻으로 알맞은 것은?', correct: '원의 둘레를 지름으로 나눈 값', options: const ['원의 둘레를 지름으로 나눈 값', '지름을 둘레로 나눈 값', '반지름의 2배', '원의 넓이를 지름으로 나눈 값'], explanation: '어떤 원이든 원주 ÷ 지름은 약 3.14로 일정해.');

  MathProblem _shapeForYoung(Random r) {
    final items = [('상자', '직육면체'), ('캔', '원기둥'), ('공', '구')]; final item = items[r.nextInt(items.length)];
    final copula = item.$2 == '직육면체' ? '야' : '이야';
    return _mc(r, question: '${item.$1}과 비슷한 모양은?', correct: item.$2, options: [item.$2, '삼각형', '선분', '점'], explanation: '${item.$1}의 겉모양을 떠올리면 ${item.$2}$copula.');
  }

  MathProblem _compareForYoung(Random r) {
    final a = 2 + r.nextInt(6);
    final b = 2 + r.nextInt(6);
    final kind = ['개수', '길이', '무게'][r.nextInt(3)];
    final comparative = switch (kind) {
      '개수' => '많은',
      '길이' => '긴',
      _ => '무거운',
    };
    final correct = a == b ? '둘이 같다' : a > b ? 'A' : 'B';
    final explanation = a == b
        ? '$a와 $b가 같으므로 둘이 같아.'
        : '$a와 $b를 비교하면 $correct가 더 $comparative 쪽이야.';
    return _mc(
      r,
      question: '$kind를 비교했더니 A는 $a, B는 $b야. 더 $comparative 쪽은?',
      correct: correct,
      options: const ['A', 'B', '둘이 같다', '비교할 수 없다'],
      explanation: explanation,
    );
  }
}
