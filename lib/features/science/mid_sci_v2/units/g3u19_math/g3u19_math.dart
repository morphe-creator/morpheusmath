/// 중3 (19) 운동과 에너지 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u19_sources.g.dart (content/g3u19_*.md 에서 생성). 진입 O/X: g3u19_prereq.g.dart. 그림: g3u19_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u19_figures.dart';
import 'g3u19_prereq.g.dart';
import 'g3u19_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u19_kmh', topic: 'm/s를 km/h로 바꾸기', ask: '1 m/s가 왜 3.6 km/h인지 알 것 같아요?', knowLabel: '알아요', unsureLabel: '잘 모르겠어요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u19Plan(kG3u19BranchKmh)));
  midSciRegisterBranch(MidSciBranch(id: 'u19_mass', topic: '질량이 달라도 같이 떨어지는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u19Plan(kG3u19BranchMass)));
  midSciRegisterBranch(MidSciBranch(id: 'u19_speed2', topic: '속력 2배면 운동 에너지 4배인 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u19Plan(kG3u19BranchSpeed2)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u19Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u19Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u19Plan(kG3u19Lesson1);
ElemLessonPlan _lesson2() => g3u19Plan(kG3u19Lesson2);
ElemLessonPlan _lesson3() => g3u19Plan(kG3u19Lesson3);
ElemLessonPlan _lesson4() => g3u19Plan(kG3u19Lesson4);
ElemLessonPlan _wrap() => g3u19Plan(kG3u19Wrap);

final g3u19MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u19Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u19Prereq,
    route: '속력 → 자유 낙하 → 일 · 에너지 → 역학적 에너지 보존',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '속력과 그래프', sub: '개념 · 갈림 · 빠른 확인', hint: '속력 · 등속 운동 · m/s와 km/h · 평균 속력', icon: Icons.speed_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '자유 낙하 운동', sub: '개념 · 갈림 · 빠른 확인', hint: '1초마다 9.8 m/s · 질량과 관계없음', icon: Icons.arrow_downward_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '자유 낙하하는 공의 속력', sub: '자료 소통 → 변형 풀이', hint: '표로 속력 변화 읽기', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '시간-속력 그래프와 이동 거리', sub: '자료 소통 → 변형 풀이', hint: '그래프 넓이 = 이동 거리', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '일과 위치 에너지, 운동 에너지', sub: '개념 · 갈림 · 빠른 확인', hint: '일 = 힘 × 거리 · 9.8mh · 질량 · 속력', icon: Icons.fitness_center_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '역학적 에너지의 전환과 보존', sub: '개념 · 갈림 · 빠른 확인', hint: '진자 · 롤러코스터 · 공기 저항', icon: Icons.autorenew_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '역학적 에너지 보존', sub: '자료 소통 → 변형 풀이', hint: '막대로 에너지 나누기', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '떨어지는 공의 에너지', sub: '조작 놀이 + 맛보기', hint: '높이를 바꿔 에너지 막대 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '속력에서 에너지 보존까지', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u19Branches].
const g3u19Sources = {
  'lesson1': kG3u19Lesson1,
  'lesson2': kG3u19Lesson2,
  'lesson3': kG3u19Lesson3,
  'lesson4': kG3u19Lesson4,
  'wrap': kG3u19Wrap,
};

const g3u19Branches = {
  'u19_kmh': kG3u19BranchKmh,
  'u19_mass': kG3u19BranchMass,
  'u19_speed2': kG3u19BranchSpeed2,
};
