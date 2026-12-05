/// 중2 (12) 식물과 에너지 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g2u12_sources.g.dart (content/g2u12_*.md 에서 생성). 진입 O/X: g2u12_prereq.g.dart. 그림: g2u12_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u12_figures.dart';
import 'g2u12_prereq.g.dart';
import 'g2u12_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u12_btb', topic: 'BTB 용액으로 광합성을 어떻게 확인할까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u12Plan(kG2u12BranchBtb)));
  midSciRegisterBranch(MidSciBranch(id: 'u12_night', topic: '밤에도 숨을 쉬는 식물이 왜 산소를 내보낼까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u12Plan(kG2u12BranchNight)));
  midSciRegisterBranch(MidSciBranch(id: 'u12_stoma', topic: '기공은 왜 낮에 열리고 밤에 닫힐까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u12Plan(kG2u12BranchStoma)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g2u12Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u12Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g2u12Plan(kG2u12Lesson1);
ElemLessonPlan _lesson2() => g2u12Plan(kG2u12Lesson2);
ElemLessonPlan _lesson3() => g2u12Plan(kG2u12Lesson3);
ElemLessonPlan _lesson4() => g2u12Plan(kG2u12Lesson4);
ElemLessonPlan _wrap() => g2u12Plan(kG2u12Wrap);

final g2u12MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG2u12Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g2u12Prereq,
    route: '광합성 → 광합성에 영향을 주는 조건 → 증산 작용 → 호흡과 양분의 이용 · 저장',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '광합성', sub: '개념 · 갈림 · 빠른 확인', hint: '엽록체 · 포도당과 산소 · 녹말', icon: Icons.eco_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '광합성에 영향을 주는 조건', sub: '개념 · 갈림 · 빠른 확인', hint: '빛 · 이산화 탄소 · 온도 · 광포화', icon: Icons.wb_sunny_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '빛의 세기와 기포 수', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 광합성 실험', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '빛의 세기와 광포화', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 광합성량', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '증산 작용', sub: '개념 · 갈림 · 빠른 확인', hint: '기공 · 공변세포 · 물의 이동', icon: Icons.water_drop_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '호흡과 양분의 이용 · 저장', sub: '개념 · 갈림 · 빠른 확인', hint: '광합성과 호흡 비교 · 저장 기관', icon: Icons.energy_savings_leaf_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '광합성과 호흡의 산소 수지', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 순 방출량', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '빛의 세기 실험실', sub: '조작 놀이 + 맛보기', hint: '전등 거리와 기포 수 바꿔 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '식물이 에너지를 만들고 쓰는 길', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g2u12Branches].
const g2u12Sources = {
  'lesson1': kG2u12Lesson1,
  'lesson2': kG2u12Lesson2,
  'lesson3': kG2u12Lesson3,
  'lesson4': kG2u12Lesson4,
  'wrap': kG2u12Wrap,
};

const g2u12Branches = {
  'u12_btb': kG2u12BranchBtb,
  'u12_night': kG2u12BranchNight,
  'u12_stoma': kG2u12BranchStoma,
};
