import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid3_alg_verify.dart';
import 'mid3_test_kit.dart';
import 'mid3_unit_checks.dart';

// 중3 이차방정식: 화면 글의 방정식에서 계수를 직접 읽어 근을 다시 구해 정답 · 보기를 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-quadeq',
    title: '이차방정식',
    treeIds: const ['중3-이차방정식-01', '중3-이차방정식-02', '중3-이차방정식-03', '중3-이차방정식-04'],
    appliedId: '중3-이차방정식-응용',
    codes: const ['9수02-20'],
    legacy: const {
      'M-QUAD-01', 'M-QUAD-26', 'M-QUAD-02', 'M-QUAD-03', 'M-QUAD-27', 'M-QUAD-04', 'M-QUAD-05', 'M-QUAD-06', 'M-QUAD-07', 'M-QUAD-08', 'M-QUAD-09', //
      'M-QUAD-10', 'M-QUAD-28', 'M-QUAD-12', 'M-QUAD-14', 'M-QUAD-15', 'M-QUAD-16', 'M-QUAD-17', 'M-QUAD-18', 'M-QUAD-19', 'M-QUAD-20', 'M-QUAD-22', 'M-QUAD-25',
    },
    prereqLabels: const ['중3 다항식의 곱셈과 인수분해', '중3 제곱근과 실수', '중1 일차방정식'],
    internalCode: 'M3-QEQ',
    verify: verifyAlg,
  );

  test('검산기: 해 글 읽기(또는 · 중근 · ± · 분수)', () {
    expect(answerRoots('x = −2 또는 x = 3'), [-2, 3]);
    expect(answerRoots('x = 3 (중근)'), [3, 3]);
    expect(answerRoots('x = ±√{4}'), [-2, 2]);
    expect(sameList(answerRoots('x = {−3 ± √{5}/2}'), eqRoots('x^{2} + 3x + 1', '0')), isTrue);
    expect(algOk('이차방정식 x^{2} − 6x + 9 = 0의 해는?', 'x = 3 (중근)'), isTrue);
    expect(algOk('이차방정식 x^{2} − 6x + 9 = 0의 해는?', 'x = 3'), isFalse);
    expect(algOk('이차방정식 x^{2} = 5x의 해는?', 'x = 5'), isFalse);
  });

  test('근과 계수의 관계(M-QUAD-13)는 잇지 않고, 판별식 · 그래프 레벨(M-QUAD-11 · 21 · 23 · 24)은 이차함수 · 심화 단원이 맡는다. 이차방정식 문제 글에는 나오지 않는다', () {
    final units = ElemCourses.forGrade(9)!.units;
    String? owner(String id) => [for (final u in units) if (u.allTrees.any((t) => t.legacyLevelIds.contains(id))) u.id].singleOrNull;
    expect(owner('M-QUAD-13'), isNull);
    expect(owner('M-QUAD-11'), 'm3-quadrel');
    expect(owner('M-QUAD-23'), 'm3-quadrel');
    expect(owner('M-QUAD-21'), 'm3-quadfn');
    expect(owner('M-QUAD-24'), 'm3-quadfn');
    final bad = <String>[];
    for (final (s, p) in unit9('m3-quadeq', 2)) {
      final t = '${p.prompt} ${p.explanation}';
      if (RegExp(r'두 근의 합|두 근의 곱|판별식|x절편|그래프|해가 없').hasMatch(t)) bad.add('${s.id} $t');
    }
    expect(bad, isEmpty, reason: bad.take(5).join('\n'));
  });

  test('이차방정식 읽기: 해 · 중근 · 근의 공식', () {
    expect(elemSpeechText('x = {−3 ± √{5}/2}'), '엑스는 2분의 마이너스 3 플러스마이너스 루트 5');
    expect(elemSpeechText('x = 3 (중근)'), '엑스는 3, 중근');
    expect(elemSpeechText('x = −4 또는 x = 1'), '엑스는 마이너스 4 또는 엑스는 1');
    expect(ElemProblem(prompt: 'q', answer: '-3/2', explanation: '').isCorrect('-3/2'), isTrue);
  });
}
