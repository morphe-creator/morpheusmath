import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 삼각함수 문항 전용 해설 형식.
///
/// 삼각 문항은 공통적인 "조건 정리" 문장을 반복하지 않고,
/// 공식 → 대입 → 정리·검산의 세 단계로 바로 풀이를 보여 준다.
class HighTrigExplanation {
  HighTrigExplanation._();

  static const _ids = {
    'H-GEO-01', 'H-GEO-02', 'H-GEO-03', 'H-GEO-04', 'H-GEO-05',
    'H-GEO-06', 'H-GEO-07', 'H-GEO-08', 'H-GEO-09', 'H-GEO-10',
    'H-GEO-11', 'H-GEO-12', 'H-GEO-13', 'H-GEO-14', 'H-GEO-15',
    'H-GEO-16', 'H-GEO-17', 'H-GEO-18', 'H-GEO-19', 'H-GEO-20',
    'H-GEO-21', 'H-GEO-53', 'H-GEO-54', 'H-GEO-61', 'H-GEO-62',
    'H-GEO-63', 'H-GEO-64', 'H-GEO-65', 'H-GEO-67', 'H-GEO-68',
    'H-GEO-69', 'H-GEO-70',
  };

  static bool handles(String levelId) => _ids.contains(levelId);

  static List<MathProblem> applyToProblems(
    String levelId,
    List<MathProblem> problems,
  ) {
    if (!handles(levelId) || problems.isEmpty) return problems;
    return [for (final p in problems) _apply(p, levelId)];
  }

  static MathProblem _apply(MathProblem problem, String levelId) {
    final parsed = DualPaneText.tryParse(problem.explanation);
    final source = parsed == null
        ? problem.explanation
        : '${parsed.left}\n${parsed.right}';
    final kind = _kind(problem.question, source, levelId);
    final formula = _formula(problem.question, source, kind);
    final steps = _steps[kind] ?? _steps['other']!;
    final detail = _detail(source, formula, steps);
    final left = '【적용공식】\n$formula\n\n【풀이 순서】\n'
        '① ${steps[0]}\n② ${steps[1]}\n③ ${steps[2]}';
    return MathProblem(
      question: problem.question,
      answer: problem.answer,
      explanation: DualPaneText.encode(left, detail, polish: false),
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
  }

  /// 문제 유형. 유형마다 풀이 순서(①②③)를 따로 쓴다.
  static String _kind(String question, String source, String levelId) {
    final q = question;
    final all = '$question\n$source';
    switch (levelId) {
      case 'H-GEO-61':
      case 'H-GEO-64':
      case 'H-GEO-65':
        return 'generalAngle';
      case 'H-GEO-62':
      case 'H-GEO-63':
        return 'quadrant';
      case 'H-GEO-54':
        return 'equation';
      case 'H-GEO-70':
        return 'inequality';
      case 'H-GEO-53':
      case 'H-GEO-67':
      case 'H-GEO-68':
      case 'H-GEO-69':
        return 'identity';
    }
    if (q.contains('사인법칙') || all.contains('2R')) return 'sineLaw';
    if (q.contains('코사인법칙') || all.contains('2ab cos')) return 'cosineLaw';
    if (q.contains('삼각형') && q.contains('넓이')) return 'triArea';
    if (q.contains('공식은') && all.contains('sinC')) return 'triArea';
    if (q.contains('부채꼴') && q.contains('넓이')) return 'sectorArea';
    if (q.contains('부채꼴') || q.contains('호의 길이')) return 'sectorArc';
    if (levelId == 'H-GEO-01' || q.contains('라디안') || q.contains('호도')) {
      return 'radian';
    }
    if (q.contains('꼴에서') || q.contains('지나는 그래프의 식')) return 'graphEq';
    if (q.contains('주기') || q.contains('점근선 사이')) return 'period';
    if (q.contains('평행이동')) return 'shift';
    if (q.contains('최댓값') || q.contains('진폭') || q.contains('세로 배율')) {
      return 'amplitude';
    }
    if (q.contains('일 때 y의 값')) return 'value';
    if (q.contains('그래프의 식')) return 'graphEq';
    if (q.contains('사분면')) return 'quadrant';
    return 'other';
  }

  static const Map<String, List<String>> _steps = {
    'period': [
      '식에서 x 앞의 계수 b를 찾아',
      '사인·코사인은 2π를, 탄젠트는 π를 |b|로 나눠',
      '구한 주기만큼 x를 옮겨 그래프가 반복되는지 확인해',
    ],
    'amplitude': [
      '최댓값과 최솟값으로 |a|를 구해',
      '주어진 점을 넣어 a의 부호를 정해',
      '보기의 식에 그 점을 넣어 맞는지 확인해',
    ],
    'shift': [
      '좌우 이동량 p와 상하 이동량 q를 읽어',
      'x 자리에 x − p를 쓰고, 뒤에 + q를 붙여',
      '이동 방향(오른쪽 +, 왼쪽 −)이 맞는지 다시 봐',
    ],
    'graphEq': [
      '진폭(세로 배율) a와 주기로 b를 구해',
      '이동량 p, q를 읽어 식에 넣어',
      '그래프 위의 한 점을 넣어 식이 맞는지 확인해',
    ],
    'value': [
      'x 값이 어느 특수각인지 확인해',
      '단위원에서 그 각의 좌표로 값을 읽어',
      '그래프의 부호(위·아래)와 맞는지 확인해',
    ],
    'radian': [
      '180° = π라는 관계를 써',
      '도는 π/180을, 라디안은 180/π를 곱해',
      '약분해서 가장 간단한 꼴로 써',
    ],
    'sectorArc': [
      '각이 라디안인지 확인해',
      'l = rθ에 반지름과 중심각을 넣어',
      '구하는 값이 l, r, θ 중 무엇인지 다시 봐',
    ],
    'sectorArea': [
      '각이 라디안인지 확인해',
      'S = 1/2 r²θ 또는 S = 1/2 rl에 값을 넣어',
      'r²을 빠뜨리지 않았는지 확인해',
    ],
    'triArea': [
      '두 변과 그 사이의 끼인각을 찾아',
      '끼인각의 sin 값을 구해',
      'S = 1/2 ab sin C에 넣고 계산해',
    ],
    'sineLaw': [
      '마주 보는 변과 각을 짝지어',
      'a/sin A = 2R 꼴의 비례식을 세워',
      '모르는 변이나 각을 구하고 크기를 확인해',
    ],
    'cosineLaw': [
      '두 변과 끼인각을 찾아',
      'c² = a² + b² − 2ab cos C에 넣어',
      '제곱근을 구하고 변의 길이가 양수인지 확인해',
    ],
    'identity': [
      '쓸 관계식(덧셈정리·배각·상호관계)을 정해',
      '주어진 값을 넣어 식을 정리해',
      '부호와 범위를 다시 확인해',
    ],
    'quadrant': [
      '각을 0° 이상 360° 미만의 대표각으로 줄여',
      '대표각이 어느 사분면인지 정해',
      '그 사분면에서 sin, cos, tan의 부호를 확인해',
    ],
    'generalAngle': [
      '각에서 360°의 정수배를 빼거나 더해',
      '0° 이상 360° 미만의 대표각을 구해',
      '일반각 θ + 360°·k 꼴로 정리해',
    ],
    'equation': [
      '식을 sin x = k처럼 한 삼각함수로 정리해',
      '단위원이나 그래프에서 그 값을 갖는 각을 찾아',
      '주어진 범위 안의 해만 골라 원래 식에 넣어 확인해',
    ],
    'inequality': [
      '부등식을 등식으로 바꿔 경계각을 구해',
      '그래프에서 부등호를 만족하는 구간을 읽어',
      '경계각을 넣어 등호 포함 여부를 확인해',
    ],
    'other': [
      '문제에서 주어진 값을 정리해',
      '알맞은 관계식에 값을 넣어',
      '계산한 값을 보기와 대조해',
    ],
  };

  static String _formula(String question, String source, String kind) {
    final extracted = HighGeometryExplanation.extractFormulaBlock(source);
    // 공식 블록만 쓴다. 풀이 문장(…요.)이 통째로 잡히면 유형별 공식으로 대신한다.
    if (extracted != null &&
        extracted.trim().isNotEmpty &&
        extracted.length <= 60 &&
        !extracted.contains('요.')) {
      return _clean(extracted);
    }
    final q = '$question\n$source';
    switch (kind) {
      case 'period':
        return q.contains('tan') ? 'T = π/|b|' : 'T = 2π/|b|';
      case 'triArea':
        return 'S = 1/2 ab sin C';
      case 'sectorArc':
        return 'l = rθ';
      case 'sectorArea':
        return 'S = 1/2 r²θ = 1/2 rl';
      case 'sineLaw':
        return 'a/sin A = b/sin B = c/sin C = 2R';
      case 'cosineLaw':
        return 'c² = a² + b² − 2ab cos C';
      case 'radian':
        return '180° = π (라디안)';
      case 'shift':
      case 'graphEq':
      case 'amplitude':
        return q.contains('tan')
            ? 'y = a tan b(x − p) + q'
            : 'y = a sin b(x − p) + q';
      case 'quadrant':
      case 'generalAngle':
        return 'θ + 360°·k (k는 정수)';
      case 'inequality':
        return 'sin θ, cos θ의 값은 −1 이상 1 이하';
    }
    if (q.contains('sin²') || q.contains('상호관계')) {
      return 'sin²θ + cos²θ = 1';
    }
    return '삼각함수의 정의와 관계식';
  }

  static String _detail(String source, String formula, List<String> steps) {
    final body = _clean(source)
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .where((line) => !line.startsWith('【') && !line.startsWith('['))
        .take(4)
        .toList();
    final substitution = body.isEmpty
        ? '${steps[1]}.'
        : body.first;
    final simplify = body.length > 1
        ? body.skip(1).join(' ')
        : '${steps[2]}.';
    return '【상세 해설】 단계적으로 해결해\n'
        '[적용공식]\n$formula\n\n'
        '【이 문제 풀이】\n'
        '① ${steps[0]}.\n'
        '② $substitution\n'
        '③ $simplify';
  }

  /// 표기만 정리한다. 어투·숫자 글리프는 원문에서 바로 쓰고 치환하지 않는다.
  static String _clean(String text) {
    var s = text
        .replaceAll('Q1', '제1사분면')
        .replaceAll('Q2', '제2사분면')
        .replaceAll('Q3', '제3사분면')
        .replaceAll('Q4', '제4사분면')
        .replaceAll(' °', '°');
    s = s.replaceAll(RegExp(r'\s+,\s*'), ', ');
    return s;
  }
}
