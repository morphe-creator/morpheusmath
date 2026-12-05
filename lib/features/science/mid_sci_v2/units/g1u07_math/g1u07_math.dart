/// 중1 (7) 태양계 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g1u07_sources.g.dart (content/g1u07_*.md 에서 생성). 진입 O/X: g1u07_prereq.g.dart. 그림: g1u07_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u07_figures.dart';
import 'g1u07_prereq.g.dart';
import 'g1u07_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u7_spin', topic: '흑점으로 태양이 도는 것을 어떻게 알까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u07Plan(kG1u07BranchSpin)));
  midSciRegisterBranch(MidSciBranch(id: 'u7_season', topic: '계절마다 보이는 별자리가 다른 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u07Plan(kG1u07BranchSeason)));
  midSciRegisterBranch(MidSciBranch(id: 'u7_tilt', topic: '일식은 왜 매달 일어나지 않을까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u07Plan(kG1u07BranchTilt)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g1u07Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u07Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g1u07Plan(kG1u07Lesson1);
ElemLessonPlan _lesson2() => g1u07Plan(kG1u07Lesson2);
ElemLessonPlan _lesson3() => g1u07Plan(kG1u07Lesson3);
ElemLessonPlan _lesson4() => g1u07Plan(kG1u07Lesson4);
ElemLessonPlan _wrap() => g1u07Plan(kG1u07Wrap);

final g1u07MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG1u07Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g1u07Prereq,
    route: '태양계의 구성 → 태양의 활동 → 지구의 자전과 공전 → 달의 운동',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '태양계의 구성', sub: '개념 · 갈림 · 빠른 확인', hint: '행성 · 지구형과 목성형', icon: Icons.public_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '태양의 활동', sub: '개념 · 갈림 · 빠른 확인', hint: '흑점 · 쌀알 무늬 · 홍염 · 플레어', icon: Icons.wb_sunny_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '흑점 수 변화 그래프', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 주기 읽기', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '지구의 자전과 공전', sub: '개념 · 갈림 · 빠른 확인', hint: '일주 운동 · 별자리의 이동', icon: Icons.nights_stay_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '별의 일주 운동 관측표', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 각도 계산', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '별자리의 위치 변화', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 공전', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '달의 운동', sub: '개념 · 갈림 · 빠른 확인', hint: '위상 변화 · 일식과 월식', icon: Icons.brightness_3_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '달의 위상 달력 · 행성 분류 놀이', sub: '조작 놀이 + 맛보기', hint: '위상 순서 · 지구형/목성형 직접 해 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '지구와 달의 운동으로 보는 하늘', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 관측 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g1u07Branches].
const g1u07Sources = {
  'lesson1': kG1u07Lesson1,
  'lesson2': kG1u07Lesson2,
  'lesson3': kG1u07Lesson3,
  'lesson4': kG1u07Lesson4,
  'wrap': kG1u07Wrap,
};

const g1u07Branches = {
  'u7_spin': kG1u07BranchSpin,
  'u7_season': kG1u07BranchSeason,
  'u7_tilt': kG1u07BranchTilt,
};
