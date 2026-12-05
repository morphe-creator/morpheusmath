/// 중과 (23) 과학과 나의 미래 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u23_sources.g.dart (content/g3u23_*.md 에서 생성). 진입 O/X: g3u23_prereq.g.dart. 그림: g3u23_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u23_figures.dart';
import 'g3u23_prereq.g.dart';
import 'g3u23_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u23_fusion', topic: '융합 직업은 왜 늘어날까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u23Plan(kG3u23BranchFusion)));
  midSciRegisterBranch(MidSciBranch(id: 'u23_ethic', topic: '과학기술이 편리하기만 할까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u23Plan(kG3u23BranchEthic)));
  midSciRegisterBranch(MidSciBranch(id: 'u23_plan', topic: '진로 계획은 어떻게 세울까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u23Plan(kG3u23BranchPlan)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u23Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u23Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u23Plan(kG3u23Lesson1);
ElemLessonPlan _lesson2() => g3u23Plan(kG3u23Lesson2);
ElemLessonPlan _lesson3() => g3u23Plan(kG3u23Lesson3);
ElemLessonPlan _lesson4() => g3u23Plan(kG3u23Lesson4);
ElemLessonPlan _wrap() => g3u23Plan(kG3u23Wrap);

final g3u23MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u23Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u23Prereq,
    route: '과학과 직업 → 과학기술의 발달과 새 직업 → 과학기술의 윤리 → 나의 진로 탐색과 실천',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '과학과 직업', sub: '개념 · 갈림 · 빠른 확인', hint: '과학 분야 · 관련 직업', icon: Icons.work_outline_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '우리 반 관심 과학 분야 설문', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 비율과 인원', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '과학기술의 발달과 새로운 직업', sub: '개념 · 갈림 · 빠른 확인', hint: '인공지능 · 융합 · 일자리', icon: Icons.smart_toy_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '일자리 지수의 변화', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 가상 자료', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '과학기술과 윤리', sub: '개념 · 갈림 · 빠른 확인', hint: '편리함과 문제 · 연구 윤리', icon: Icons.balance_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '나의 진로 탐색과 실천', sub: '개념 · 갈림 · 빠른 확인', hint: '관심 · 조사 · 역량 · 계획', icon: Icons.explore_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '한 주의 과학 공부 계획', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 합계 200분', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '진로 계획 실험실', sub: '조작 놀이 + 맛보기', hint: '공부 시간 나누어 계획 세우기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '과학과 나의 미래를 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u23Branches].
const g3u23Sources = {
  'lesson1': kG3u23Lesson1,
  'lesson2': kG3u23Lesson2,
  'lesson3': kG3u23Lesson3,
  'lesson4': kG3u23Lesson4,
  'wrap': kG3u23Wrap,
};

const g3u23Branches = {
  'u23_fusion': kG3u23BranchFusion,
  'u23_ethic': kG3u23BranchEthic,
  'u23_plan': kG3u23BranchPlan,
};
