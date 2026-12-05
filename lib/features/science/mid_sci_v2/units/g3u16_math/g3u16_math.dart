/// 중과 (16) 화학 반응의 규칙성 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u16_sources.g.dart (content/g3u16_*.md 에서 생성). 진입 O/X: g3u16_prereq.g.dart. 그림: g3u16_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u16_figures.dart';
import 'g3u16_prereq.g.dart';
import 'g3u16_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u16_steel', topic: '강철솜이 타면 왜 무거워질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u16Plan(kG3u16BranchSteel)));
  midSciRegisterBranch(MidSciBranch(id: 'u16_vol', topic: '질량비와 부피비는 왜 다를까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u16Plan(kG3u16BranchVol)));
  midSciRegisterBranch(MidSciBranch(id: 'u16_hand', topic: '손난로는 왜 따뜻해질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u16Plan(kG3u16BranchHand)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u16Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u16Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u16Plan(kG3u16Lesson1);
ElemLessonPlan _lesson2() => g3u16Plan(kG3u16Lesson2);
ElemLessonPlan _lesson3() => g3u16Plan(kG3u16Lesson3);
ElemLessonPlan _lesson4() => g3u16Plan(kG3u16Lesson4);
ElemLessonPlan _wrap() => g3u16Plan(kG3u16Wrap);

final g3u16MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u16Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u16Prereq,
    route: '화학 반응과 질량 보존 → 일정 성분비 법칙 → 기체 반응 법칙 → 화학 반응과 열에너지',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '화학 반응과 질량 보존', sub: '개념 · 갈림 · 빠른 확인', hint: '물리 변화 · 화학 변화 · 질량 보존', icon: Icons.balance_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '일정 성분비 법칙', sub: '개념 · 갈림 · 빠른 확인', hint: '구리 · 마그네슘 · 물의 질량비', icon: Icons.scale_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '구리의 산화와 일정 성분비', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 구리 : 산소 = 4 : 1', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '마그네슘의 연소 그래프', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 질량 보존과 성분비', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '기체 반응 법칙', sub: '개념 · 갈림 · 빠른 확인', hint: '부피비 · 화학 반응식 · 분자 수', icon: Icons.bubble_chart_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '화학 반응과 열에너지', sub: '개념 · 갈림 · 빠른 확인', hint: '발열 반응 · 흡열 반응', icon: Icons.local_fire_department_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '기체 반응의 부피비', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 수소 : 산소 : 수증기', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '기체 반응 실험실', sub: '조작 놀이 + 맛보기', hint: '수소와 산소의 부피를 바꿔 수증기 부피 구하기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '화학 반응의 규칙을 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u16Branches].
const g3u16Sources = {
  'lesson1': kG3u16Lesson1,
  'lesson2': kG3u16Lesson2,
  'lesson3': kG3u16Lesson3,
  'lesson4': kG3u16Lesson4,
  'wrap': kG3u16Wrap,
};

const g3u16Branches = {
  'u16_steel': kG3u16BranchSteel,
  'u16_vol': kG3u16BranchVol,
  'u16_hand': kG3u16BranchHand,
};
