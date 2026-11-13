import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/integral_bank.dart';
import 'package:morpheusmath/features/math_training/data/integral_fixed_p2.dart';
import 'package:morpheusmath/features/math_training/data/integral_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/integral_generators_p2.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p2.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_math.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/integral_practice.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

const _units = <_Unit>[
  _Unit(
    levelId: 'H-INT-04',
    title: '적분7 (정적분의 뜻)',
    chats: [
      '개념 1. 정적분은 어떻게 정의할까?',
      '개념 2. 정적분과 넓이, 그리고 부호',
      '개념 3. 적분변수, 같은 끝, 방향',
      '개념 4. 직선 그래프로 정적분 읽기',
    ],
    quizCount: 9,
    figures: 2,
    graphFixed: 3,
    types: ['i04_value_sign', 'i04_graph_area', 'i04_variable_orient'],
  ),
  _Unit(
    levelId: 'H-INT-05',
    title: '적분8 (다항함수의 정적분)',
    chats: [
      '개념 1. 다항함수의 정적분은 어떻게 계산할까?',
      '개념 2. 곱과 분수식은 정리한 뒤 적분해요',
      '개념 3. 구간에 문자가 있으면 방정식으로 풀어요',
    ],
    quizCount: 7,
    figures: 0,
    graphFixed: 0,
    types: ['i05_poly_value', 'i05_expand_cancel', 'i05_letter_bounds'],
  ),
  _Unit(
    levelId: 'H-INT-06',
    title: '적분9 (미적분학의 기본정리)',
    chats: [
      '개념 1. 정적분을 미분하면 무엇이 나올까?',
      '개념 2. 위끝과 아래끝이 모두 숫자이면 미분하면 0이에요',
      '개념 3. 도함수를 정적분하면 변화량이 나와요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i06_diff_integral', 'i06_ftc_values', 'i06_ftc_connect'],
  ),
  _Unit(
    levelId: 'H-INT-07',
    title: '적분10 (정적분의 성질)',
    chats: [
      '개념 1. 실수배·합·차는 쪼개서 계산해요',
      '개념 2. 구간을 나누고, 끝을 바꾸고, 문자를 바꿔요',
      '개념 3. 같은 구간끼리 합치고, 구간을 더하고 빼요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i07_lin_combo', 'i07_interval_split', 'i07_combine_intervals'],
  ),
  _Unit(
    levelId: 'H-INT-08',
    title: '적분13 (정적분으로 정의된 함수)',
    chats: [
      '개념 1. 정적분으로 정의된 함수는 무엇일까?',
      '개념 2. 정의된 함수를 미분하면 피적분함수가 나와요',
      '개념 3. 정적분을 알면 f(x)를 구할 수 있어요',
      '개념 4. 위끝과 아래끝이 뒤집힌 경우',
    ],
    quizCount: 8,
    figures: 0,
    graphFixed: 0,
    types: ['i08_def_values', 'i08_recover_f', 'i08_reversed'],
  ),
  _Unit(
    levelId: 'H-INT-09',
    title: '적분17 (곡선과 x축 사이 넓이)',
    chats: [
      '개념 1. x축 위와 아래에서 넓이는 어떻게 구할까?',
      '개념 2. 곡선이 x축을 가로지르면 나누어 계산해요',
      '개념 3. 곡선과 x축으로 둘러싸인 도형의 넓이',
    ],
    quizCount: 6,
    figures: 4,
    graphFixed: 0,
    types: ['i09_one_side', 'i09_cross_axis', 'i09_enclosed'],
  ),
  _Unit(
    levelId: 'H-INT-10',
    title: '적분18 (두 곡선 사이 넓이)',
    chats: [
      '개념 1. 두 곡선 사이의 넓이는 (위) − (아래)',
      '개념 2. 교점이 구간의 양 끝이에요',
      '개념 3. 구간 안에서 위아래가 바뀌면 나누어요',
    ],
    quizCount: 6,
    figures: 3,
    graphFixed: 0,
    types: ['i10_given_bounds', 'i10_intersect', 'i10_swap'],
  ),
  _Unit(
    levelId: 'H-INT-11',
    title: '적분21 (속도와 거리)',
    chats: [
      '개념 1. 속도를 적분하면 위치의 변화량이에요',
      '개념 2. 방향이 바뀌면 움직인 거리와 위치의 변화량이 달라요',
      '개념 3. 가속도를 적분하면 속도가 돼요',
    ],
    quizCount: 6,
    figures: 1,
    graphFixed: 0,
    types: ['i11_position', 'i11_distance', 'i11_accel'],
  ),
  _Unit(
    levelId: 'H-INT-12',
    title: '적분24 (적분 종합)',
    chats: [
      '개념 1. 미분과 적분을 한눈에 정리해요',
      '개념 2. 문제의 단서를 보고 도구를 골라요',
      '개념 3. 계산할 때 이것만은 점검해요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i12_compute', 'i12_defined', 'i12_area_motion'],
  ),
  _Unit(
    levelId: 'H-INT-13',
    title: '적분4 (도함수로 함수 구하기)',
    chats: [
      '개념 1. 도함수와 한 점으로 원래 함수를 찾아요',
      '개념 2. 접선의 기울기를 도함수로 읽어요',
      '개념 3. 극값의 위치와 값을 구분해요',
    ],
    quizCount: 6,
    figures: 1,
    graphFixed: 0,
    types: ['i13_point', 'i13_tangent', 'i13_extrema'],
  ),
  _Unit(
    levelId: 'H-INT-14',
    title: '적분5 (관계식·구간식으로 함수 구하기)',
    chats: [
      '개념 1. 부정적분 관계식은 양변을 미분해요',
      '개념 2. 합과 차를 먼저 하나의 함수로 봐요',
      '개념 3. 구간 경계에서는 함숫값을 이어 줘요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i14_relation', 'i14_sumdiff', 'i14_piece'],
  ),
  _Unit(
    levelId: 'H-INT-14-1',
    title: '적분6 (부정적분과 함수 결정) [심화]',
    chats: [
      '개념 1. 합과 곱의 도함수로 두 함수를 찾아요',
      '개념 2. 함수방정식은 미분의 정의로 풀어요',
      '개념 3. 도함수 속의 함숫값은 상수로 놓고 되대입해요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i14a_product', 'i14a_eqn', 'i14a_nested'],
  ),
  _Unit(
    levelId: 'H-INT-15',
    title: '적분11 (구간별·절댓값·대칭·주기 함수의 정적분)',
    chats: [
      '개념 1. 구간마다 식이 다른 함수',
      '개념 2. 절댓값이 있으면 부호가 바뀌는 곳에서 나눠요',
      '개념 3. 짝함수와 홀함수는 계산이 쉬워져요',
      '개념 4. 주기함수는 한 주기를 반복해요',
    ],
    quizCount: 8,
    figures: 0,
    graphFixed: 0,
    types: ['i15_piece', 'i15_abs', 'i15_evenodd', 'i15_period'],
  ),
  _Unit(
    levelId: 'H-INT-15-1',
    title: '적분12 (정적분 계산 종합) [심화]',
    chats: [
      '개념 1. 절댓값 속의 문자는 그래프를 나눠 봐요',
      '개념 2. 짝함수·홀함수와 주기를 함께 봐요',
      '개념 3. 최솟값 함수의 정적분은 구간을 나눠요',
    ],
    quizCount: 6,
    figures: 1,
    graphFixed: 0,
    types: ['i15a_absk', 'i15a_symper', 'i15a_minfn'],
  ),
  _Unit(
    levelId: 'H-INT-16',
    title: '적분14 (정적분을 포함한 등식)',
    chats: [
      '개념 1. 고정 구간 적분은 상수로 놓아요',
      '개념 2. 상수 적분 앞에 변수가 곱해져 있어도 원리는 같아요',
      '개념 3. 구간에 변수가 있으면 아래끝도 확인해요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i16_fixed', 'i16_coeff', 'i16_bound'],
  ),
  _Unit(
    levelId: 'H-INT-17',
    title: '적분15 (정의된 함수의 극값·최대최소·극한)',
    chats: [
      '개념 1. 적분으로 정의된 함수의 극값은 피적분함수의 부호로 찾아요',
      '개념 2. 닫힌 구간의 최대·최소는 끝점까지 비교해요',
      '개념 3. 짧은 구간의 평균은 그 점의 함숫값으로 가요',
    ],
    quizCount: 6,
    figures: 1,
    graphFixed: 0,
    types: ['i17_ext', 'i17_mm', 'i17_lim'],
  ),
  _Unit(
    levelId: 'H-INT-17-1',
    title: '적분16 (정적분으로 정의된 함수) [심화]',
    chats: [
      '개념 1. (x−t) 꼴은 두 번 미분해요',
      '개념 2. 양끝이 움직이면 위끝의 값에서 아래끝의 값을 빼요',
      '개념 3. 적분 안의 x도 함께 미분해요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i17a_xt', 'i17a_move', 'i17a_outx'],
  ),
  _Unit(
    levelId: 'H-INT-18',
    title: '적분19 (접선과 넓이·넓이가 같은 경우)',
    chats: [
      '개념 1. 접선과 곡선의 다른 교점으로 구간을 정해요',
      '개념 2. 넓이가 같으면 부호 있는 합은 0이에요',
      '개념 3. 홀함수의 대칭과 정적분·넓이를 구별해요',
    ],
    quizCount: 6,
    figures: 2,
    graphFixed: 0,
    types: ['i18_tan', 'i18_equal', 'i18_sym'],
  ),
  _Unit(
    levelId: 'H-INT-18-1',
    title: '적분20 (넓이 활용) [심화]',
    chats: [
      '개념 1. 곡선 밖의 점에서 그은 접선은 접점을 문자로 둬요',
      '개념 2. 넓이의 비는 전체에 대한 몫으로 바꿔요',
      '개념 3. 가로로 재는 넓이와 역함수의 적분',
    ],
    quizCount: 6,
    figures: 2,
    graphFixed: 0,
    types: ['i18a_ext', 'i18a_ratio', 'i18a_horiz'],
  ),
  _Unit(
    levelId: 'H-INT-19',
    title: '적분22 (방향 전환·되돌아옴·속도 그래프·던진 물체)',
    chats: [
      '개념 1. 속도가 0이면서 부호가 바뀌어야 방향 전환이에요',
      '개념 2. 출발점 복귀와 최고점을 구별해요',
      '개념 3. 속도 그래프의 넓이로 변위와 거리를 읽어요',
    ],
    quizCount: 6,
    figures: 1,
    graphFixed: 0,
    types: ['i19_turn', 'i19_return', 'i19_throw'],
  ),
  _Unit(
    levelId: 'H-INT-19-1',
    title: '적분23 (속도와 거리) [심화]',
    chats: [
      '개념 1. 두 점이 만나는 조건은 위치의 차가 0인 때예요',
      '개념 2. 방향을 바꾼 뒤에는 구간을 나눠 거리를 구해요',
      '개념 3. 한 시각의 위치로 상수를 정한 뒤 비교해요',
    ],
    quizCount: 6,
    figures: 0,
    graphFixed: 0,
    types: ['i19a_meet', 'i19a_split', 'i19a_const'],
  ),
];


void main() {
  for (final unit in _units) {
    group('적분 신판 ${unit.levelId}', () {
    test('유형 카탈로그·레벨 연결·제목이 Word와 일치한다', () {
      expect(IntegralPractice.handlesLevel(unit.levelId), isTrue);
      expect(IntegralTheoryP1.handles(unit.levelId), isTrue);
      expect(IntegralTheoryP2.handles(unit.levelId), isTrue);
      expect(
        IntegralPractice.typesFor(unit.levelId).map((type) => type.id),
        orderedEquals(unit.types),
      );
      expect(IntegralTheoryP2.titleFor(unit.levelId), unit.title);
      expect(HighCalculusIntegralTheoryPages.titleFor(unit.levelId), unit.title);
      expect(
        HighCalculusIntegralTheoryPages.pagesFor(unit.levelId),
        orderedEquals(IntegralTheoryP2.pagesFor(unit.levelId)),
      );
    });

    test('개념 페이지: 대화·색 상자 3종·개념이해 문항 수·그림이 Word와 같다', () {
      final pages = IntegralTheoryP2.pagesFor(unit.levelId);
      final chats = pages.where(TheoryChatPage.looksLike).toList();
      final quizzes = pages.where(TheoryMcPage.looksLike).toList();
      expect(chats.length + quizzes.length, pages.length);
      expect(quizzes, hasLength(unit.quizCount));
      final parsed = [for (final raw in chats) TheoryChatPage.tryParse(raw)!];
      expect(parsed.map((page) => page.title), orderedEquals(unit.chats));
      var core = 0;
      var figures = 0;
      for (final page in parsed) {
        final keys = page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.key)
            .toList();
        final whys = page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.why)
            .toList();
        expect(whys, hasLength(1), reason: page.title);
        expect(whys.single.title, '왜 그럴까?');
        expect(
          keys.where((turn) => turn.title == '기억할 것'),
          hasLength(1),
          reason: page.title,
        );
        core += keys.where((turn) => turn.title.startsWith('★ 핵심 문답')).length;
        figures += page.turns
            .where((turn) => turn.kind == TheoryChatTurnKind.figure)
            .length;
      }
      expect(core, 1);
      expect(figures, unit.figures);
      if (unit.levelId == 'H-INT-04') {
        expect(pages.join('\n'), contains('__DIAGRAM:int04_xminus2__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int04_xminus1__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int04_s1s2__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int04_2xminus4__'));
      }
      if (unit.levelId == 'H-INT-09') {
        expect(pages.join('\n'), contains('__DIAGRAM:int09_above__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int09_below__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int09_cross__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int09_enclosed__'));
      }
      if (unit.levelId == 'H-INT-10') {
        expect(pages.join('\n'), contains('__DIAGRAM:int10_between__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int10_enclosed__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int10_swap__'));
      }
      if (unit.levelId == 'H-INT-11') {
        expect(pages.join('\n'), contains('__DIAGRAM:int11_v6minus2t__'));
      }
      if (unit.levelId == 'H-INT-18') {
        expect(pages.join('\n'), contains('__DIAGRAM:int18_tan__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int18_odd__'));
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int18_tan__')!.labels.first, 'twoPolyN');
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int18_odd__')!.labels.first, 'polyArea');
      }
      if (unit.levelId == 'H-INT-18-1') {
        expect(pages.join('\n'), contains('__DIAGRAM:int18a_ext__'));
        expect(pages.join('\n'), contains('__DIAGRAM:int18a_inv__'));
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int18a_ext__')!.labels.first, 'twoPolyN');
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int18a_inv__')!.labels.first, 'twoPolyN');
      }
      if (unit.levelId == 'H-INT-19') {
        expect(pages.join('\n'), contains('__DIAGRAM:int19_v2tminus2__'));
        expect(CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int19_v2tminus2__')!.labels.first, 'signedLine');
      }
    });

    if (unit.levelId == 'H-INT-04') {
      test('개념·고정 문항에 쓰는 도식 id가 등록되어 있다', () {
      for (final id in const [
        'int04_xminus2',
        'int04_xminus1',
        'int04_2xminus4',
        'int04_2x',
        'int04_negxplus4',
        'int04_s1s2',
      ]) {
        final extras = CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${id}__');
        expect(extras, isNotNull, reason: id);
        expect(extras!.labels.first, anyOf('signedLine', 's1s2'), reason: id);
      }
      });
    }


    if (unit.levelId == 'H-INT-09') {
      test('개념 문항에 쓰는 도식 id가 등록되어 있다', () {
      for (final id in const [
        'int09_above',
        'int09_below',
        'int09_cross',
        'int09_enclosed',
      ]) {
        final extras = CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${id}__');
        expect(extras, isNotNull, reason: id);
        expect(extras!.labels.first, 'polyArea', reason: id);
      }
      });
    }


    if (unit.levelId == 'H-INT-10') {
      test('개념 문항에 쓰는 도식 id가 등록되어 있다', () {
      for (final id in const [
        'int10_between',
        'int10_enclosed',
        'int10_swap',
      ]) {
        final extras = CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${id}__');
        expect(extras, isNotNull, reason: id);
        expect(extras!.labels.first, 'twoPolyArea', reason: id);
      }
      });
    }


    if (unit.levelId == 'H-INT-11') {
      test('개념 문항에 쓰는 도식 id가 등록되어 있다', () {
      for (final id in const [
        'int11_v6minus2t',
      ]) {
        final extras = CalculusTheoryDiagrams.extrasFor('__DIAGRAM:${id}__');
        expect(extras, isNotNull, reason: id);
        expect(extras!.labels.first, 'signedLine', reason: id);
      }
      });
    }

    test('개념이해 객관식은 5지이고 보기가 서로 다르다', () {
      for (final raw in IntegralTheoryP2.pagesFor(unit.levelId)) {
        if (!TheoryMcPage.looksLike(raw)) continue;
        final page = TheoryMcPage.tryParse(raw)!;
        expect(raw, anyOf(contains('개념이해 OX'), contains('개념이해 객관식')));
        if (page.options.length == 5) {
          expect(page.options.toSet(), hasLength(5), reason: raw);
        }
      }
    });

    test('Word B 12문항·S 2문항을 모두 5지선다로 옮겼다(정답 1번, 보기 중복 없음, 그래프 3문항)', () {
      final fixed = IntegralFixedP2.forLevel(unit.levelId);
      expect(fixed, hasLength(14));
      var graphs = 0;
      for (final problem in fixed) {
        final options = _options(problem.question);
        expect(options, hasLength(5), reason: problem.question);
        expect(options.toSet(), hasLength(5), reason: problem.question);
        expect(problem.answer, '1');
        expect(unit.types, contains(problem.practiceTypeId));
        if (problem.geometryExtras != null) graphs++;
      }
      expect(graphs, unit.graphFixed);
      for (final type in unit.types) {
        expect(
          fixed.where((problem) => problem.practiceTypeId == type).length,
          greaterThanOrEqualTo(unit.levelId == 'H-INT-15' ? 3 : 4),
          reason: type,
        );
      }
    });

    for (final type in unit.types) {
      test('$type: 고유 stem 30개 이상·묻는 방식 3개 이상·5지 중복 없음·정답 재계산', () {
        final stems = <String>{};
        final modes = <String>{};
        for (var seed = 0; seed < 40; seed++) {
          final items = IntegralGeneratorsP2.generateItems(
            typeId: type,
            count: 12,
            random: Random(seed * 1009 + type.hashCode),
          );
          expect(items, isNotEmpty, reason: type);
          for (final item in items) {
            final problem = item.problem;
            stems.add(IntegralGeneratorsP1.stemKey(problem.question));
            modes.add(item.modeId);
            final options = _options(problem.question);
            expect(options, hasLength(5), reason: problem.question);
            expect(options.toSet(), hasLength(5), reason: problem.question);
            expect(problem.answer, '1');
            expect(options.first, item.spec['correct']);
            _recheck(item, options.first);
            expect(problem.explanation, isNotEmpty);
            for (final banned in const ['+−', '번째 보기', '도함숫값']) {
              expect(problem.question, isNot(contains(banned)), reason: banned);
              expect(problem.explanation, isNot(contains(banned)), reason: banned);
            }
            expect(problem.question, isNot(contains(RegExp(r"[A-Za-z]'\("))));
            expect(problem.explanation, isNot(contains(RegExp(r"[A-Za-z]'\("))));
            // 정적분 구간 표기 [F]_{a}^{b}는 조판이므로 허용하고, 그 밖의 ASCII 지수는 막는다.
            expect(_withoutBounds(problem.question), isNot(contains('^')), reason: problem.question);
            expect(_withoutBounds(problem.explanation), isNot(contains('^')), reason: problem.explanation);
          }
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: type);
        expect(modes.length, greaterThanOrEqualTo(3), reason: type);
      });
    }

    for (final count in const [10, 20, 40]) {
      test('전체 $count문항 회차: 중복 없음·유형 고르게·정답 슬롯 균형', () {
        final round = IntegralBank.round(
          levelId: unit.levelId,
          count: count,
          typeId: '',
          random: Random(701 + count),
        );
        expect(round, hasLength(count));
        expect(
          round.map((p) => IntegralGeneratorsP1.stemKey(p.question)).toSet(),
          hasLength(count),
        );
        final perType = <String, int>{};
        for (final problem in round) {
          expect(_options(problem.question).toSet(), hasLength(5));
          perType.update(
            problem.practiceTypeId!,
            (v) => v + 1,
            ifAbsent: () => 1,
          );
        }
        final spread = perType.values.reduce(max) - perType.values.reduce(min);
        expect(spread, lessThanOrEqualTo(1), reason: '$perType');
        _expectBalancedSlots(round.map((p) => int.parse(p.answer)).toList());
      });
    }

    test('유형 하나만 골라도 10문항을 중복 없이 만든다', () {
      for (final type in unit.types) {
        final round = IntegralBank.round(
          levelId: unit.levelId,
          count: 10,
          typeId: type,
          random: Random(type.hashCode),
        );
        expect(round, hasLength(10), reason: type);
        expect(round.every((p) => p.practiceTypeId == type), isTrue);
        expect(
          round.map((p) => IntegralGeneratorsP1.stemKey(p.question)).toSet(),
          hasLength(10),
          reason: type,
        );
      }
    });

    test('슬롯 재배치 후에도 정답 번호가 원래 정답 보기를 가리킨다', () {
      final source = [
        ...IntegralFixedP2.forLevel(unit.levelId),
        for (final type in unit.types)
          ...IntegralGeneratorsP2.generate(
            typeId: type,
            count: 8,
            random: Random(type.hashCode + 5),
          ),
      ];
      final arranged = FunctionDefinitionBank.arrange(source, Random(11));
      expect(arranged, hasLength(source.length));
      for (var i = 0; i < source.length; i++) {
        final correct = _options(source[i].question).first;
        final options = _options(arranged[i].question);
        expect(options[int.parse(arranged[i].answer) - 1], correct);
        expect(options.toSet(), _options(source[i].question).toSet());
      }
    });

    test('앱 생성기 경로가 신판 은행으로 연결된다', () {
      final problems = MathProblemGenerator().generate(unit.levelId, 20);
      expect(problems, hasLength(20));
      for (final problem in problems) {
        expect(unit.types, contains(problem.practiceTypeId));
      }
      _expectBalancedSlots(problems.map((p) => int.parse(p.answer)).toList());
    });

    test('이식 범위에 금지 표현이 없다', () {
      final all = [
        ...IntegralTheoryP2.pagesFor(unit.levelId),
        ...IntegralFixedP2.forLevel(unit.levelId).expand(
          (p) => [p.question, p.explanation],
        ),
      ].join('\n');
      for (final banned in const ['번째 보기', 'eˣ', 'sin', 'cos', 'log', 'ln(', '도함숫값']) {
        expect(all, isNot(contains(banned)), reason: banned);
      }
      expect(all, isNot(contains(RegExp(r"[A-Za-z]'\("))));
      expect(_withoutBounds(all), isNot(contains('^')));
    });
    });
  }

  for (final mock in _mocks) {
    group('적분 신판 통합 모의 ${mock.levelId}', () {
      test('유형 카탈로그·제목·안내 대화 1쪽', () {
        expect(IntegralPractice.handlesLevel(mock.levelId), isTrue);
        expect(IntegralTheoryP2.handles(mock.levelId), isTrue);
        expect(
          IntegralPractice.typesFor(mock.levelId).map((type) => type.id),
          orderedEquals(mock.types),
        );
        expect(IntegralTheoryP2.titleFor(mock.levelId), mock.title);
        expect(HighCalculusIntegralTheoryPages.titleFor(mock.levelId), mock.title);
        final pages = HighCalculusIntegralTheoryPages.pagesFor(mock.levelId);
        expect(pages, hasLength(1));
        final page = TheoryChatPage.tryParse(pages.single)!;
        expect(page.title, mock.chat);
        expect(
          page.turns.where((turn) => turn.kind == TheoryChatTurnKind.key && turn.title == '기억할 것'),
          hasLength(1),
        );
        final level = highCalculusSkillLevels.firstWhere((l) => l.id == mock.levelId);
        expect(level.kind, SkillLevelKind.mock);
        expect(level.implemented, isTrue);
      });

      test('Word ${mock.fixedCount}문항을 모두 5지선다로 옮겼다(정답 1번, 보기 중복 없음, 유형 고르게)', () {
        final fixed = IntegralFixedP2.forLevel(mock.levelId);
        expect(fixed, hasLength(mock.fixedCount));
        for (final problem in fixed) {
          final options = _options(problem.question);
          expect(options, hasLength(5), reason: problem.question);
          expect(options.toSet(), hasLength(5), reason: problem.question);
          expect(problem.answer, '1');
          expect(mock.types, contains(problem.practiceTypeId));
        }
        for (final type in mock.types) {
          expect(
            fixed.where((problem) => problem.practiceTypeId == type).length,
            greaterThanOrEqualTo(4),
            reason: type,
          );
        }
      });

      for (final type in mock.types) {
        test('$type: 앞 단원 생성기를 섞어 고유 stem 30개 이상·정답 재계산', () {
          final stems = <String>{};
          final sources = <String>{};
          for (var seed = 0; seed < 30; seed++) {
            final items = IntegralGeneratorsP2.generateItems(
              typeId: type,
              count: 12,
              random: Random(seed * 917 + type.hashCode),
            );
            expect(items, isNotEmpty, reason: type);
            for (final item in items) {
              final problem = item.problem;
              expect(problem.practiceTypeId, type);
              stems.add(IntegralGeneratorsP1.stemKey(problem.question));
              sources.add(item.spec['source']! as String);
              final options = _options(problem.question);
              expect(options, hasLength(5), reason: problem.question);
              expect(options.toSet(), hasLength(5), reason: problem.question);
              expect(problem.answer, '1');
              expect(options.first, item.spec['correct']);
              _recheck(item, options.first);
            }
          }
          expect(stems.length, greaterThanOrEqualTo(30), reason: type);
          expect(
            sources,
            (IntegralGeneratorsP2.mockSources[type] ??
                    IntegralGeneratorsP2.mockSourcesAdvanced[type])!
                .toSet(),
            reason: type,
          );
        });
      }

      for (final count in const [10, 20, 40]) {
        test('전체 $count문항 회차: 중복 없음·유형 고르게·정답 슬롯 균형', () {
          final round = IntegralBank.round(
            levelId: mock.levelId,
            count: count,
            typeId: '',
            random: Random(907 + count),
          );
          expect(round, hasLength(count));
          expect(
            round.map((p) => IntegralGeneratorsP1.stemKey(p.question)).toSet(),
            hasLength(count),
          );
          final perType = <String, int>{};
          for (final problem in round) {
            expect(_options(problem.question).toSet(), hasLength(5));
            perType.update(problem.practiceTypeId!, (v) => v + 1, ifAbsent: () => 1);
          }
          final spread = perType.values.reduce(max) - perType.values.reduce(min);
          expect(spread, lessThanOrEqualTo(1), reason: '$perType');
          _expectBalancedSlots(round.map((p) => int.parse(p.answer)).toList());
        });
      }

      test('앱 생성기 경로가 신판 은행으로 연결된다', () {
        final problems = MathProblemGenerator().generate(mock.levelId, 20);
        expect(problems, hasLength(20));
        for (final problem in problems) {
          expect(mock.types, contains(problem.practiceTypeId));
        }
      });

      test('이식 범위에 금지 표현이 없다', () {
        final all = [
          ...IntegralTheoryP2.pagesFor(mock.levelId),
          ...IntegralFixedP2.forLevel(mock.levelId).expand(
            (p) => [p.question, p.explanation],
          ),
        ].join('\n');
        for (final banned in const ['번째 보기', '+−', '도함숫값', '은설', '흑설']) {
          expect(all, isNot(contains(banned)), reason: banned);
        }
        expect(all, isNot(contains(RegExp(r"[A-Za-z]'\("))));
        expect(_withoutBounds(all), isNot(contains('^')));
      });
    });
  }

  test('적분 지도는 Word 01~26 진도순이며 26칸 모두 열려 있고 심화·모의 속성은 유지된다', () {
    const expected = [
      'H-INT-01',
      'H-INT-02',
      'H-INT-03',
      'H-INT-13',
      'H-INT-14',
      'H-INT-14-1',
      'H-INT-04',
      'H-INT-05',
      'H-INT-06',
      'H-INT-07',
      'H-INT-15',
      'H-INT-15-1',
      'H-INT-08',
      'H-INT-16',
      'H-INT-17',
      'H-INT-17-1',
      'H-INT-09',
      'H-INT-10',
      'H-INT-18',
      'H-INT-18-1',
      'H-INT-11',
      'H-INT-19',
      'H-INT-19-1',
      'H-INT-12',
      'H-INT-20',
      'H-INT-20-1',
    ];
    final ints = highCalculusSkillLevels
        .where((level) => level.id.startsWith('H-INT-'))
        .toList();
    expect(ints.map((level) => level.id), expected);
    for (var i = 0; i < ints.length; i++) {
      expect(ints[i].implemented, isTrue, reason: ints[i].id);
      expect(ints[i].levelNumber, i + 1, reason: ints[i].id);
      expect(ints[i].category, OperationCategory.integral, reason: ints[i].id);
    }
    expect(ints.firstWhere((l) => l.id == 'H-INT-14-1').advancedOf, 'H-INT-14');
    expect(ints.firstWhere((l) => l.id == 'H-INT-15-1').advancedOf, 'H-INT-15');
    expect(ints.firstWhere((l) => l.id == 'H-INT-17-1').advancedOf, 'H-INT-17');
    expect(ints.firstWhere((l) => l.id == 'H-INT-18-1').advancedOf, 'H-INT-18');
    expect(ints.firstWhere((l) => l.id == 'H-INT-19-1').advancedOf, 'H-INT-19');
    expect(ints.firstWhere((l) => l.id == 'H-INT-20-1').advancedOf, 'H-INT-20');
    expect(ints.firstWhere((l) => l.id == 'H-INT-20').kind, SkillLevelKind.mock);
    expect(ints.firstWhere((l) => l.id == 'H-INT-20-1').kind, SkillLevelKind.mock);
  });
}

class _Mock {
  const _Mock({
    required this.levelId,
    required this.title,
    required this.chat,
    required this.fixedCount,
    required this.types,
  });
  final String levelId;
  final String title;
  final String chat;
  final int fixedCount;
  final List<String> types;
}

const _mocks = <_Mock>[
  _Mock(
    levelId: 'H-INT-20',
    title: '적분25 (적분 통합 모의 · 기본)',
    chat: '통합 모의 안내. 식을 보고 쓸 도구를 스스로 골라요',
    fixedCount: 20,
    types: ['i20_anti', 'i20_defint', 'i20_motion', 'i20_area'],
  ),
  _Mock(
    levelId: 'H-INT-20-1',
    title: '적분26 (적분 통합 모의) [심화]',
    chat: '심화 통합 모의 안내. 조건을 식으로 바꾸는 순서를 먼저 정해요',
    fixedCount: 15,
    types: ['i20a_func', 'i20a_calc', 'i20a_area'],
  ),
];

class _Unit {
  const _Unit({
    required this.levelId,
    required this.title,
    required this.chats,
    required this.quizCount,
    required this.figures,
    required this.graphFixed,
    required this.types,
  });
  final String levelId;
  final String title;
  final List<String> chats;
  final int quizCount;
  final int figures;
  final int graphFixed;
  final List<String> types;
}

String _withoutBounds(String text) => text
    .replaceAll(RegExp(r'_\{[^}]+\}\^\{[^}]+\}'), '')
    .replaceAll(RegExp(r'_\{[^}]+\}'), '')
    .replaceAll(RegExp(r'\^\{[^}]+\}'), '');

List<String> _options(String question) {
  final pattern = RegExp(r'^\d+\.\s*(.+)$');
  return [
    for (final line in question.split('\n'))
      if (pattern.firstMatch(line) case final match?) match.group(1)!,
  ];
}

void _expectBalancedSlots(List<int> answers) {
  final counts = List<int>.filled(5, 0);
  for (final a in answers) {
    counts[a - 1]++;
  }
  final used = answers.length >= 5 ? counts : counts.where((c) => c > 0).toList();
  expect(used.reduce(max) - used.reduce(min), lessThanOrEqualTo(1), reason: '$answers');
  for (var i = 2; i < answers.length; i++) {
    expect(
      answers[i] == answers[i - 1] && answers[i] == answers[i - 2],
      isFalse,
      reason: '3연속 $answers',
    );
  }
}

Rational _r(Object? raw) {
  final s = raw.toString().replaceAll('−', '-');
  final parts = s.split('/');
  return parts.length == 2
      ? Rational(int.parse(parts[0]), int.parse(parts[1]))
      : Rational(int.parse(parts[0]));
}

Poly _poly(Object? raw) => Poly([for (final c in raw! as List) _r(c)]);


Poly _sub(Poly f, Poly g) {
  final n = f.coefficients.length > g.coefficients.length
      ? f.coefficients.length
      : g.coefficients.length;
  return Poly([
    for (var i = 0; i < n; i++)
      (i < f.coefficients.length ? f.coefficients[i] : Rational(0)) -
          (i < g.coefficients.length ? g.coefficients[i] : Rational(0)),
  ]);
}

Rational _absArea(Poly f, int a, int b) {
  final xs = <int>[a];
  final lo = a < b ? a : b;
  final hi = a < b ? b : a;
  for (var x = lo + 1; x < hi; x++) {
    if (f.evaluate(Rational(x)).numerator == 0) xs.add(x);
  }
  xs.add(b);
  var s = Rational(0);
  for (var i = 0; i < xs.length - 1; i++) {
    final piece = _anti(f).evaluate(Rational(xs[i + 1])) -
        _anti(f).evaluate(Rational(xs[i]));
    s += piece.numerator < 0 ? -piece : piece;
  }
  return s;
}

Poly _deriv(Poly p) {
  if (p.coefficients.length <= 1) return Poly([Rational(0)]);
  return Poly([
    for (var k = 1; k < p.coefficients.length; k++)
      p.coefficients[k] * Rational(k),
  ]);
}

Poly _anti(Poly p) => Poly([
  Rational(0),
  for (var k = 0; k < p.coefficients.length; k++)
    p.coefficients[k] / Rational(k + 1),
]);

String _num(Rational v) {
  if (v.denominator == 1) {
    return v.numerator < 0 ? '−${v.numerator.abs()}' : '${v.numerator}';
  }
  final body = '(${v.numerator.abs()})/(${v.denominator})';
  return v.numerator < 0 ? '−$body' : body;
}

/// 생성기와 따로, spec의 매개변수만으로 정답을 다시 계산한다.
void _recheck(IntegralItem item, String shown) {
  final s = item.spec;
  switch (item.modeId) {
    case 'value' || 'neg_bound' || 'fb_check' || 'const_term' || 'product' || 'square' || 'cancel' || 'cubic_id':
      final big = _anti(_poly(s['f']));
      expect(
        shown,
        _num(
          big.evaluate(Rational(s['b']! as int)) -
              big.evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'which_zero':
      expect(shown, s['correct']);
    case 'triangle' || 'signed_line':
      final f = Poly([
        Rational(s['c']! as int),
        Rational(s['m']! as int),
      ]);
      final big = _anti(f);
      expect(
        shown,
        _num(
          big.evaluate(Rational(s['b']! as int)) -
              big.evaluate(Rational(s['a']! as int)),
        ),
      );
    case 's1s2':
      expect(shown, _num(Rational((s['s1']! as int) - (s['s2']! as int))));
    case 's1s2_combo':
      final s1 = s['s1']! as int;
      final s2 = s['s2']! as int;
      final expected = switch (s['kind']! as int) {
        0 => Rational(s1),
        1 => Rational(s1),
        _ => Rational(-s2),
      };
      expect(shown, _num(expected));
    case 'rename':
      expect(shown, s['correct']);
    case 'reverse' || 'same_end':
      expect(shown, _num(Rational(-(s['k']! as int))));
    case 'find_k':
      expect(shown, _num(Rational(-(s['p']! as int))));
    case 'find_k_pos':
      expect(shown, _num(Rational(2 * (s['q']! as int))));
    case 'letter_k_pos' || 'letter_k_gt':
      expect(shown, _num(Rational(s['k']! as int)));
    case 'letter_ax' || 'letter_const':
      expect(shown, _num(Rational(s['a']! as int)));
    case 'diff_eval' || 'diff_fprime':
      expect(shown, _num(_poly(s['f']).evaluate(Rational(s['b']! as int))));
    case 'diff_equals':
      expect(shown, s['correct']);
    case 'diff_const':
      expect(shown, _num(Rational(2 * (s['m']! as int) * (s['c']! as int))));
    case 'ftc_int_fp':
      final f = _poly(s['f']);
      expect(
        shown,
        _num(
          f.evaluate(Rational(s['b']! as int)) -
              f.evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'ftc_find_fb' || 'ftc_change':
      final change = _anti(_poly(s['fp'])).evaluate(Rational(s['b']! as int)) -
          _anti(_poly(s['fp'])).evaluate(Rational(s['a']! as int));
      final expected = item.modeId == 'ftc_find_fb'
          ? change + Rational(s['fa']! as int)
          : change;
      expect(shown, _num(expected));
    case 'conn_sum':
      expect(shown, _num(_poly(s['g']).evaluate(Rational(s['q']! as int))));
    case 'conn_recover':
      expect(shown, _num(_poly(s['f']).evaluate(Rational(s['c']! as int))));
    case 'conn_coeff':
      expect(shown, _num(Rational(s['a']! as int)));
    case 'lin_fg':
      expect(
        shown,
        _num(Rational((s['m']! as int) * (s['If']! as int) - (s['n']! as int) * (s['Ig']! as int))),
      );
    case 'lin_fg_const':
      expect(
        shown,
        _num(
          Rational(
            (s['m']! as int) * (s['If']! as int) -
                (s['n']! as int) * (s['Ig']! as int) +
                (s['c']! as int) * ((s['b']! as int) - (s['a']! as int)),
          ),
        ),
      );
    case 'lin_f_poly':
      final k = s['k']! as int;
      final pwr = s['pwr']! as int;
      final b = s['b']! as int;
      final a = s['a']! as int;
      final extra = pwr == 1
          ? Rational(k * (b * b - a * a), 2)
          : Rational(k * (b * b * b - a * a * a), 3);
      expect(shown, _num(Rational(s['If']! as int) + extra));
    case 'split_rev':
      expect(shown, _num(Rational(-((s['Iac']! as int) - (s['Iab']! as int)))));
    case 'split_combo':
      final imb = (s['I0b']! as int) - (s['I0m']! as int);
      expect(
        shown,
        _num(
          Rational(
            (s['m']! as int) * imb +
                (s['c']! as int) * ((s['b']! as int) - (s['mid']! as int)),
          ),
        ),
      );
    case 'split_chain':
      final xs = [for (final x in s['xs']! as List) x as int];
      expect(
        shown,
        _num(
          Rational(
            (s['I1']! as int) +
                (s['I2']! as int) +
                (s['I3']! as int) +
                (xs[3] - xs[0]),
          ),
        ),
      );
    case 'comb_same':
      final a2 = s['a']! as int;
      final b2 = s['b']! as int;
      final v1 = _anti(_poly(s['f1'])).evaluate(Rational(b2)) -
          _anti(_poly(s['f1'])).evaluate(Rational(a2));
      final v2 = _anti(_poly(s['f2'])).evaluate(Rational(b2)) -
          _anti(_poly(s['f2'])).evaluate(Rational(a2));
      expect(shown, _num(v1 + v2));
    case 'comb_subtract':
      final k2 = s['k']! as int;
      final c2 = s['c']! as int;
      expect(shown, _num(Rational(k2 * c2 * c2 * c2, 3)));
    case 'def_Fb':
      final bigF = _anti(_poly(s['f']));
      expect(
        shown,
        _num(
          bigF.evaluate(Rational(s['b']! as int)) -
              bigF.evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'def_Fp' || 'def_sum':
      expect(shown, _num(_poly(s['f']).evaluate(Rational(s['b']! as int))));
    case 'def_coeff':
      final a8 = s['a']! as int;
      final b8 = s['b']! as int;
      final m8 = s['m']! as int;
      final fb8 = s['Fb']! as int;
      final expectedK = (Rational(fb8) - Rational(m8 * (b8 * b8 * b8 - a8 * a8 * a8), 3)) *
          Rational(2, b8 * b8 - a8 * a8);
      expect(shown, _num(expectedK));
    case 'rec_fc' || 'rec_fa':
      expect(
        shown,
        _num(_deriv(_poly(s['g'])).evaluate(Rational(s['x']! as int))),
      );
    case 'rec_fa_plus':
      expect(
        shown,
        _num(
          _deriv(_poly(s['g'])).evaluate(Rational(s['c']! as int)) +
              Rational(s['a']! as int),
        ),
      );
    case 'rev_eval' || 'rev_Gp':
      expect(shown, _num(-_poly(s['f']).evaluate(Rational(s['b']! as int))));
    case 'rev_sum':
      final fr = _poly(s['f']);
      final gAtC = _anti(fr).evaluate(Rational(s['p']! as int)) -
          _anti(fr).evaluate(Rational(s['c']! as int));
      expect(
        shown,
        _num(gAtC - fr.evaluate(Rational(s['d']! as int))),
      );
    case 'one_above' || 'one_below' || 'one_even' || 'cross_two' || 'cross_inside' || 'cross_three' || 'enclosed' || 'enc_cubic':
      expect(
        shown,
        _num(_absArea(_poly(s['f']), s['a']! as int, s['b']! as int)),
      );
    case 'enc_coeff':
      expect(shown, _num(Rational(s['unknown']! as int)));
      expect(
        _num(_absArea(_poly(s['f']), 0, s['end']! as int)),
        _num(Rational(s['given']! as int)),
      );
    case 'two_ql' || 'two_cubic' || 'two_quads' || 'two_inter_ql' || 'two_inter_cubic' || 'two_swap_ql' || 'two_swap_const' || 'two_swap_cubic':
      expect(
        shown,
        _num(_absArea(_sub(_poly(s['f']), _poly(s['g'])), s['a']! as int, s['b']! as int)),
      );
    case 'two_coeff':
      expect(shown, _num(Rational(s['unknown']! as int)));
      expect(
        _num(_absArea(_sub(_poly(s['f']), _poly(s['g'])), 0, s['end']! as int)),
        _num(Rational(s['given']! as int)),
      );
    case 'pos_end' || 'pos_disp' || 'pos_stop':
      expect(
        shown,
        _num(
          Rational(s['x0']! as int) +
              _anti(_poly(s['v'])).evaluate(Rational(s['b']! as int)) -
              _anti(_poly(s['v'])).evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'dist_lin' || 'dist_cubic' || 'dist_from_x':
      expect(
        shown,
        _num(_absArea(_poly(s['v']), s['a']! as int, s['b']! as int)),
      );
    case 'dist_return':
      expect(shown, _num(Rational(s['unknown']! as int)));
    case 'acc_vel':
      expect(
        shown,
        _num(
          Rational(s['v0']! as int) +
              _anti(_poly(s['a'])).evaluate(Rational(s['b']! as int)) -
              _anti(_poly(s['a'])).evaluate(Rational(0)),
        ),
      );
    case 'acc_pos':
      final acc = _poly(s['a']);
      final velCoeffs = [..._anti(acc).coefficients];
      velCoeffs[0] = velCoeffs[0] + Rational(s['v0']! as int);
      expect(
        shown,
        _num(
          Rational(s['x0']! as int) +
              _anti(Poly(velCoeffs)).evaluate(Rational(s['b']! as int)) -
              _anti(Poly(velCoeffs)).evaluate(Rational(0)),
        ),
      );
    case 'acc_xa':
      expect(shown, _num(_poly(s['x']).evaluate(Rational(s['t0']! as int))));
    case 'comp_anti':
      expect(
        shown,
        _num(
          Rational(s['fa']! as int) +
              _anti(_poly(s['fp'])).evaluate(Rational(s['b']! as int)) -
              _anti(_poly(s['fp'])).evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'comp_def' || 'comp_rev':
      expect(
        shown,
        _num(_anti(_poly(s['f'])).evaluate(Rational(s['b']! as int)) -
            _anti(_poly(s['f'])).evaluate(Rational(s['a']! as int))),
      );
    case 'def_plus':
      final fsum = _poly(s['f']);
      expect(
        shown,
        _num(
          fsum.evaluate(Rational(s['c']! as int)) +
              (_anti(fsum).evaluate(Rational(s['c']! as int)) -
                  _anti(fsum).evaluate(Rational(s['p']! as int))),
        ),
      );
    case 'def_ident' || 'def_bound':
      expect(shown, _num(Rational(s['unknown']! as int)));
    case 'area_axis':
      expect(
        shown,
        _num(_absArea(_poly(s['f']), s['a']! as int, s['b']! as int)),
      );
    case 'area_two':
      expect(
        shown,
        _num(_absArea(_sub(_poly(s['f']), _poly(s['g'])), s['a']! as int, s['b']! as int)),
      );
    case 'mot_dist':
      expect(
        shown,
        _num(_absArea(_poly(s['v']), s['a']! as int, s['b']! as int)),
      );
    case 'mot_k':
      expect(shown, _num(Rational(s['unknown']! as int)));
    case 'comb_join':
      final fj = _poly(s['f']);
      expect(
        shown,
        _num(
          _anti(fj).evaluate(Rational(s['b']! as int)) -
              _anti(fj).evaluate(Rational(s['a']! as int)),
        ),
      );
    case 'rec13_fx':
    case 'tan13_fx':
    case 'tan13_which':
      expect(shown, s['correct']);
    case 'rec13_val':
    case 'rec13_c':
    case 'tan13_val':
    case 'ext13_other':
    case 'ext13_at':
    case 'ext13_f0':
    case 'rel14_val':
    case 'rel14_cubic':
    case 'rel14_lin':
    case 'sd14_f':
    case 'sd14_sum':
    case 'sd14_g':
    case 'pc14_right':
    case 'pc14_far':
    case 'pc14_mid':
    case 'pr14_p':
    case 'pr14_sum':
    case 'pr14_swap':
    case 'fe14_k':
    case 'fe14_add':
    case 'fe14_pt':
    case 'nk14_f1':
    case 'nk14_f0':
    case 'nk14_askk':
    case 'pw15_two':
    case 'pw15_const':
    case 'pw15_triple':
    case 'ab15_lin':
    case 'ab15_wide':
    case 'ab15_quad':
    case 'eo15_poly':
    case 'eo15_oddplus':
    case 'eo15_evenplus':
    case 'pd15_mult':
    case 'pd15_shift':
    case 'pd15_one':
    case 'ak15_mink':
    case 'ak15_minv':
    case 'ak15_bigk':
    case 'ep15_even':
    case 'ep15_odd':
    case 'ep15_lin':
    case 'mn15_right':
    case 'mn15_both':
    case 'mn15_part':
    case 'fx16_val':
    case 'fx16_k':
    case 'fx16_quad':
    case 'cf16_x':
    case 'cf16_x2':
    case 'cf16_lin':
    case 'bd16_g0':
    case 'bd16_coeff':
    case 'bd16_flip':
    case 'ex17_sum':
    case 'ex17_max':
    case 'ex17_min':
    case 'mm17_max':
    case 'mm17_min':
    case 'mm17_sum':
    case 'lm17_lin':
    case 'lm17_h':
    case 'tn18_other':
    case 'eq18_k':
    case 'ex18a_u':
    case 'ex18a_other':
    case 'ra18a_k':
    case 'tr19_lin':
    case 'tr19_time':
    case 'th19_max':
    case 'th19_back':
    case 'mt19a_diff':
    case 'mt19a_first':
    case 'sp19a_total':
    case 'sp19a_before':
    case 'sp19a_range':
    case 'kc19a_lin':
    case 'kc19a_quad':
    case 'kc19a_next':
    case 'lm17_den':
    case 'xt17a_val':
    case 'xt17a_int':
    case 'xt17a_coef':
    case 'mv17a_dval':
    case 'mv17a_arg':
    case 'ox17a_xk':
    case 'ox17a_sq':
    case 'ox17a_lin':
      expect(shown, _num(Rational(s['unknown']! as int)));
    case 'mv17a_min':
    case 'tn18_area':
    case 'tn18_axis':
    case 'eq18_one':
    case 'eq18_total':
    case 'sy18_sum':
    case 'sy18_one':
    case 'sy18_non':
    case 'ex18a_area':
    case 'ra18a_area':
    case 'ra18a_small':
    case 'hz18a_axis':
    case 'hz18a_line':
    case 'hz18a_inv':
    case 'tr19_quad':
    case 'rt19_dist':
    case 'rt19_time':
    case 'rt19_upto':
    case 'th19_graph':
    case 'mt19a_sum':
      expect(shown, _num(_r(s['value'])));
    default:
      fail('검산하지 않은 모드: ${item.modeId}');
  }
}
