/// 중사1-06 자연재해와 인간 생활 — 수학학습소 흐름(2차시: 우리나라 재해 달력 · 여름 재해 / 겨울 · 봄 재해 · 지진과 대비 + 최종정리).
///
/// 원고: ms106_sources.g.dart (content/*.md 에서 생성). 그림: ms106_figures.dart. 인과 장치: ms106_devices.dart.
/// 2022 개정 [9사(지리)08-03] 우리나라 자연재해의 지리적 특성 · 피해를 줄이는 노력 · 일상 속 대처,
/// [9사(지리)08-02] 기후 변화와 지역의 대응을 함께 다룬다. 2015 구조의 세계 재해(판의 경계 · 불의 고리 · 허리케인 · 사이클론)는
/// 지우지 않고 「보충 심화과정」 쪽으로 남겼다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms106_figures.dart';
import 'ms106_quiz.g.dart';
import 'ms106_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms106Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs106Figures();
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms106Plan(kMs106Lesson1);
ElemLessonPlan _l2() => ms106Plan(kMs106Lesson2);
ElemLessonPlan _l3() => ms106Plan(kMs106Lesson3);
ElemLessonPlan _l4() => ms106Plan(kMs106Lesson4);
ElemLessonPlan _s1() => ms106Plan(kMs106Solve1);
ElemLessonPlan _s2() => ms106Plan(kMs106Solve2);
ElemLessonPlan _wrap() => ms106Plan(kMs106Wrap);

/// 어려운 문제 ① 호우 경보가 울린 밤(위험 → 까닭 → 행동 + 위험한 곳부터 지우는 다른 방법).
final _tpFlood = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '장마철 밤, 「호우 경보」 재난 문자를 받았어요. 동네에는 하천 둔치 주차장과 지하 차도가 있어요. 가장 알맞은 행동은 무엇일까요?',
    answer: '하천과 지하 공간을 피해 높은 실내에서 재난 방송을 듣는다',
    explanation: '집중 호우 때는 낮은 곳에 물이 가장 먼저, 가장 빨리 모여요. 둔치와 지하 차도를 피하고 높은 실내에서 정보를 확인해요.',
    figure: ElemExternalFigure('dz_map', args: ['flood'], caption: '호우 경보 · 하천 둔치 · 지하 차도'),
  ),
  guide: ElemTwoPass(
    kind: '재해 상황 판단 · 위험 → 까닭 → 행동',
    asked: '호우 경보가 내린 밤, 가장 안전한 행동을 물어요.',
    data: '「호우 경보」(짧은 시간 많은 비), 그리고 동네의 「하천 둔치」와 「지하 차도」라는 곳 이름이 중요해요.',
    firstMove: '행동부터 고르지 말고, 먼저 「지금 위험은 무엇인지」를 찾아요. 그다음 「왜 그곳이 위험한지」, 마지막에 행동을 골라요.',
    figure: ElemExternalFigure('dz_map', args: ['flood'], caption: '높은 곳 · 둔치 · 지하 차도의 높이를 비교해요'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 호우 경보가 알려 주는 「지금 위험」은 무엇일까요?',
        choices: ['짧은 시간에 많은 비로 물이 빠르게 불어남', '땅이 크게 흔들림', '모래 먼지가 날아옴'],
        answer: 0,
        ifRight: '맞아요. 호우는 짧은 시간에 쏟아지는 많은 비예요. 물이 빠르게 불어나는 것이 위험이에요.',
        ifWrong: '「호우」는 많은 비라는 뜻이에요. 비가 많이 오면 무엇이 빨리 늘어날까요?',
        board: '위험: 물이 빠르게 불어남',
      ),
      ElemTwoPassStep(
        ask: '둘째, 둔치 주차장과 지하 차도가 특히 위험한 까닭은?',
        choices: ['동네에서 가장 낮아 물이 먼저 모이고 빠져나오기 어려워서', '사람이 많이 다녀서', '불이 나기 쉬워서'],
        answer: 0,
        ifRight: '맞아요. 물은 낮은 곳으로 모여요. 둔치와 지하 차도는 가장 낮아서 순식간에 잠겨요.',
        ifWrong: '그림에서 두 곳의 높이를 집과 비교해 봐요. 물은 어디로 모일까요?',
        board: '까닭: 가장 낮은 곳 → 먼저 잠김',
        figure: ElemExternalFigure('dz_map', args: ['flood'], caption: '물은 낮은 곳으로 모여요'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그럼 어떻게 해야 할까요?',
        choices: ['낮은 곳을 피해 높은 실내에서 재난 방송을 듣는다', '차를 빼러 둔치로 간다', '지하 차도로 빨리 지나간다'],
        answer: 0,
        ifRight: '맞아요. 위험한 낮은 곳을 피하고, 안전한 곳에서 정보를 들으며 기다려요.',
        ifWrong: '방금 찾은 까닭을 거꾸로 생각해요. 낮은 곳이 위험하면 어디로 가야 할까요?',
        board: '행동: 높은 실내 · 재난 방송 확인',
      ),
    ],
    handoff: '다른 방법도 있어요. 보기마다 「낮은 곳 · 물가 · 지하」가 들어 있으면 먼저 지워 보세요. 남는 보기가 답이에요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 바닷가에 내린 폭설(바람이 온 곳 → 지나온 곳 → 처음 닿은 곳 + 두 지역 비교라는 다른 방법).
final _tpSnow = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '찬 북서 계절풍이 강하게 분 날, 호남 서해안과 울릉도에 많은 눈이 내렸어요. 바닷가에 눈이 많이 내린 까닭은 무엇일까요?',
    answer: '찬 공기가 바다를 건너며 수증기를 얻어 눈구름이 되었기 때문',
    explanation: '메마른 찬 공기가 상대적으로 따뜻한 바다 위를 지나며 수증기를 얻고, 바다를 건너 처음 닿는 해안에 눈을 뿌려요.',
    figure: ElemExternalFigure('dz_snow', args: ['1'], caption: '찬 북서 계절풍'),
  ),
  guide: ElemTwoPass(
    kind: '지역 재해의 까닭 · 바람의 길 따라가기',
    asked: '서해안과 울릉도라는 바닷가에 눈이 많이 내린 까닭을 물어요.',
    data: '「찬 북서 계절풍」(바람이 온 곳), 그리고 눈이 내린 곳이 모두 「바닷가」라는 점이 중요해요.',
    firstMove: '바람의 길을 세 칸으로 따라가요. ① 어디서 온 바람인지, ② 오는 길에 무엇을 지났는지, ③ 처음 닿은 곳이 어디인지예요.',
    figure: ElemExternalFigure('dz_snow', args: ['1'], caption: '바람이 온 곳부터 따라가요'),
    steps: [
      ElemTwoPassStep(
        ask: '① 북서 계절풍은 어디서 온 공기일까요?',
        choices: ['시베리아의 메마르고 찬 공기', '열대 바다의 덥고 습한 공기', '사막의 뜨거운 공기'],
        answer: 0,
        ifRight: '맞아요. 대륙 북쪽의 찬 공기예요. 그런데 메말라 있어서 그대로는 눈을 많이 만들지 못해요.',
        ifWrong: '「북서」쪽에 무엇이 있는지 지도에서 찾아봐요. 겨울에 찬 공기가 커지는 곳이에요.',
        board: '시베리아 찬 공기(메마름)',
      ),
      ElemTwoPassStep(
        ask: '② 그 공기가 우리나라로 오는 길에 지나는 곳과, 그때 얻는 것은?',
        choices: ['서해 바다 · 수증기', '높은 산맥 · 모래 먼지', '사막 · 열'],
        answer: 0,
        ifRight: '맞아요. 상대적으로 따뜻한 바다 위를 지나며 수증기를 얻어 눈구름이 돼요. 눈의 재료가 생긴 거예요.',
        ifWrong: '눈을 만들려면 물, 곧 수증기가 필요해요. 오는 길에 물이 있는 곳을 찾아봐요.',
        board: '서해를 건너며 수증기 → 눈구름',
        figure: ElemExternalFigure('dz_snow', args: ['3'], caption: '바다를 건너며 눈구름이 생겨요'),
      ),
      ElemTwoPassStep(
        ask: '③ 눈구름이 많은 눈을 뿌리는 곳은 어디일까요?',
        choices: ['바다를 건너 처음 닿는 해안', '가장 먼 동쪽 끝 내륙', '바다 한가운데'],
        answer: 0,
        ifRight: '맞아요. 서해를 건너 처음 닿는 곳이 호남 서해안이에요. 동해를 건넌 바람이 처음 닿는 섬이 울릉도예요.',
        ifWrong: '눈구름은 바다를 건너자마자 땅에 닿을 때 눈을 쏟아요. 가장 먼저 닿는 곳을 찾아봐요.',
        board: '처음 닿는 해안 → 폭설',
        figure: ElemExternalFigure('dz_snow', args: ['4'], caption: '호남 서해안 · 울릉도 폭설'),
      ),
    ],
    handoff: '다른 방법으로 보면, 두 지역을 나란히 비교해도 돼요. 같은 북서풍을 맞아도 바다를 건너지 않은 서울은 눈이 적어요. 「바다를 건넜는가」 하나가 차이를 만든다는 것을 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 재해 달력 · 여름 재해 → 2차시 겨울 · 봄 재해 · 지진과 대비 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:dz_*` 그림이 비지 않게.
final MidSocMathStyle ms106MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs106Figures();
  return MidSocMathStyle(
    unitId: 'ms1-06',
    course: 1,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '자연재해와 우리나라 재해 달력', sub: '두 갈래 · 계절 따라 오는 재해', icon: Icons.calendar_month_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '여름 재해: 홍수 · 태풍 · 폭염', sub: '비 내리기 · 태풍 따라가기', icon: Icons.thunderstorm_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '호우 경보가 울린 밤', sub: '두 번 풀이 → 직접 풀기', icon: Icons.warning_amber_rounded, twoPass: _tpFlood),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '겨울 · 봄 재해: 한파 · 폭설 · 황사 · 가뭄', sub: '바람의 길 · 바람 불기', icon: Icons.ac_unit_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '지진 · 지진 해일과 피해를 줄이는 노력', sub: '대피 방향 대비 · 대비 스위치', icon: Icons.health_and_safety_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '바닷가에 내린 폭설', sub: '두 번 풀이 → 직접 풀기', icon: Icons.air_rounded, twoPass: _tpSnow),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '계절과 재해, 그리고 우리의 대비', sub: '연관관계 · 기후 변화 · 우리의 역할', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs106QuizBank, practiceAfter: const {}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms106Sources = {'lesson1': kMs106Lesson1, 'lesson2': kMs106Lesson2, 'solve1': kMs106Solve1, 'lesson3': kMs106Lesson3, 'lesson4': kMs106Lesson4, 'solve2': kMs106Solve2, 'wrap': kMs106Wrap};
