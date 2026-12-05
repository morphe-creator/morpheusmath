/// 중1 (6) 기체의 성질 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g1u06_sources.g.dart (content/g1u06_*.md 에서 생성). 진입 O/X: g1u06_prereq.g.dart. 그림: g1u06_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u06_figures.dart';
import 'g1u06_prereq.g.dart';
import 'g1u06_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u6_allway', topic: '풍선은 왜 모든 방향으로 둥글게 부풀까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u06Plan(kG1u06BranchAllway)));
  midSciRegisterBranch(MidSciBranch(id: 'u6_chip', topic: '산 위에서 과자 봉지가 부푸는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u06Plan(kG1u06BranchChip)));
  midSciRegisterBranch(MidSciBranch(id: 'u6_pingpong', topic: '찌그러진 탁구공을 뜨거운 물에 넣으면?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u06Plan(kG1u06BranchPingpong)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g1u06Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u06Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g1u06Plan(kG1u06Lesson1);
ElemLessonPlan _lesson2() => g1u06Plan(kG1u06Lesson2);
ElemLessonPlan _lesson3() => g1u06Plan(kG1u06Lesson3);
ElemLessonPlan _lesson4() => g1u06Plan(kG1u06Lesson4);
ElemLessonPlan _wrap() => g1u06Plan(kG1u06Wrap);

final g1u06MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG1u06Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g1u06Prereq,
    route: '기체의 압력 → 압력과 부피 → 온도와 부피 → 생활 속 기체의 성질',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '기체의 압력', sub: '개념 · 갈림 · 빠른 확인', hint: '입자의 충돌 · 압력의 크기', icon: Icons.bubble_chart_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '입자 수와 기체의 압력', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 비례', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '압력과 부피', sub: '개념 · 갈림 · 빠른 확인', hint: '보일 법칙 · 압력 × 부피 일정', icon: Icons.compress_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '주사기 속 기체의 압력과 부피', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 보일 법칙', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '온도와 부피', sub: '개념 · 갈림 · 빠른 확인', hint: '샤를 법칙 · 온도에 따른 부피', icon: Icons.thermostat_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '온도에 따른 기체의 부피', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 샤를 법칙', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '생활 속 기체의 성질', sub: '개념 · 갈림 · 빠른 확인', hint: '과자 봉지 · 열기구 · 공기 방울', icon: Icons.landscape_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '주사기 누르기 · 분류 놀이', sub: '조작 놀이 + 맛보기', hint: '보일 · 샤를 직접 해 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '입자로 보는 기체의 성질', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g1u06Branches].
const g1u06Sources = {
  'lesson1': kG1u06Lesson1,
  'lesson2': kG1u06Lesson2,
  'lesson3': kG1u06Lesson3,
  'lesson4': kG1u06Lesson4,
  'wrap': kG1u06Wrap,
};

const g1u06Branches = {
  'u6_allway': kG1u06BranchAllway,
  'u6_chip': kG1u06BranchChip,
  'u6_pingpong': kG1u06BranchPingpong,
};
