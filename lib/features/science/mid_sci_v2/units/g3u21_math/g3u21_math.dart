/// 중과 (21) 생식과 유전 — 수학학습소 흐름(4차시: 세포 분열이 필요한 까닭 · 염색체 / 체세포 분열 · 생식세포 분열 · 발생 / 멘델 / 사람의 유전).
///
/// 원고: g3u21_sources.g.dart (content/g3u21_*.md 에서 생성). 그림: g3u21_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart'
    show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u21_figures.dart';
import 'g3u21_prereq.g.dart';
import 'g3u21_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u21_ear', topic: '귓불 모양이 다양한 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u21Plan(kG3u21BranchEar)));
  midSciRegisterBranch(MidSciBranch(id: 'u21_pair', topic: '상동 염색체와 염색 분체', backLabel: '원래 흐름으로', plan: () => g3u21Plan(kG3u21BranchPair)));
  midSciRegisterBranch(MidSciBranch(id: 'u21_coin', topic: '왜 1 : 2 : 1일까요', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u21Plan(kG3u21BranchCoin)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g3u21Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSciG3u21Figures();
  _registerBranches();
  return ElemConceptMarkdown.parseDocument(raw).single.plan!;
});

ElemLessonPlan _l1() => g3u21Plan(kG3u21Lesson1);
ElemLessonPlan _l2() => g3u21Plan(kG3u21Lesson2);
ElemLessonPlan _l3() => g3u21Plan(kG3u21Lesson3);
ElemLessonPlan _l4() => g3u21Plan(kG3u21Lesson4);
ElemLessonPlan _wrap() => g3u21Plan(kG3u21Wrap);
ElemLessonPlan _s1() => g3u21Plan(kG3u21Solve1);
ElemLessonPlan _s2() => g3u21Plan(kG3u21Solve2);

/// 어려운 문제 ① 발생 · 난할을 거친 세포 하나의 염색체 수(두 번 풀이 + 세포 수와 따로 세기로 비교).
final _tpCleave = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '사람의 체세포에는 염색체가 46개 있어요. 정자와 난자가 수정해 생긴 수정란이 난할을 4번 했을 때, 세포 하나에 들어 있는 염색체는 몇 개일까요?',
    answer: '46',
    explanation: '정자 23개 + 난자 23개 = 수정란 46개이고, 난할은 체세포 분열이라 세포가 16개가 되어도 세포 하나는 46개 그대로예요.',
    figure: ElemExternalFigure(
      'u21_cleave',
      args: ['4', 'q'],
      caption: '수정란이 난할을 4번 · 세포 하나의 염색체는?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '발생 · 난할과 염색체 수',
    asked: '난할을 4번 한 뒤 세포 하나에 들어 있는 염색체 수를 물어요. 세포 수를 묻는 게 아니에요.',
    data:
        '체세포 염색체 46개, 수정란, 난할 4번이 중요해요. 「세포 하나에 들어 있는」이라는 말에서 세포 수가 아니라 한 세포 안의 염색체를 묻는다는 것을 읽어요.',
    firstMove: '수정란이 어디서 왔는지부터 거슬러 가요. 정자와 난자의 염색체 수를 먼저 구하고, 난할이 어떤 분열인지 정해요.',
    figure: ElemExternalFigure(
      'u21_fert',
      caption: '정자 + 난자 → 수정란 → 난할',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '정자와 난자 하나에 들어 있는 염색체는 각각 몇 개일까요?',
        choices: ['46개', '23개', '92개'],
        answer: 1,
        ifRight: '맞아요. 생식세포 분열로 절반이 되어 23개씩이에요.',
        ifWrong: '정자와 난자는 생식세포 분열로 만들어져요. 염색체 수가 어떻게 될까요?',
        board: '생식세포 = 46 ÷ 2 = 23개',
        explain: '정자와 난자는 생식세포 분열로 만들어져 염색체 수가 체세포의 절반이에요. 그래서 46 ÷ 2 = 23개씩 들어 있어요.',
      ),
      ElemTwoPassStep(
        ask: '그럼 수정란의 염색체는 몇 개일까요?',
        choices: ['23개', '46개', '92개'],
        answer: 1,
        ifRight: '맞아요. 23 + 23 = 46개로 부모와 같은 수가 돼요.',
        ifWrong: '정자와 난자의 핵이 합쳐져요. 두 수를 더해 봐요.',
        board: '수정란 = 23 + 23 = 46개',
        explain: '수정하면 정자와 난자의 핵이 합쳐지니 수정란의 염색체는 23 + 23 = 46개예요. 부모의 체세포와 같은 수로 돌아와요.',
      ),
      ElemTwoPassStep(
        ask: '난할은 어떤 분열이고, 세포 하나의 염색체 수는 어떻게 될까요?',
        choices: ['체세포 분열 · 그대로', '생식세포 분열 · 절반', '체세포 분열 · 2배'],
        answer: 0,
        ifRight: '맞아요. 난할은 수정란의 체세포 분열이라 세포 수만 2배씩 늘고, 세포 하나의 염색체 수는 그대로예요.',
        ifWrong: '난할에서 2배가 되는 것은 세포 수예요. 체세포 분열에서 염색체 수는 어떻게 될까요?',
        board: '난할 = 체세포 분열 → 염색체 수 그대로',
        explain: '난할은 수정란이 하는 체세포 분열이에요. 세포 수는 1 → 2 → 4 → 8 → 16개로 2배씩 늘지만, 세포 하나의 염색체 수는 46개 그대로예요.',
        figure: ElemExternalFigure(
          'u21_cleave',
          args: ['4', 'q'],
          caption: '세포 수는 1 → 2 → 4 → 8 → 16개',
        ),
      ),
    ],
    handoff:
        '다른 방법으로도 확인해 봐요. 세포 수(2 → 4 → 8 → 16개)와 세포 하나의 염색체 수는 따로 세요. 16 × 46처럼 곱하면 배아 전체의 염색체 수가 되어 묻는 것과 달라요. 이제 직접 풀어 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 유전 · 잡종 2대 둥근 완두 가운데 Rr의 수(두 번 풀이 + 전체를 먼저 구하는 방법과 비교).
final _tpPea = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '잡종 1대(Rr)를 자가 수분했더니 잡종 2대에서 둥근 완두가 600개 나왔어요. 이 둥근 완두 가운데 유전자형이 Rr인 것은 이론상 몇 개일까요?',
    answer: '400',
    explanation: '둥근 완두는 RR 1칸 · Rr 2칸, 모두 3몫이라 한 몫은 600 ÷ 3 = 200개, Rr은 200 × 2 = 400개예요.',
    figure: ElemExternalFigure(
      'u21_punnett',
      args: ['Rr', 'Rr', 'round'],
      caption: 'Rr × Rr · 둥근 완두 600개 가운데 Rr은?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '유전 · 잡종 2대에서 일부만 세기',
    asked: '둥근 완두 600개 가운데 유전자형이 Rr인 것의 수를 물어요.',
    data: '잡종 1대 Rr의 자가 수분, 둥근 완두 600개가 중요해요. 600개는 잡종 2대 전체가 아니라 둥근 완두만의 수라는 것을 읽어요.',
    firstMove: '네 칸을 그려서 둥근 완두가 되는 칸을 먼저 세요. 그다음 그 칸들 가운데 Rr이 몇 칸인지 봐요.',
    figure: ElemExternalFigure(
      'u21_cross',
      args: ['Rr', 'Rr'],
      caption: 'Rr × Rr의 네 칸',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '네 칸 가운데 둥근 완두가 되는 칸은 몇 칸일까요?',
        choices: ['1칸', '3칸', '4칸'],
        answer: 1,
        ifRight: '맞아요. RR 1칸과 Rr 2칸, 모두 3칸이 둥근 완두예요.',
        ifWrong: 'R이 하나라도 있으면 둥근 모양이에요. RR과 Rr 칸을 모두 세어 봐요.',
        board: '둥근 = RR 1칸 + Rr 2칸 = 3칸',
        explain: 'Rr × Rr의 네 칸은 RR 1칸, Rr 2칸, rr 1칸이에요. R이 하나라도 있으면 둥근 모양이라 RR 1칸과 Rr 2칸, 모두 3칸이 둥근 완두예요.',
      ),
      ElemTwoPassStep(
        ask: '둥근 완두 600개를 3몫으로 나누면 한 몫은 몇 개일까요?',
        choices: ['150개', '200개', '300개'],
        answer: 1,
        ifRight: '맞아요. 600 ÷ 3 = 200개가 한 칸 몫이에요.',
        ifWrong: '600개는 둥근 완두만의 수라 4칸이 아니라 3칸으로 나눠요.',
        board: '한 몫 = 600 ÷ 3 = 200개',
        explain: '600개는 잡종 2대 전체가 아니라 둥근 완두만의 수예요. 그래서 4칸이 아니라 둥근 3칸으로 나눠요. 600 ÷ 3 = 200개가 한 칸 몫이에요.',
      ),
      ElemTwoPassStep(
        ask: 'Rr은 둥근 완두 3몫 가운데 몇 몫일까요?',
        choices: ['1몫', '2몫', '3몫'],
        answer: 1,
        ifRight: '맞아요. Rr은 2칸이라 2몫이에요. 곱셈은 직접 해 봐요.',
        ifWrong: '네 칸에서 Rr 칸을 세어 봐요.',
        board: 'Rr = 2몫',
        explain: '둥근 3칸 가운데 Rr은 2칸이라 2몫이에요. 200 × 2 = 400개가 Rr이에요.',
        figure: ElemExternalFigure(
          'u21_punnett',
          args: ['Rr', 'Rr', 'round'],
          caption: '굵은 칸 3칸이 둥근 완두',
        ),
      ),
    ],
    handoff:
        '다른 방법도 있어요. 둥근 600개가 전체의 4분의 3이니 전체는 800개이고, Rr은 전체의 절반이라 800 ÷ 2로 구해도 돼요. 두 방법의 답이 같은지 직접 풀어 확인해 봐요.',
  ),
  solve: _s2,
);

final g3u21MathStyle = _buildMathStyle();

/// 그림을 먼저 등록한 뒤 만든다(두 번 풀이 문제 칸을 개념 칸보다 먼저 열어도 그림이 보이게).
MathStyleSpec _buildMathStyle() {
  registerMidSciG3u21Figures();
  return MathStyleSpec(
  prereq: g3u21Prereq,
    wideChoices: true,
    route:
        '1차시 세포 분열이 필요한 까닭 · 염색체 → 2차시 체세포 분열 · 생식세포 분열 · 발생 → 3차시 멘델의 유전 원리 → 4차시 사람의 유전 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
    nodes: [
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념',
        title: '세포 분열이 필요한 까닭과 염색체',
        sub: '6쪽 · 직접 해 보기 1',
        hint: '세포 모형을 키워 표면적 ÷ 부피를 재 보고, 염색체 · DNA · 유전자와 상동 염색체를 구별해요.',
        icon: Icons.view_in_ar_rounded,
        lesson: _l1,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '1차시',
        label: '문제',
        title: '세포 크기와 표면적 ÷ 부피',
        sub: '자료 소통 → 변형 풀이',
        hint: '그래프에서 세포 모형의 표면적 ÷ 부피를 읽고 몇 배인지 비교해요.',
        icon: Icons.show_chart_rounded,
        step: 1,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '2차시',
        label: '개념',
        title: '체세포 분열 · 생식세포 분열 · 발생',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '두 분열을 직접 일으켜 염색체가 어떻게 나뉘는지 보고, 수정란의 난할을 단계별로 봐요.',
        icon: Icons.call_split_rounded,
        lesson: _l2,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '2차시',
        label: '문제 ①',
        title: '난할을 거친 세포의 염색체 수',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '호롱이와 두 번에 나눠 세포 수와 염색체 수를 구별하고, 난할 표 문제로 넓혀요.',
        icon: Icons.table_chart_rounded,
        step: 0,
        twoPass: _tpCleave,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '3차시',
        label: '개념',
        title: '멘델의 유전 원리',
        sub: '6쪽 · 직접 해 보기 1',
        hint: '유전 용어를 정리하고, 부모 유전자형을 바꿔 교배해 보며 우열의 원리와 분리의 법칙을 확인해요.',
        icon: Icons.grass_rounded,
        lesson: _l3,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ②',
        title: '잡종 2대 완두의 수',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '둥근 완두만 나눠 세는 방법과 전체를 먼저 구하는 방법을 비교하고, 막대그래프 문제로 넓혀요.',
        icon: Icons.bar_chart_rounded,
        step: 2,
        twoPass: _tpPea,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '4차시',
        label: '개념',
        title: '사람의 유전',
        sub: '6쪽 · 직접 해 보기 1',
        hint: '사람의 유전 연구 방법을 알고, 가계도를 따라가 우성 · 열성을 가린 뒤 적록 색맹의 유전을 봐요.',
        icon: Icons.family_restroom_rounded,
        lesson: _l4,
      ),
      MathNode(
        kind: MathNodeKind.play,
        session: '실험',
        label: '실험 · 심화',
        title: '세포 모형 실험 · 분열 분류 놀이 · 유전병 가계도',
        sub: '조작 놀이 + 생명과학 맛보기',
        hint: '세포 모형을 키워 보고 두 분열의 특징을 나눈 뒤, 고등 생명과학의 유전병 가계도를 살짝 맛봐요.',
        icon: Icons.sports_esports_rounded,
      ),
      MathNode(
        kind: MathNodeKind.wrap,
        session: '정리',
        label: '최종정리',
        title: '세포 분열에서 유전까지 이어 보기',
        sub: '연관관계 · 설계 · 첫 질문에 답하기',
        hint: '분열 · 수정 · 유전을 한 장으로 묶고 중1 세포 · 고등 생명과학과 이어요.',
        icon: Icons.hub_rounded,
        lesson: _wrap,
      ),
    ],
  );
}

/// 원고 전체(테스트 · Word 용).
const g3u21Sources = {
  'lesson1': kG3u21Lesson1,
  'lesson2': kG3u21Lesson2,
  'lesson3': kG3u21Lesson3,
  'lesson4': kG3u21Lesson4,
  'wrap': kG3u21Wrap,
  'solve1': kG3u21Solve1,
  'solve2': kG3u21Solve2,
  'branch_pair': kG3u21BranchPair,
  'branch_coin': kG3u21BranchCoin,
  'branch_ear': kG3u21BranchEar,
};
