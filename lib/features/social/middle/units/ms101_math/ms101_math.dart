/// 중사1-01 내가 사는 세계 — 수학학습소 흐름
/// (2차시: 지구본과 세계 지도 · 위도와 기후 · 경도와 시차(심화) / 우리나라의 위치와 영역 · 행정 구역과 지리 정보 · 연결된 세계 + 최종정리).
///
/// 원고: ms101_sources.g.dart (batch/content/ms101/*.md 에서 생성). 그림: ms101_figures.dart. 인과 장치: ms101_devices.dart.
/// 2022 개정 [9사(지리)01-01] 위치와 자연 · 인문환경으로 지역 특성 추론, [01-02] 공간적 상호 작용,
/// [07-01] 우리 국토의 위치와 영역(지정학 · 지경학), [07-02] 행정 구역 · 주요 도시 · 장소감, [07-03] 지리 정보로 지역 문제 시각화를 다룬다.
/// 시차 계산 · 날짜 변경선 · 서머타임(2015 이전 내용), 지도 도법 비교, 배타적 경제 수역은 「심화과정」으로 둔다(지우지 않음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart'
    show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_branch.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms101_figures.dart';
import 'ms101_quiz.g.dart';
import 'ms101_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms101Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs101Figures();
  registerMidSocUnitBranches(kMs101Branches, ms101Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms101Plan(kMs101Lesson1);
ElemLessonPlan _l2() => ms101Plan(kMs101Lesson2);
ElemLessonPlan _l3() => ms101Plan(kMs101Lesson3);
ElemLessonPlan _l4() => ms101Plan(kMs101Lesson4);
ElemLessonPlan _s1() => ms101Plan(kMs101Solve1);
ElemLessonPlan _s2() => ms101Plan(kMs101Solve2);
ElemLessonPlan _wrap() => ms101Plan(kMs101Wrap);

/// 어려운 문제 ① 서울과 뉴욕의 시차(심화과정: 경도 차이 → 시간 차이 → 동서 + 「런던을 거쳐 두 번 나누어 구하기」 다른 방법).
final _tpTime = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '서울(동경 135°)이 1월 1일 오전 10시일 때, 뉴욕(서경 75°)은 몇 월 며칠 몇 시일까요?',
    answer: '12월 31일 오후 8시',
    explanation:
        '경도 차이는 135° + 75° = 210°이고, 210 ÷ 15 = 14시간이에요. 뉴욕은 서쪽이라 14시간 늦어서, 1월 1일 오전 10시에서 14시간을 빼면 12월 31일 오후 8시예요.',
    figure: ElemExternalFigure('wd_clock', caption: '서울과 뉴욕의 표준 경선'),
  ),
  guide: ElemTwoPass(
    kind: '시차(심화과정) · 경도 차이 → 시간 차이 → 동서',
    asked: '서울이 어느 날 몇 시일 때 뉴욕은 몇 월 며칠 몇 시인지, 날짜까지 물어요.',
    data: '「동경」과 「서경」이 함께 나와요. 본초자오선을 사이에 두고 반대쪽이라는 점과, 날짜가 바뀔 수 있다는 점을 조심해요.',
    firstMove:
        '먼저 두 도시의 경도 차이를 구해요. 다음에 15로 나누어 시간 차이를 구하고, 마지막에 뉴욕이 동쪽인지 서쪽인지 보고 더하거나 빼요.',
    figure: ElemExternalFigure('wd_clock', caption: '먼저 경도 차이부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 서울과 뉴욕의 경도 차이는 몇 도인가요?',
        explain:
            '먼저 경도 차이를 구해요. 서울은 동경 135도, 뉴욕은 서경 75도라 본초자오선을 사이에 두고 반대편이에요. 그래서 135와 75를 더해 210도예요.',
        choices: ['210°', '60°', '135°'],
        answer: 0,
        ifRight: '맞아요. 동경과 서경은 본초자오선을 사이에 두고 반대쪽이라 135 + 75 = 210°예요.',
        ifWrong: '그림에서 서울에서 런던까지, 런던에서 뉴욕까지를 따로 재어 더해 봐요.',
        board: '경도 차이: 135 + 75 = 210°',
      ),
      ElemTwoPassStep(
        ask: '둘째, 시간 차이는 몇 시간인가요?',
        explain:
            '다음은 시간 차이예요. 지구는 1시간에 15도씩 도니까 210을 15로 나누면 14예요. 두 도시는 14시간 차이가 나요.',
        choices: ['14시간', '21시간', '9시간'],
        answer: 0,
        ifRight: '맞아요. 15°마다 1시간이니 210 ÷ 15 = 14시간이에요.',
        ifWrong: '경도 15°마다 1시간이에요. 210을 15로 나누어 봐요.',
        board: '시간 차이: 210 ÷ 15 = 14시간',
      ),
      ElemTwoPassStep(
        ask: '셋째, 뉴욕은 서울보다 서쪽이에요. 1월 1일 오전 10시에서 어떻게 하나요?',
        explain:
            '마지막으로 방향을 따져요. 뉴욕은 서울보다 서쪽이라 시각이 늦어요. 1월 1일 오전 10시에서 14시간을 빼면 12월 31일 오후 8시예요.',
        choices: [
          '14시간을 빼서 12월 31일 오후 8시',
          '14시간을 더해서 1월 2일 오전 0시',
          '그대로 1월 1일 오전 10시',
        ],
        answer: 0,
        ifRight:
            '맞아요. 서쪽은 시각이 늦으니 빼요. 오전 10시에서 10시간 빼면 1월 1일 0시, 4시간 더 빼면 12월 31일 오후 8시라서 답은 「12월 31일 오후 8시」예요.',
        ifWrong: '서쪽은 해를 늦게 맞아 시각이 늦어요. 더할까요, 뺄까요?',
        board: '서쪽 → 빼기: 1월 1일 오전 10시 − 14시간 = 12월 31일 오후 8시',
      ),
    ],
    handoff:
        '다른 방법도 있어요. 런던을 거쳐 두 번 나누어 구해 봐요. 서울보다 9시간 늦은 런던은 1월 1일 오전 1시, 런던보다 5시간 늦은 뉴욕은 12월 31일 오후 8시예요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 지리 정보로 병원 자리 고르기(조건 하나씩 → 겹치기 → 남은 곳 + 「먼저 안 되는 곳을 지우기」 다른 방법).
final _tpGis = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '새 병원을 지으려고 해요. 인구가 많고, 큰길에서 가깝고, 홍수 위험이 낮은 곳이어야 해요. 세 지도를 겹쳤을 때 가장 알맞은 곳은?',
    answer: 'E 지역',
    explanation:
        '인구가 많은 곳은 B, D, E, F예요. 그 가운데 큰길에서 가까운 곳은 E, F예요. 그 가운데 홍수 위험이 낮은 곳은 E뿐이에요.',
    figure: ElemExternalFigure('wd_layers', caption: '세 가지 지리 정보'),
  ),
  guide: ElemTwoPass(
    kind: '지리 정보 겹치기 · 조건 하나씩 → 겹치기 → 남은 곳',
    asked: '세 조건을 모두 만족하는 병원 자리를 물어요.',
    data:
        '조건이 세 개이고, 지도도 세 장이에요. 「인구가 많고」, 「큰길에서 가깝고」, 「홍수 위험이 낮은」을 하나도 빠뜨리지 않아야 해요.',
    firstMove:
        '먼저 첫째 지도에서 알맞은 칸을 적어요. 다음에 둘째 지도와 겹쳐 남은 칸을 줄이고, 마지막에 셋째 지도와 겹쳐요.',
    figure: ElemExternalFigure('wd_layers', caption: '첫째 지도부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 인구가 많은 곳은 어디인가요?',
        explain: '먼저 첫째 지도에서 인구가 많은 곳을 적어요. B, D, E, F 네 곳이에요.',
        choices: ['B · D · E · F', 'E · F · H', 'A · B · D · E · G'],
        answer: 0,
        ifRight: '맞아요. 첫째 지도에서 색칠된 칸은 B, D, E, F예요.',
        ifWrong: '세 지도 가운데 「인구가 많은 곳」이라고 적힌 왼쪽 지도를 봐요.',
        board: '인구가 많은 곳: B · D · E · F',
      ),
      ElemTwoPassStep(
        ask: '둘째, 그 가운데 큰길에서 가까운 곳은?',
        explain: '다음에 둘째 지도와 겹쳐요. 네 곳 가운데 큰길에서 가까운 곳은 E와 F만 남아요.',
        choices: ['E · F', 'B · D', 'H'],
        answer: 0,
        ifRight: '맞아요. 둘째 지도의 E, F, H 가운데 첫째 조건에도 들어 있는 것은 E, F예요.',
        ifWrong: '둘째 지도의 색칠된 칸(E, F, H) 가운데 B, D, E, F에도 있는 것만 남겨요.',
        board: '겹친 곳: E · F',
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 가운데 홍수 위험이 낮은 곳은?',
        explain:
            '마지막으로 셋째 지도와 겹쳐요. E와 F 가운데 홍수 위험이 낮은 곳은 E뿐이에요. 그래서 병원 자리는 E 지역이에요.',
        choices: ['E', 'F', '없다'],
        answer: 0,
        ifRight: '맞아요. 셋째 지도에 E는 칠해져 있고 F는 비어 있어요. 그래서 답은 「E 지역」이에요.',
        ifWrong: '셋째 지도에서 E와 F 칸을 하나씩 봐요. 어느 칸이 칠해져 있나요?',
        board: '모두 겹친 곳: E',
      ),
    ],
    handoff:
        '다른 방법도 있어요. 거꾸로 안 되는 곳부터 지워 봐요. 인구가 적은 A, C, G, H, I를 지우고, 큰길에서 먼 B, D를 지우고, 홍수 위험이 높은 F를 지우면 E만 남아요. 두 방법의 답이 같은지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route =
    '1차시 위도와 기후 · 경도와 시차 → 2차시 우리나라의 위치와 영역 · 지리 정보와 연결 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:wd_*` 그림이 비지 않게.
final MidSocMathStyle ms101MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs101Figures();
  return MidSocMathStyle(
    prereq: kMs101Prereq == null ? null : () => ms101Plan(kMs101Prereq!),
    unitId: 'ms1-01',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz(
      [
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ①',
          title: '지구본과 세계 지도, 위도와 기후',
          sub: '햇빛 비추기 · 계절이 반대인 까닭',
          icon: Icons.public_rounded,
          lesson: _l1,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '1차시',
          label: '개념 ②',
          title: '경도와 시차',
          sub: '지구 돌리기 · 시차 계산은 심화과정',
          icon: Icons.schedule_rounded,
          lesson: _l2,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '1차시',
          label: '문제 ①',
          title: '서울과 뉴욕의 시차(심화)',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.flight_rounded,
          twoPass: _tpTime,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ③',
          title: '우리나라의 위치와 영역',
          sub: '지정학 · 지경학 · 영토 · 영해 · 영공 · 독도',
          icon: Icons.flag_rounded,
          lesson: _l3,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.concept,
          session: '2차시',
          label: '개념 ④',
          title: '행정 구역과 지리 정보, 연결된 세계',
          sub: '17개 시 · 도 · 장소감 · 지도 겹치기',
          icon: Icons.layers_rounded,
          lesson: _l4,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.problem,
          session: '2차시',
          label: '문제 ②',
          title: '지리 정보로 병원 자리 고르기',
          sub: '두 번 풀이 → 직접 풀기',
          icon: Icons.local_hospital_rounded,
          twoPass: _tpGis,
        ),
        MidSocMathNode(
          kind: MidSocMathKind.wrap,
          session: '정리',
          label: '최종정리',
          title: '위치에서 기후와 연결까지',
          sub: '연관관계 · 나의 실천',
          icon: Icons.hub_rounded,
          lesson: _wrap,
        ),
      ],
      () => kMs101QuizBank,
      practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'},
    ),
  );
}

/// 원고 전체(시험 · Word 용).
const ms101Sources = {
  'lesson1': kMs101Lesson1,
  'lesson2': kMs101Lesson2,
  'solve1': kMs101Solve1,
  'lesson3': kMs101Lesson3,
  'lesson4': kMs101Lesson4,
  'solve2': kMs101Solve2,
  'wrap': kMs101Wrap,
};
