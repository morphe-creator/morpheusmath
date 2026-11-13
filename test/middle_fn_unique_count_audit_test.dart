import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 한 세트 기본 20문항. 발문이 같아도 그래프가 다르면 다른 문항으로 센다.
String _instanceKey(MathProblem p) {
  final ex = p.functionExtras;
  final lines = (ex?.graphLines ?? const [])
      .map((l) =>
          '${l.index}:${l.slopeNumerator}/${l.slopeDenominator}:${l.yIntercept}')
      .join('|');
  final paras = (ex?.parabolas ?? const [])
      .map((g) =>
          '${g.index}:${g.aNumerator}/${g.aDenominator},${g.b},${g.c}')
      .join('|');
  final pts = (ex?.latticePoints ?? const [])
      .map((pt) => '${pt.x},${pt.y}')
      .join('|');
  return '${p.question}#${p.answer}#$lines#$paras#$pts';
}

void main() {
  final gen = FunctionProblemGenerator();

  String row(
    String id,
    int lv,
    int requested,
    int got,
    int uniqueQ,
    int uniqueInst,
  ) {
    final flag = uniqueInst < 20
        ? 'THIN'
        : uniqueInst < 40
            ? 'TIGHT'
            : 'OK';
    return 'Lv${lv.toString().padLeft(2)} $id | req=$requested got=$got '
        'q=$uniqueQ inst=$uniqueInst $flag';
  }

  test('일차·이차 레벨별 고유 문항 수 리포트', () {
    const requested = 80;
    final lines = <String>[];
    final thin = <String>[];
    final tight = <String>[];

    void audit(String label, List<String> ids) {
      lines.add('\n=== $label ===');
      for (var i = 0; i < ids.length; i++) {
        final id = ids[i];
        final ps = gen.generate(id, requested);
        final uniqueQ = ps.map((p) => p.question).toSet().length;
        final uniqueInst = ps.map(_instanceKey).toSet().length;
        lines.add(row(id, i + 1, requested, ps.length, uniqueQ, uniqueInst));
        if (uniqueInst < 20) {
          thin.add('$label $id inst=$uniqueInst q=$uniqueQ got=${ps.length}');
        } else if (uniqueInst < 40) {
          tight.add('$label $id inst=$uniqueInst q=$uniqueQ got=${ps.length}');
        }
      }
    }

    audit('좌표', middleCoordinatePlaneLevelIds);
    audit('일차', middleLinearFunctionLevelIds);
    audit('이차', middleQuadraticFunctionLevelIds);

    // ignore: avoid_print
    print(lines.join('\n'));
    // ignore: avoid_print
    print('\nTHIN(<20 inst): ${thin.isEmpty ? 'none' : thin.join(' | ')}');
    // ignore: avoid_print
    print('TIGHT(20~39 inst): ${tight.isEmpty ? 'none' : tight.join(' | ')}');

    expect(thin, isEmpty, reason: '고유 인스턴스 20 미만\n${thin.join('\n')}');
  });
}
